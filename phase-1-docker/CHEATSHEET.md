# Docker Cheatsheet — Phase 1

Référence rapide pour tout ce que tu dois connaître par coeur.

---

## Dockerfile — Template production

```dockerfile
# ===== STAGE 1: Build =====
FROM node:20-alpine AS builder
WORKDIR /app

# Layer caching : dépendances d'abord
COPY package.json package-lock.json ./
RUN npm ci --only=production

# Code source après
COPY . .

# ===== STAGE 2: Runtime =====
FROM node:20-alpine

# User non-root
RUN addgroup -g 1001 appgroup && \
    adduser -u 1001 -G appgroup -D appuser

WORKDIR /app

# Copier depuis le builder
COPY --from=builder --chown=appuser:appgroup /app .

# Env production
ENV NODE_ENV=production

# User non-root
USER appuser

# Port
EXPOSE 8080

# Healthcheck
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
    CMD wget -q --spider http://localhost:8080/health || exit 1

# Start
CMD ["node", "server.js"]
```

---

## Docker Compose — Template production

```yaml
services:
  app:
    build:
      context: .
      target: runtime
    restart: unless-stopped
    ports:
      - "8080:8080"
    environment:
      NODE_ENV: production
      DB_HOST: postgres
      REDIS_URL: redis://redis:6379
    env_file:
      - .env
    networks:
      - frontend
      - backend
    depends_on:
      postgres:
        condition: service_healthy
      redis:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://localhost:8080/health"]
      interval: 30s
      timeout: 5s
      retries: 3
      start_period: 10s
    deploy:
      resources:
        limits:
          cpus: '1.0'
          memory: 512M
    logging:
      driver: json-file
      options:
        max-size: "10m"
        max-file: "3"

  postgres:
    image: postgres:16-alpine
    restart: unless-stopped
    environment:
      POSTGRES_USER: ${DB_USER}
      POSTGRES_PASSWORD: ${DB_PASSWORD}
      POSTGRES_DB: ${DB_NAME}
    volumes:
      - pgdata:/var/lib/postgresql/data
      - ./db/init.sql:/docker-entrypoint-initdb.d/init.sql
    networks:
      - backend
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${DB_USER}"]
      interval: 10s
      timeout: 5s
      retries: 5

  redis:
    image: redis:7-alpine
    restart: unless-stopped
    command: redis-server --maxmemory 64mb --maxmemory-policy allkeys-lru
    volumes:
      - redis-data:/data
    networks:
      - backend
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

  nginx:
    image: nginx:alpine
    restart: unless-stopped
    ports:
      - "80:80"
    volumes:
      - ./nginx/nginx.conf:/etc/nginx/conf.d/default.conf:ro
    networks:
      - frontend
    depends_on:
      app:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://localhost:80/"]
      interval: 30s
      timeout: 5s
      retries: 3

networks:
  frontend:
    driver: bridge
  backend:
    driver: bridge
    internal: true

volumes:
  pgdata:
  redis-data:
```

---

## Commandes essentielles

### Images

```bash
docker build -t app:v1 .                    # build
docker build -t app:v1 --no-cache .          # build sans cache
docker build --target builder -t app:v1 .    # build un stage spécifique
docker images                                # lister
docker image prune -a                        # supprimer les non-utilisées
docker history app:v1                        # voir les layers
docker tag app:v1 registry/app:v1            # tagger pour push
docker push registry/app:v1                  # push
```

### Conteneurs

```bash
docker run -d --name app -p 8080:8080 app:v1       # lancer
docker run -it --rm app:v1 /bin/sh                  # shell interactif
docker run --rm --memory=256m --cpus=0.5 app:v1     # avec limites
docker ps                                            # lister running
docker ps -a                                         # lister tous
docker stop app                                      # arrêter
docker rm app                                        # supprimer
docker rm -f app                                     # forcer
```

### Debug

```bash
docker logs app                        # logs
docker logs -f --tail 100 app          # follow, dernières 100 lignes
docker exec -it app /bin/sh            # shell dans le conteneur
docker exec app env                    # variables d'environnement
docker inspect app                     # détails JSON complets
docker stats                           # CPU/RAM temps réel
docker top app                         # processus
docker diff app                        # fichiers modifiés
```

### Compose

```bash
docker compose up -d                    # lancer
docker compose down                     # arrêter
docker compose down -v                  # arrêter + supprimer volumes
docker compose build --no-cache         # rebuild
docker compose logs -f                  # logs
docker compose logs -f app postgres     # logs de services spécifiques
docker compose ps                       # état
docker compose exec app /bin/sh         # shell
docker compose --profile dev up -d      # avec profile
```

### Réseau

```bash
docker network ls                        # lister
docker network create mynet              # créer
docker network inspect mynet             # détails
docker network connect mynet app         # connecter un conteneur
docker network disconnect mynet app      # déconnecter
```

### Volumes

```bash
docker volume ls                          # lister
docker volume create mydata               # créer
docker volume inspect mydata              # détails
docker volume rm mydata                   # supprimer
docker volume prune                       # supprimer les non-utilisés
```

### Nettoyage

```bash
docker system prune                      # conteneurs stoppés + images dangling
docker system prune -a                   # + images non utilisées
docker system prune -a --volumes         # + volumes non utilisés
docker system df                         # espace disque utilisé
```

---

## Mémo sécurité

```
[x] Image de base : alpine ou slim (pas ubuntu/debian full)
[x] Version fixée : node:20.11-alpine (pas :latest)
[x] User non-root : USER appuser
[x] .dockerignore : exclure .git, node_modules, .env
[x] Pas de secrets dans l'image (pas de COPY .env)
[x] Healthcheck défini
[x] Scan Trivy : 0 CRITICAL
[x] COPY au lieu de ADD
[x] CMD en forme exec ["node", "server.js"]
```

---

## Mémo optimisation build

```
[x] .dockerignore (gros gain)
[x] Fichiers de deps AVANT le code (layer caching)
[x] Multi-stage build (image 5-10x plus petite)
[x] npm ci au lieu de npm install (reproductible + rapide)
[x] --no-cache-dir pour pip
[x] Combiner les RUN (moins de layers)
[x] Nettoyer les caches dans le même RUN
```
