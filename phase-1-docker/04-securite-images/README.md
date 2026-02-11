# 04 — Sécurité des images Docker

## Théorie

### Pourquoi c'est critique

Une image Docker insécurisée en production c'est :
- Un process root qui peut s'échapper du conteneur
- Des CVE connues exploitables par n'importe qui
- Des secrets leakés dans les layers de l'image
- Des outils de debug (shell, curl, wget) utilisables par un attaquant

### Les 5 règles de sécurité Docker

#### Règle 1 — Ne jamais tourner en root

```dockerfile
# MAUVAIS — root par défaut
FROM node:20-alpine
WORKDIR /app
COPY . .
CMD ["node", "server.js"]
# Le process tourne en root ! Si un attaquant exploite l'app,
# il a les droits root dans le conteneur.

# BON — user dédié
FROM node:20-alpine
RUN addgroup -g 1001 appgroup && \
    adduser -u 1001 -G appgroup -D appuser
WORKDIR /app
COPY --chown=appuser:appgroup . .
USER appuser
CMD ["node", "server.js"]
```

#### Règle 2 — Utiliser des images minimales

```dockerfile
# Surface d'attaque par image de base :
# ubuntu:22.04    → ~77MB, 100+ packages, shell, apt, curl...
# debian:slim     → ~74MB, moins de packages
# alpine:3.19     → ~7MB, busybox, apk
# distroless      → ~2-20MB, PAS de shell, PAS de package manager
# scratch         → 0MB, rien du tout

# PLUS l'image est petite, MOINS il y a de vulnérabilités possibles
```

#### Règle 3 — Scanner les vulnérabilités

```bash
# Trivy — scanner gratuit et rapide
# Installation :
brew install trivy          # macOS
# ou
docker run --rm aquasec/trivy image ton-image:latest

# Scan basique
trivy image ton-image:latest

# Scan avec seuil de blocage
trivy image --severity HIGH,CRITICAL ton-image:latest

# Scan avec exit code (pour CI)
trivy image --exit-code 1 --severity CRITICAL ton-image:latest
# Exit code 1 si des CRITICAL sont trouvées → bloque le pipeline

# Scanner un Dockerfile
trivy config Dockerfile

# Scanner un filesystem
trivy fs .
```

#### Règle 4 — Pas de secrets dans l'image

```dockerfile
# MAUVAIS — le secret est dans un layer de l'image
COPY .env /app/.env
ENV API_KEY=sk-12345

# MAUVAIS — même si tu supprimes après, le layer existe toujours
COPY credentials.json /app/
RUN do-something-with-credentials
RUN rm /app/credentials.json
# Le fichier est toujours accessible avec : docker history + docker save

# BON — monter les secrets au runtime
# docker run -v ./secrets:/run/secrets:ro app
# docker run --env-file .env app

# BON — utiliser Docker secrets (Compose)
services:
  app:
    secrets:
      - db_password
secrets:
  db_password:
    file: ./secrets/db_password.txt

# BON — BuildKit secrets pour le build
RUN --mount=type=secret,id=npm_token \
    NPM_TOKEN=$(cat /run/secrets/npm_token) npm install
# docker build --secret id=npm_token,src=.npmrc .
```

#### Règle 5 — Fixer les versions

```dockerfile
# MAUVAIS — latest peut changer à tout moment
FROM node:latest
FROM postgres

# MAUVAIS — la version mineure peut changer
FROM node:20

# BON — version spécifique
FROM node:20.11-alpine
FROM postgres:16.1-alpine

# ENCORE MIEUX — digest (hash exact de l'image)
FROM node:20.11-alpine@sha256:abc123...
# Garantit que tu utilises EXACTEMENT cette image, même si le tag est ré-utilisé
```

### Linting de Dockerfile avec Hadolint

```bash
# Installation
brew install hadolint        # macOS

# Utilisation
hadolint Dockerfile

# Erreurs courantes détectées :
# DL3018 : Pin versions in apk add (utiliser apk add curl=8.5.0-r0)
# DL3025 : Use JSON notation for CMD/ENTRYPOINT
# DL3003 : Use WORKDIR instead of 'RUN cd ...'
# DL3020 : Use COPY instead of ADD for files
# DL4006 : Set SHELL option -o pipefail before RUN with pipe

# Ignorer une règle spécifique
# hadolint ignore=DL3018
RUN apk add --no-cache curl
```

### Read-only filesystem

```yaml
# Docker Compose
services:
  app:
    image: mon-app
    read_only: true              # filesystem en lecture seule
    tmpfs:                       # sauf /tmp pour les fichiers temporaires
      - /tmp
    security_opt:
      - no-new-privileges:true   # empêche l'escalade de privilèges
```

---

## Exercices

### Exercice 1 — User non-root

