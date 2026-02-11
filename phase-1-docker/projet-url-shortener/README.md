# Projet Final Phase 1 — URL Shortener

## Contexte

C'est ton premier projet portfolio. Il doit être **irréprochable** techniquement. Un recruteur qui clone ce repo doit pouvoir faire `make up` et avoir une app qui tourne.

**Durée estimée** : 3-5 jours

## Fonctionnalités

### Core

```
POST /api/shorten
  Body: { "url": "https://www.example.com/very/long/url" }
  Response: { "short_url": "http://localhost/abc123", "code": "abc123" }

GET /:code
  → Redirige (301) vers l'URL originale
  → Incrémente le compteur de clicks

GET /api/stats/:code
  → { "original_url": "...", "clicks": 42, "created_at": "..." }

GET /health
  → { "status": "ok", "postgres": "connected", "redis": "connected" }
```

### Bonus (si le temps)

```
GET /api/stats/:code/details
  → Historique des clicks avec timestamps

DELETE /api/urls/:code
  → Supprimer un short URL (soft delete)

POST /api/shorten (avec expiration)
  Body: { "url": "...", "expires_in": 3600 }
  → Le lien expire après X secondes
```

## Architecture technique

```
                          Port 80
                            │
                     ┌──────▼───────┐
                     │    Nginx     │
                     │  Rate limit  │
                     │  + proxy     │
                     └──┬───────┬───┘
                        │       │
                   /api/*    /:code
                        │       │
                     ┌──▼───────▼──┐
                     │   Backend   │
                     │  (FastAPI   │
                     │   ou Go)    │
                     │   :8080     │
                     └──┬───────┬──┘
                        │       │
                   ┌────▼──┐ ┌──▼─────┐
                   │Postgres│ │ Redis  │
                   │ URLs + │ │ Cache  │
                   │ stats  │ │ hot    │
                   │ :5432  │ │ URLs   │
                   └────────┘ │ :6379  │
                              └────────┘
```

### Flow de redirection (optimisé)

```
1. GET /abc123
2. Check Redis cache → si trouvé → redirect (FAST)
3. Si pas en cache → query PostgreSQL
4. Stocker dans Redis (TTL 1h)
5. Incrémenter le compteur (async, pas bloquant)
6. Redirect 301
```

### Pourquoi Redis + PostgreSQL ?

- **PostgreSQL** : source of truth, stockage durable, requêtes complexes (stats)
- **Redis** : cache des redirections fréquentes, performance (< 1ms vs ~5ms pour PG)
- Les short URLs populaires sont servies depuis le cache → très rapide
- Si Redis tombe, l'app continue de fonctionner (fallback sur PostgreSQL)

## Stack technique recommandée

### Option A — Python (FastAPI) — Recommandé pour commencer
```
Backend : Python 3.12 + FastAPI + asyncpg + redis-py
BDD     : PostgreSQL 16
Cache   : Redis 7
Proxy   : Nginx
```

### Option B — Go — Plus impressionnant en portfolio
```
Backend : Go 1.22 + chi/gin + pgx + go-redis
BDD     : PostgreSQL 16
Cache   : Redis 7
Proxy   : Nginx
```

## Exigences techniques détaillées

### Dockerfiles

Chaque Dockerfile doit :
- [ ] Utiliser un multi-stage build
- [ ] Produire une image optimisée (Go < 20MB, Python < 100MB)
- [ ] Tourner en user non-root
- [ ] Avoir un healthcheck
- [ ] Pas de vulnérabilité CRITICAL (Trivy)

### Docker Compose

```yaml
# Points obligatoires :
services:
  nginx:
    # Reverse proxy avec rate limiting
    # Réseau : frontend uniquement
    # Healthcheck

  backend:
    # App principale
    # Réseaux : frontend + backend
    # depends_on postgres et redis (healthy)
    # Healthcheck
    # Variables d'env depuis .env

  postgres:
    # Réseau : backend (internal)
    # Volume persistant
    # Script init.sql
    # Healthcheck: pg_isready

  redis:
    # Réseau : backend (internal)
    # Volume persistant (optionnel pour du cache)
    # Healthcheck: redis-cli ping
    # Config : maxmemory + eviction policy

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

### Nginx — Rate limiting

```nginx
# Limiter à 10 requêtes/seconde par IP
limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;

upstream backend {
    server backend:8080;
}

