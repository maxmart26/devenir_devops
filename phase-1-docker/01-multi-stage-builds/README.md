# 01 — Multi-stage Builds & Optimisation d'images

## Théorie

### Le problème

Une image Docker classique contient :
- Le runtime (Node, Python, Go...)
- Les outils de build (gcc, make, npm...)
- Les dépendances de dev (test frameworks, linters...)
- Le code source
- Les artifacts compilés

Résultat : des images de 500MB à 1.5GB. En production c'est un cauchemar :
- Temps de pull long → déploiements lents
- Surface d'attaque énorme (plus de binaires = plus de vulnérabilités)
- Coût de stockage dans le registry

### La solution : multi-stage build

Le multi-stage build sépare la phase de **build** de la phase **runtime** :

```dockerfile
# Stage 1 : BUILD — contient tout le nécessaire pour compiler
FROM golang:1.22-alpine AS builder
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /app/server .

# Stage 2 : RUNTIME — contient uniquement le binaire
FROM alpine:3.19
RUN adduser -D -u 1000 appuser
COPY --from=builder /app/server /usr/local/bin/server
USER appuser
EXPOSE 8080
CMD ["server"]
```

**Résultat** : l'image finale ne contient QUE alpine + le binaire. Pas de Go, pas de sources, pas de dépendances de build.

### Les images de base

| Image | Taille | Usage |
|-------|--------|-------|
| `ubuntu:22.04` | ~77MB | Jamais en production |
| `debian:bookworm-slim` | ~74MB | Si tu as besoin de glibc |
| `alpine:3.19` | ~7MB | Par défaut pour la plupart des cas |
| `gcr.io/distroless/static` | ~2MB | Pour les binaires statiques (Go) |
| `gcr.io/distroless/base` | ~20MB | Pour les apps qui ont besoin de glibc |
| `scratch` | 0MB | Image vide, pour les binaires statiques uniquement |

### Layer caching — comprendre et optimiser

Docker cache chaque instruction (layer). Si une instruction n'a pas changé, Docker réutilise le cache.

**Règle d'or** : copier les fichiers qui changent le MOINS souvent en PREMIER.

```dockerfile
# MAUVAIS — un changement de code invalide le cache des dépendances
COPY . .
RUN npm install

# BON — les dépendances sont cachées tant que package.json ne change pas
COPY package.json package-lock.json ./
RUN npm install
COPY . .
```

### .dockerignore

Toujours créer un `.dockerignore` pour exclure les fichiers inutiles du build context :

```
.git
.gitignore
node_modules
npm-debug.log
Dockerfile
docker-compose.yml
.env
*.md
.vscode
.idea
__pycache__
*.pyc
.pytest_cache
coverage/
dist/
build/
```

**Pourquoi** : sans `.dockerignore`, Docker envoie TOUT le répertoire au daemon. Si tu as un `node_modules` de 500MB local, il est envoyé à chaque build même s'il n'est pas utilisé.

### CMD vs ENTRYPOINT

```dockerfile
# CMD — commande par défaut, remplaçable
CMD ["node", "server.js"]
# docker run app                → exécute node server.js
# docker run app /bin/sh        → exécute /bin/sh (CMD remplacé)

# ENTRYPOINT — commande fixe, arguments ajoutés
ENTRYPOINT ["node", "server.js"]
# docker run app                → exécute node server.js
# docker run app --port=3000    → exécute node server.js --port=3000

# Combo — ENTRYPOINT fixe + CMD pour les arguments par défaut
ENTRYPOINT ["node", "server.js"]
CMD ["--port=8080"]
# docker run app                → node server.js --port=8080
# docker run app --port=3000    → node server.js --port=3000
```

**Règle** : utilise `CMD` pour les apps simples. Utilise `ENTRYPOINT` + `CMD` si ton conteneur est un outil CLI ou si tu veux des arguments par défaut modifiables.

### COPY vs ADD

```dockerfile
# COPY — copie simple de fichiers, c'est ce que tu veux 99% du temps
COPY ./src /app/src

# ADD — comme COPY mais avec des fonctionnalités supplémentaires :
# - Décompresse automatiquement les .tar.gz
# - Peut télécharger depuis une URL (déconseillé)
ADD archive.tar.gz /app/

# Règle : toujours utiliser COPY sauf si tu as besoin de décompresser un tar
```

### Bonnes pratiques Dockerfile

```dockerfile
# 1. Toujours spécifier une version précise (pas :latest)
FROM node:20.11-alpine    # BON
FROM node:latest          # MAUVAIS

# 2. Combiner les RUN pour réduire les layers
RUN apt-get update && \
    apt-get install -y --no-install-recommends curl && \
    rm -rf /var/lib/apt/lists/*

# 3. Utiliser --no-install-recommends (Debian) pour réduire la taille
# 4. Nettoyer le cache du package manager dans le MÊME RUN

# 5. Définir un WORKDIR
WORKDIR /app

# 6. Ne jamais tourner en root
RUN adduser -D -u 1000 appuser
USER appuser

# 7. Utiliser des labels pour les métadonnées
LABEL maintainer="ton-email"
LABEL version="1.0"

# 8. Toujours un HEALTHCHECK dans les images de service
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
    CMD wget -q --spider http://localhost:8080/health || exit 1
```

---

## Exercices

Les 3 exercices suivants te font construire le même concept (multi-stage build) dans 3 langages pour bien l'intégrer. Fais-les dans l'ordre.

1. [Exercice 1 — App Go](./exercice-1-go-app/) (le plus impressionnant en taille)
2. [Exercice 2 — App Node.js](./exercice-2-node-app/) (le plus courant en entreprise)
3. [Exercice 3 — App Python](./exercice-3-python-app/) (le plus piégeux)

### Objectifs de taille

| Langage | Sans optimisation | Avec multi-stage | Cible |
|---------|-------------------|-------------------|-------|
| Go | ~800MB | ~10-15MB | < 15MB |
| Node.js | ~1GB | ~150-180MB | < 200MB |
| Python | ~900MB | ~60-80MB | < 100MB |