Dossier : `exercice-1-user-non-root/`

#### Objectif

Transformer un Dockerfile insécurisé en version sécurisée.

#### Instructions

1. Crée une app simple (Node ou Python) avec un Dockerfile qui tourne en root

2. Vérifie que c'est root :
```bash
docker build -t app:insecure .
docker run --rm app:insecure whoami
# Affiche "root" → c'est un problème
docker run --rm app:insecure id
# uid=0(root) gid=0(root) → root confirmé
```

3. Modifie le Dockerfile pour :
   - Créer un group et un user dédiés (UID/GID 1001)
   - Copier les fichiers avec `--chown`
   - Basculer en user non-root avec `USER`
   - S'assurer que le process peut toujours écrire dans les répertoires nécessaires

4. Vérifie :
```bash
docker build -t app:secure .
docker run --rm app:secure whoami
# Affiche "appuser"
docker run --rm app:secure id
# uid=1001(appuser) gid=1001(appgroup)

# Vérifier que l'app fonctionne toujours
docker run -d -p 8080:8080 --name app app:secure
curl http://localhost:8080/health
```

#### Critères de réussite

- [ ] Le process ne tourne pas en root
- [ ] L'app fonctionne normalement
- [ ] Le Dockerfile utilise un UID/GID fixe (pas random)

---

### Exercice 2 — Scan Trivy

Dossier : `exercice-2-scan-trivy/`

#### Objectif

Scanner tes images et résoudre les vulnérabilités.

#### Instructions

1. Installe Trivy :
```bash
brew install trivy  # macOS
# ou utilise l'image Docker :
# docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy
```

2. Crée un Dockerfile volontairement vulnérable :
```dockerfile
FROM node:18.0.0
WORKDIR /app
COPY package.json .
RUN npm install
COPY . .
USER root
CMD ["node", "server.js"]
```

3. Scanne :
```bash
docker build -t app:vulnerable .
trivy image app:vulnerable
# Note le nombre de vulnérabilités par sévérité
```

4. Crée un rapport dans `SCAN_RESULTS.md` avec :
   - Nombre de vulnérabilités par sévérité (CRITICAL, HIGH, MEDIUM, LOW)
   - Les 3 vulnérabilités les plus critiques et comment les corriger
   - L'image de base recommandée

5. Corrige le Dockerfile :
   - Change l'image de base pour une version récente
   - Utilise `-alpine` ou `-slim`
   - Ajoute un user non-root
   - Rescanne et compare

6. Crée un script `scan.sh` :
```bash
#!/bin/bash
IMAGE=$1
echo "Scanning $IMAGE..."
trivy image --severity HIGH,CRITICAL --exit-code 1 "$IMAGE"
if [ $? -eq 0 ]; then
    echo "PASS: No HIGH/CRITICAL vulnerabilities"
else
    echo "FAIL: Vulnerabilities found"
    exit 1
fi
```

#### Critères de réussite

- [ ] L'image vulnérable a des CVE documentées
- [ ] L'image corrigée a 0 CRITICAL
- [ ] Le rapport de scan est rédigé
- [ ] Le script `scan.sh` fonctionne

---

### Exercice 3 — Image Distroless

Dossier : `exercice-3-distroless/`

#### Objectif

Créer une image avec `distroless` — le niveau de sécurité maximum.

#### Instructions

Distroless n'a PAS de shell. Pas de `sh`, pas de `bash`, pas de `ls`, pas de `cat`. Un attaquant qui entre dans le conteneur ne peut rien faire.

1. Reprends l'app Go de l'exercice 01 (ou crée-en une nouvelle)

2. Crée un Dockerfile avec distroless :
```dockerfile
FROM golang:1.22-alpine AS builder
WORKDIR /app
COPY go.mod ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /server .

FROM gcr.io/distroless/static:nonroot
COPY --from=builder /server /server
EXPOSE 8080
USER nonroot:nonroot
ENTRYPOINT ["/server"]
```

3. Build et teste :
```bash
docker build -t app:distroless .
docker images app:distroless
# Taille attendue : < 10MB

docker run -d -p 8080:8080 --name app app:distroless
curl http://localhost:8080/health

# Essaie d'entrer dans le conteneur :
docker exec -it app /bin/sh
# ERREUR : pas de shell ! C'est le but.
```

4. Compare les 3 approches dans `COMPARISON.md` :

| Critère | alpine | slim | distroless |
|---------|--------|------|------------|
| Taille | | | |
| Vulnérabilités | | | |
| Shell disponible | | | |
| Debug possible | | | |
| Recommandé pour | | | |

#### Critères de réussite

- [ ] Image distroless fonctionnelle < 10MB
- [ ] Pas de shell dans le conteneur
- [ ] Trivy montre 0 vulnérabilité
- [ ] Comparaison documentée
