# 03 — Docker Compose avancé

## Théorie

### docker-compose.yml — anatomie complète

```yaml
# Version n'est plus nécessaire depuis Compose V2
# (ne plus mettre "version: '3.8'")

services:
  app:
    # --- IMAGE ---
    build:
      context: .                      # répertoire de build
      dockerfile: Dockerfile          # chemin du Dockerfile
      target: runtime                 # stage cible du multi-stage
      args:                           # arguments de build
        NODE_ENV: production
    image: mon-app:latest             # tag de l'image buildée

    # --- RUNTIME ---
    container_name: app               # nom fixe (déconseillé en scaling)
    restart: unless-stopped           # politique de restart
    ports:
      - "8080:8080"                   # host:container
    expose:
      - "9090"                        # exposé uniquement aux autres services (pas au host)

    # --- ENVIRONNEMENT ---
    environment:                      # variables inline
      NODE_ENV: production
      DB_HOST: postgres
    env_file:                         # variables depuis un fichier
      - .env

    # --- RÉSEAU ---
    networks:
      - frontend
      - backend

    # --- VOLUMES ---
    volumes:
      - ./src:/app/src                # bind mount (dev)
      - app-data:/app/data            # named volume (prod)

    # --- DÉPENDANCES ---
    depends_on:
      postgres:
        condition: service_healthy    # attend que le healthcheck passe
      redis:
        condition: service_started    # attend juste le démarrage

    # --- SANTÉ ---
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://localhost:8080/health"]
      interval: 30s                   # vérifier toutes les 30s
      timeout: 5s                     # timeout de la vérification
      retries: 3                      # 3 échecs = unhealthy
      start_period: 10s               # grâce au démarrage

    # --- RESSOURCES ---
    deploy:
      resources:
        limits:
          cpus: '1.0'
          memory: 512M
        reservations:
          cpus: '0.25'
          memory: 128M

    # --- LOGGING ---
    logging:
      driver: json-file
      options:
        max-size: "10m"
        max-file: "3"

networks:
  frontend:
    driver: bridge
  backend:
    driver: bridge
    internal: true

volumes:
  app-data:
    driver: local
```

### depends_on avec conditions

```yaml
depends_on:
  postgres:
    condition: service_healthy     # attend le healthcheck ✓
    # condition: service_started   # attend juste le start
    # condition: service_completed_successfully  # pour les init containers
```

**Important** : `depends_on` sans condition attend juste que le conteneur démarre, PAS qu'il soit prêt. Avec `service_healthy`, il attend que le healthcheck passe.

### Profiles — séparer dev et prod

```yaml
services:
  app:
    build: .
    # Pas de profile = toujours démarré

  debug:
    image: busybox
    profiles: ["dev"]
    # Démarré uniquement avec : docker compose --profile dev up

  pgadmin:
    image: dpage/pgadmin4
    profiles: ["dev"]
    # Utile en dev, inutile en prod

  prometheus:
    image: prom/prometheus
    profiles: ["monitoring"]
    # Activé avec : docker compose --profile monitoring up
```

```bash
docker compose up                            # seulement les services sans profile
docker compose --profile dev up              # + services dev
docker compose --profile dev --profile monitoring up  # + dev + monitoring
```

### Variables d'environnement et .env

```bash
# .env (à la racine, à côté du docker-compose.yml)
POSTGRES_PASSWORD=secret123
APP_PORT=8080
IMAGE_TAG=v1.2.3
```

```yaml
# docker-compose.yml
services:
  app:
    image: mon-app:${IMAGE_TAG}      # interpolation depuis .env
    ports:
      - "${APP_PORT}:8080"
    environment:
      DB_PASSWORD: ${POSTGRES_PASSWORD}
```

**Important** : le fichier `.env` est lu automatiquement par Compose. Il ne faut JAMAIS le commiter dans Git.

### Override files

```bash
# docker-compose.yml          → config de base
# docker-compose.override.yml → surcharge automatique (dev)
# docker-compose.prod.yml     → surcharge manuelle (prod)

# Dev (override est lu automatiquement) :
docker compose up

# Prod (spécifier explicitement) :
docker compose -f docker-compose.yml -f docker-compose.prod.yml up
```

```yaml
# docker-compose.yml (base)
services:
  app:
    build: .
    ports:
      - "8080:8080"

# docker-compose.override.yml (dev - automatique)
services:
  app:
    volumes:
      - ./src:/app/src          # hot reload
    environment:
      DEBUG: "true"

# docker-compose.prod.yml
services:
  app:
    restart: always
    deploy:
      resources:
        limits:
          memory: 512M
    environment:
      DEBUG: "false"
```

### Healthchecks par service

```yaml
services:
  postgres:
    image: postgres:16-alpine
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${POSTGRES_USER}"]
      interval: 10s
      timeout: 5s
      retries: 5

  redis:
    image: redis:7-alpine
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5

  nginx:
    image: nginx:alpine
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://localhost:80/"]
      interval: 30s
      timeout: 5s
      retries: 3

  app-node:
    build: .
    healthcheck:
      test: ["CMD", "wget", "-q", "--spider", "http://localhost:8080/health"]
      interval: 30s
      timeout: 5s
      retries: 3
      start_period: 15s

  app-python:
    build: .
    healthcheck:
      test: ["CMD", "python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:8080/health')"]
      interval: 30s
      timeout: 5s
      retries: 3
```

---

## Exercices

