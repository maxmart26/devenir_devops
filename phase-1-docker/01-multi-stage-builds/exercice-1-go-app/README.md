# Exercice 1 — Multi-stage build Go

## Objectif

Créer une API REST simple en Go, la containeriser avec un multi-stage build.
**Image finale < 15MB.**

## Instructions

### Étape 1 — Créer l'application Go

Crée un fichier `main.go` :

```go
package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"os"
	"time"
)

type HealthResponse struct {
	Status    string `json:"status"`
	Timestamp string `json:"timestamp"`
	Version   string `json:"version"`
}

type MessageResponse struct {
	Message string `json:"message"`
}

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	http.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(HealthResponse{
			Status:    "ok",
			Timestamp: time.Now().Format(time.RFC3339),
			Version:   "1.0.0",
		})
	})

	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(MessageResponse{
			Message: "Hello from Go multi-stage build!",
		})
	})

	fmt.Printf("Server starting on port %s\n", port)
	log.Fatal(http.ListenAndServe(":"+port, nil))
}
```

Crée le fichier `go.mod` :

```
module go-api

go 1.22
```

### Étape 2 — Dockerfile SANS multi-stage (la mauvaise façon)

Crée un `Dockerfile.bad` pour comparer :

```dockerfile
FROM golang:1.22
WORKDIR /app
COPY . .
RUN go build -o server .
EXPOSE 8080
CMD ["./server"]
```

Build et vérifie la taille :

```bash
docker build -f Dockerfile.bad -t go-api:bad .
docker images go-api:bad
# Résultat attendu : ~800MB+
```

### Étape 3 — Dockerfile multi-stage (à toi de jouer)

Crée un `Dockerfile` avec les contraintes suivantes :

- Stage 1 (`builder`) : `golang:1.22-alpine`
  - Copier `go.mod` en premier (layer caching)
  - Compiler avec `CGO_ENABLED=0` (binaire statique)
  - Compiler avec `-ldflags="-s -w"` (supprimer les symboles de debug)
- Stage 2 : `alpine:3.19` (ou `scratch` pour un challenge bonus)
  - Créer un user non-root
  - Copier uniquement le binaire depuis le stage builder
  - Utiliser `USER` pour ne pas tourner en root
  - Ajouter un `HEALTHCHECK`
  - Exposer le port 8080

### Étape 4 — Créer le .dockerignore

```
.git
*.md
Dockerfile*
docker-compose.yml
.env
```

### Étape 5 — Build et vérification

```bash
# Build
docker build -t go-api:v1 .

# Vérifier la taille
docker images go-api

# Lancer
docker run -d --name go-api -p 8080:8080 go-api:v1

# Tester
curl http://localhost:8080/
curl http://localhost:8080/health

# Vérifier que le process ne tourne PAS en root
docker exec go-api whoami
# Doit afficher "appuser" ou similaire, PAS "root"

# Vérifier les layers
docker history go-api:v1

# Cleanup
docker stop go-api && docker rm go-api
```

## Critères de réussite

- [ ] Image finale < 15MB
- [ ] L'app répond sur `/` et `/health`
- [ ] Le process ne tourne pas en root
- [ ] Le healthcheck est configuré
- [ ] `.dockerignore` est présent
- [ ] Le layer caching fonctionne (rebuild après changement de code = rapide)

## Bonus

- [ ] Utiliser `scratch` au lieu de `alpine` (image < 8MB)
- [ ] Ajouter les certificats TLS dans l'image scratch : `COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/`
- [ ] Ajouter un stage de test : `FROM builder AS tester` → `RUN go test ./...`