server {
    listen 80;

    # API endpoints
    location /api/ {
        limit_req zone=api burst=20 nodelay;
        proxy_pass http://backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    # Redirections (short URLs)
    location / {
        limit_req zone=api burst=50 nodelay;
        proxy_pass http://backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    # Health check
    location /health {
        access_log off;
        proxy_pass http://backend;
    }
}
```

### Base de données

```sql
-- init.sql
CREATE TABLE IF NOT EXISTS urls (
    id SERIAL PRIMARY KEY,
    code VARCHAR(10) UNIQUE NOT NULL,
    original_url TEXT NOT NULL,
    clicks INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP,
    deleted_at TIMESTAMP
);

CREATE INDEX idx_urls_code ON urls(code);
CREATE INDEX idx_urls_created_at ON urls(created_at);
```

### Redis config

```yaml
# Dans le Compose
redis:
  image: redis:7-alpine
  command: redis-server --maxmemory 64mb --maxmemory-policy allkeys-lru
  # allkeys-lru : quand la mémoire est pleine, supprime les clés les moins utilisées
```

## Makefile complet

```makefile
.PHONY: help up down build logs test clean dev scan backup

help: ## Affiche cette aide
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-15s\033[0m %s\n", $$1, $$2}'

build: ## Build toutes les images
	docker compose build

up: build ## Lance la stack
	docker compose up -d
	@echo "Waiting for services to be healthy..."
	@sleep 5
	@$(MAKE) ps

down: ## Arrête la stack
	docker compose down

dev: ## Lance avec les outils de dev
	docker compose --profile dev up -d

clean: ## Arrête et supprime tout
	docker compose down -v --remove-orphans

logs: ## Affiche les logs
	docker compose logs -f

logs-%: ## Logs d'un service spécifique (ex: make logs-backend)
	docker compose logs -f $*

ps: ## État des services
	docker compose ps

test: ## Tests d'intégration
	@echo "=== Health Check ==="
	@curl -sf http://localhost/health | python3 -m json.tool
	@echo ""
	@echo "=== Shorten URL ==="
	@curl -sf -X POST http://localhost/api/shorten \
		-H "Content-Type: application/json" \
		-d '{"url":"https://github.com"}' | python3 -m json.tool
	@echo ""
	@echo "=== List recent ==="
	@curl -sf http://localhost/api/stats/latest 2>/dev/null | python3 -m json.tool || echo "Endpoint not implemented yet"

scan: ## Scan de sécurité des images
	@echo "=== Scanning images ==="
	@docker compose config --images | while read img; do \
		echo "--- Scanning $$img ---"; \
		trivy image --severity HIGH,CRITICAL "$$img"; \
	done

backup: ## Backup de la BDD
	@mkdir -p backups
	@docker compose exec -T postgres pg_dump -U $${POSTGRES_USER:-app} $${POSTGRES_DB:-urlshortener} | \
		gzip > backups/backup_$$(date +%Y%m%d_%H%M%S).sql.gz
	@echo "Backup saved to backups/"
```

## Structure du projet

```
projet-url-shortener/
├── README.md                 ← README professionnel (voir template ci-dessous)
├── docker-compose.yml
├── docker-compose.override.yml
├── .env.example
├── .gitignore
├── Makefile
├── backend/
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── requirements.txt      (Python) ou go.mod (Go)
│   └── app/
│       ├── main.py            (Python) ou main.go (Go)
│       ├── models.py
│       ├── database.py
│       ├── cache.py
│       └── ...
├── nginx/
│   └── nginx.conf
├── db/
│   └── init.sql
├── scripts/
│   ├── backup.sh
│   └── restore.sh
└── docs/
    └── architecture.md        (schéma d'architecture détaillé)
```

## Template README professionnel

```markdown
# URL Shortener

A production-grade URL shortener built with [FastAPI/Go], PostgreSQL, Redis, and Nginx.
Fully containerized with Docker.

## Architecture

[Insère ton schéma ici]

## Quick Start

### Prerequisites
- Docker & Docker Compose v2
- Make

### Run
\`\`\`bash
cp .env.example .env
make up
\`\`\`

The app is available at http://localhost

### Usage
\`\`\`bash
# Shorten a URL
curl -X POST http://localhost/api/shorten \
    -H "Content-Type: application/json" \
    -d '{"url":"https://github.com"}'

# Access the short URL
curl -L http://localhost/<code>
\`\`\`

## Tech Stack

| Component | Technology | Purpose |
|-----------|-----------|---------|
| Backend | FastAPI / Go | API + redirect logic |
| Database | PostgreSQL 16 | Persistent storage |
| Cache | Redis 7 | Hot URL caching |
| Proxy | Nginx | Reverse proxy + rate limiting |

## Features

- Multi-stage Docker builds (optimized images)
- Non-root containers
- Health checks on all services
- Network isolation (frontend/backend)
- Rate limiting
- Redis caching with LRU eviction
- Database backups
- Security scanning (Trivy)

## Development

\`\`\`bash
make dev    # Lance avec PgAdmin + Redis Commander
make logs   # Voir les logs
make test   # Lancer les tests d'intégration
make scan   # Scanner les images
\`\`\`

## Commands

Run `make help` to see all available commands.
```

## Critères de validation finale

### Must have

- [ ] `git clone` + `cp .env.example .env` + `make up` → tout fonctionne
- [ ] Shorten → redirect → stats fonctionne end-to-end
- [ ] Redis cache fonctionne (les redirections fréquentes sont rapides)
- [ ] Données persistent après restart
- [ ] Rate limiting fonctionne
- [ ] 0 vulnérabilité CRITICAL (Trivy)
- [ ] Aucun conteneur root
- [ ] README professionnel avec architecture

### Nice to have

- [ ] Expiration des liens
- [ ] Backup/restore automatisé
- [ ] Tests unitaires dans le pipeline de build
- [ ] Custom domain support
- [ ] Analytics dashboard simple

## Après ce projet

Tu as maintenant :
1. Un projet portfolio concret sur GitHub
2. La maîtrise complète de Docker en contexte production
3. Les bases pour attaquer la Phase 2 (CI/CD) — tu vas automatiser le build et déploiement de CE projet

**Commit tout sur GitHub avec un README propre avant de passer à la Phase 2.**