### Exercice 1 — Stack complète production-grade

Dossier : `exercice-1-stack-complete/`

#### Objectif

Créer une stack complète avec 5 services interconnectés, healthchecks, réseaux isolés.

#### Architecture cible

```
                    port 80
                      │
                ┌─────▼─────┐
                │   nginx    │  ← reverse proxy
                │  frontend  │
                └─────┬──────┘
                      │
              ┌───────▼───────┐
              │     app       │  ← API backend (Node ou Python)
              │   backend     │
              └───┬───────┬───┘
                  │       │
           ┌──────▼──┐ ┌──▼──────┐
           │postgres │ │  redis  │  ← data layer
           │  :5432  │ │  :6379  │
           └─────────┘ └─────────┘
```

#### Instructions

1. **Backend** : utilise l'app Node.js ou Python de la Phase 01 (ou crée-en une nouvelle)

2. **Nginx** : crée un `nginx.conf` qui reverse-proxy vers l'app :
```nginx
upstream app {
    server app:8080;
}

server {
    listen 80;

    location / {
        proxy_pass http://app;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location /health {
        access_log off;
        proxy_pass http://app;
    }
}
```

3. **Docker Compose** avec :
   - 2 réseaux : `frontend` (nginx + app) et `backend` (app + postgres + redis, internal)
   - Healthchecks sur TOUS les services
   - `depends_on` avec `condition: service_healthy`
   - Volumes nommés pour postgres et redis
   - `.env` pour les variables sensibles
   - Limites de ressources
   - Logging configuré
   - Restart policy

4. **Makefile** :
```makefile
.PHONY: up down logs build clean ps

up:
	docker compose up -d

down:
	docker compose down

down-clean:
	docker compose down -v    # supprime aussi les volumes

build:
	docker compose build --no-cache

logs:
	docker compose logs -f

logs-app:
	docker compose logs -f app

ps:
	docker compose ps

shell-app:
	docker compose exec app /bin/sh

shell-db:
	docker compose exec postgres psql -U $${POSTGRES_USER} -d $${POSTGRES_DB}
```

5. **Fichier `.env.example`** (template à copier en `.env`) :
```
POSTGRES_USER=app
POSTGRES_PASSWORD=changeme
POSTGRES_DB=myapp
REDIS_URL=redis://redis:6379
APP_PORT=8080
```

#### Critères de réussite

- [ ] `make up` lance tout sans erreur
- [ ] `docker compose ps` montre tous les services "healthy"
- [ ] `curl http://localhost` retourne la réponse de l'app (via nginx)
- [ ] Nginx ne peut pas accéder directement à postgres
- [ ] Les données postgres survivent à un `docker compose down` (sans -v)
- [ ] Le `.env` n'est pas commité (dans .gitignore)

---

### Exercice 2 — Profiles dev / prod

Dossier : `exercice-2-profiles-dev-prod/`

#### Objectif

Utiliser les profiles et overrides pour avoir des configurations dev et prod différentes.

#### Instructions

1. Reprends la stack de l'exercice 1

2. Crée 3 fichiers Compose :

**`docker-compose.yml`** (base) :
- Services de base : app, postgres, redis, nginx

**`docker-compose.override.yml`** (dev — auto-chargé) :
- Bind mount du code source pour hot reload
- `DEBUG=true`
- PgAdmin (profile `dev`)
- Redis Commander (profile `dev`)
- Ports exposés pour debug

**`docker-compose.prod.yml`** (prod) :
- Pas de bind mount
- `DEBUG=false`
- Limites de ressources strictes
- Logging configuré
- `restart: always`

3. Mise à jour du Makefile :
```makefile
dev:
	docker compose --profile dev up -d

prod:
	docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d

dev-down:
	docker compose --profile dev down

prod-down:
	docker compose -f docker-compose.yml -f docker-compose.prod.yml down
```

#### Critères de réussite

- [ ] `make dev` lance les services dev avec PgAdmin et Redis Commander
- [ ] `make prod` lance les services prod sans outils de dev
- [ ] En dev : le code se recharge automatiquement
- [ ] En prod : les limites de ressources sont appliquées

---

### Exercice 3 — Healthchecks et résilience

Dossier : `exercice-3-healthchecks/`

#### Objectif

Comprendre le comportement des healthchecks et du restart automatique.

#### Instructions

1. Crée un service qui devient "unhealthy" après 60 secondes :
```python
# Simule un service qui crash après un certain temps
import time
from fastapi import FastAPI

app = FastAPI()
start_time = time.time()

@app.get("/health")
def health():
    uptime = time.time() - start_time
    if uptime > 60:
        return {"status": "error"}, 503  # unhealthy après 60s
    return {"status": "ok"}
```

2. Configure le Compose avec :
   - Healthcheck qui vérifie `/health`
   - `restart: on-failure` ou `restart: unless-stopped`

3. Observe le comportement :
```bash
docker compose up -d
# Attends 60-90 secondes
docker compose ps    # le service doit être "unhealthy"
# Avec restart policy, Docker va le redémarrer
docker compose logs -f app   # observe les restarts
```

4. Documente ce que tu observes dans un fichier `OBSERVATIONS.md`

#### Questions à répondre

- Que se passe-t-il quand le healthcheck échoue ?
- Combien de temps entre "unhealthy" et le restart ?
- Comment les `depends_on: condition: service_healthy` réagissent ?
- Quel est l'impact de `start_period` ?
