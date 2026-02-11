# Mini-projet — API Microservices conteneurisée

## Contexte

Tu vas construire une stack microservices complète qui intègre TOUT ce que tu as appris dans les modules 01 à 07. C'est le projet de consolidation avant le projet final.

**Durée estimée** : 2-3 jours

## Architecture

```
                        Port 80
                          │
                    ┌─────▼──────┐
                    │   Nginx    │
                    │  (reverse  │
                    │   proxy)   │
                    └──┬─────┬───┘
                       │     │
              ┌────────▼┐   ┌▼────────┐
              │  Auth   │   │   API   │
              │ Service │   │ Service │
              │ :3001   │   │ :3002   │
              └────┬────┘   └────┬────┘
                   │             │
              ┌────▼─────────────▼────┐
              │      PostgreSQL       │
              │        :5432          │
              └───────────────────────┘
              ┌───────────────────────┐
              │        Redis          │
              │        :6379          │
              └───────────────────────┘
```

## Services à créer

### 1. Auth Service (Node.js ou Python)

Endpoints :
```
POST /auth/register   → créer un user (stocké dans PostgreSQL)
POST /auth/login      → retourner un token (stocké dans Redis avec TTL)
GET  /auth/verify     → vérifier un token (lookup dans Redis)
GET  /auth/health     → healthcheck
```

Pas besoin de JWT complexe — un simple UUID comme token suffit. L'objectif est Docker, pas le code.

### 2. API Service (Node.js ou Python)

Endpoints :
```
GET  /api/items       → lister les items (depuis PostgreSQL)
POST /api/items       → créer un item (header: Authorization: <token>)
GET  /api/items/:id   → détail d'un item
GET  /api/health      → healthcheck
```

Le service API appelle le Auth Service pour vérifier les tokens.

### 3. Nginx (reverse proxy)

```nginx
upstream auth {
    server auth-service:3001;
}

upstream api {
    server api-service:3002;
}

server {
    listen 80;

    location /auth/ {
        proxy_pass http://auth/auth/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /api/ {
        proxy_pass http://api/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /health {
        access_log off;
        return 200 'OK';
        add_header Content-Type text/plain;
    }
}
```

### 4. PostgreSQL

- Volume persistant
- Script d'initialisation (tables users + items)
- Healthcheck

### 5. Redis

- Volume persistant
- Healthcheck
- Utilisé pour le cache des tokens

## Exigences techniques

### Docker

- [ ] Chaque service a son propre Dockerfile multi-stage
- [ ] Images < 200MB chacune
- [ ] Aucun service ne tourne en root
- [ ] `.dockerignore` pour chaque service
- [ ] Healthchecks sur tous les services

### Compose

- [ ] 2 réseaux : `frontend` (nginx + services) et `backend` (services + BDD, internal)
- [ ] Volumes nommés pour PostgreSQL et Redis
- [ ] `depends_on` avec `condition: service_healthy`
- [ ] `.env` pour les variables sensibles (pas committé)
- [ ] `.env.example` committé comme template
- [ ] Profiles : `dev` (avec PgAdmin + Redis Commander)
- [ ] Limites de ressources sur chaque service
- [ ] Logging configuré

### Makefile

```makefile
.PHONY: help up down build logs test clean dev prod

help: ## Affiche cette aide
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

build: ## Build toutes les images
	docker compose build

up: ## Lance la stack
	docker compose up -d

down: ## Arrête la stack
	docker compose down

dev: ## Lance la stack avec les outils de dev
	docker compose --profile dev up -d

clean: ## Arrête et supprime tout (volumes inclus)
	docker compose down -v

logs: ## Affiche les logs de tous les services
	docker compose logs -f

test: ## Lance les tests d'intégration
	@echo "=== Testing health endpoints ==="
	@curl -sf http://localhost/health && echo " ✓ Nginx" || echo " ✗ Nginx"
	@curl -sf http://localhost/auth/health && echo " ✓ Auth Service" || echo " ✗ Auth Service"
	@curl -sf http://localhost/api/health && echo " ✓ API Service" || echo " ✗ API Service"
	@echo ""
	@echo "=== Testing registration ==="
	@curl -sf -X POST http://localhost/auth/register \
		-H "Content-Type: application/json" \
		-d '{"username":"testuser","password":"testpass"}' && echo " ✓ Register" || echo " ✗ Register"
	@echo ""
	@echo "=== Testing login ==="
	@curl -sf -X POST http://localhost/auth/login \
		-H "Content-Type: application/json" \
		-d '{"username":"testuser","password":"testpass"}' && echo " ✓ Login" || echo " ✗ Login"

ps: ## Affiche l'état des services
	docker compose ps

shell-%: ## Ouvre un shell dans un service (ex: make shell-auth-service)
	docker compose exec $* /bin/sh
```

## Structure du projet

```
mini-projet-microservices/
├── docker-compose.yml
├── docker-compose.override.yml    (dev)
├── .env.example
├── .gitignore
├── Makefile
├── README.md
├── auth-service/
│   ├── Dockerfile
│   ├── .dockerignore
│   └── src/
│       └── ...
├── api-service/
│   ├── Dockerfile
│   ├── .dockerignore
│   └── src/
│       └── ...
├── nginx/
│   ├── nginx.conf
│   └── Dockerfile          (optionnel, si tu customises nginx)
├── db/
│   └── init.sql
└── scripts/
    ├── test.sh
    └── backup.sh
```

## Critères de validation

### Fonctionnel

```bash
make up
# Attendre que tout soit healthy
make ps
# Tous les services "healthy"

make test
# Tous les tests passent

# Test manuel complet :
# 1. Register
curl -X POST http://localhost/auth/register \
    -H "Content-Type: application/json" \
    -d '{"username":"max","password":"secret"}'

# 2. Login (récupère le token)
TOKEN=$(curl -s -X POST http://localhost/auth/login \
    -H "Content-Type: application/json" \
    -d '{"username":"max","password":"secret"}' | jq -r '.token')

# 3. Créer un item (avec le token)
curl -X POST http://localhost/api/items \
    -H "Content-Type: application/json" \
    -H "Authorization: $TOKEN" \
    -d '{"name":"Mon item","description":"Test"}'

# 4. Lister les items
curl http://localhost/api/items
```

### Technique

- [ ] `make up` lance tout sans erreur
- [ ] `make test` passe
- [ ] Les données survivent à `make down` + `make up`
- [ ] Les données sont perdues avec `make clean`
- [ ] Les images sont optimisées (< 200MB chacune)
- [ ] Aucun service ne tourne en root
- [ ] `trivy image` → 0 CRITICAL sur chaque image

### Documentation

- [ ] README avec instructions claires
- [ ] `.env.example` documenté
- [ ] Architecture schématisée dans le README
