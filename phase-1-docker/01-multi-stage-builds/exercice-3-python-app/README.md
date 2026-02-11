# Exercice 3 — Multi-stage build Python

## Objectif

Créer une API REST avec FastAPI, la containeriser avec un multi-stage build.
**Image finale < 100MB.**

Python est le cas le plus piégeux pour le multi-stage car les dépendances compilées (wheels) sont liées au système.

## Instructions

### Étape 1 — Créer l'application

Crée `requirements.txt` :

```
fastapi==0.109.0
uvicorn[standard]==0.27.0
```

Crée `app/main.py` :

```python
from fastapi import FastAPI
from datetime import datetime
import os

app = FastAPI(title="Python Multi-stage Demo", version="1.0.0")


@app.get("/health")
def health():
    return {
        "status": "ok",
        "timestamp": datetime.now().isoformat(),
        "version": "1.0.0",
    }


@app.get("/")
def root():
    return {"message": "Hello from Python multi-stage build!"}


@app.get("/items")
def items():
    return [
        {"id": 1, "name": "Item A", "price": 10.99},
        {"id": 2, "name": "Item B", "price": 24.50},
        {"id": 3, "name": "Item C", "price": 5.00},
    ]
```

Crée `app/__init__.py` (fichier vide) :

```python
```

### Étape 2 — Le piège Python

Contrairement à Go (binaire statique) ou Node (interprété), Python a des dépendances compilées (C extensions). Les wheels compilées sur Alpine ne fonctionnent pas forcément sur Debian et vice-versa.

**Deux approches** :

#### Approche 1 — Virtual env (recommandé)

```dockerfile
# Builder : installe dans un venv, copie le venv entier
FROM python:3.12-slim AS builder
WORKDIR /app
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

FROM python:3.12-slim
# Copier le venv depuis le builder
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
```

#### Approche 2 — Wheels (avancé)

```dockerfile
# Builder : compile les wheels
FROM python:3.12-slim AS builder
WORKDIR /wheels
COPY requirements.txt .
RUN pip wheel --no-cache-dir --wheel-dir=/wheels -r requirements.txt

FROM python:3.12-slim
COPY --from=builder /wheels /wheels
RUN pip install --no-cache-dir /wheels/*.whl && rm -rf /wheels
```

### Étape 3 — Dockerfile multi-stage (à toi de jouer)

Contraintes :

**Stage 1 — `builder`** :
- Base : `python:3.12-slim`
- Créer un virtualenv dans `/opt/venv`
- Installer les dépendances dans le venv
- Utiliser `--no-cache-dir` avec pip (pas de cache inutile dans l'image)

**Stage 2 — `runtime`** :
- Base : `python:3.12-slim`
- Créer un user non-root
- Copier le virtualenv depuis le builder
- Copier le code applicatif
- Configurer le PATH pour utiliser le venv
- Définir `PYTHONDONTWRITEBYTECODE=1` (pas de fichiers .pyc)
- Définir `PYTHONUNBUFFERED=1` (logs immédiats, pas de buffer)
- User non-root
- Healthcheck
- CMD : `uvicorn app.main:app --host 0.0.0.0 --port 8080`

### Étape 4 — .dockerignore

```
__pycache__
*.pyc
*.pyo
.git
*.md
Dockerfile*
docker-compose.yml
.env
.venv
venv
.pytest_cache
.mypy_cache
.coverage
htmlcov
dist
build
*.egg-info
```

### Étape 5 — Build et vérification

```bash
docker build -t python-api:v1 .
docker images python-api

docker run -d --name python-api -p 8082:8080 python-api:v1

curl http://localhost:8082/
curl http://localhost:8082/health
curl http://localhost:8082/items

# FastAPI génère automatiquement la doc Swagger
curl http://localhost:8082/docs
# Ouvre dans un navigateur : http://localhost:8082/docs

docker exec python-api whoami
docker stop python-api && docker rm python-api
```

## Critères de réussite

- [ ] Image finale < 100MB
- [ ] FastAPI fonctionne avec les 3 endpoints
- [ ] `/docs` affiche la documentation Swagger
- [ ] Process non-root
- [ ] `PYTHONDONTWRITEBYTECODE=1` et `PYTHONUNBUFFERED=1` définis
- [ ] Healthcheck configuré
- [ ] Le virtualenv est correctement copié

## Pourquoi `python:3.12-slim` et pas `alpine` ?

Alpine utilise `musl` au lieu de `glibc`. Beaucoup de packages Python (numpy, pandas, psycopg2) ont des extensions C compilées pour glibc. Sur Alpine :
- La compilation est plus lente (pas de wheels pré-compilées)
- Certains packages sont incompatibles
- L'image finale est parfois PLUS grosse (à cause des dépendances de compilation)

**Règle** : utilise `python:3.12-slim` (Debian) sauf si tu as une raison spécifique d'utiliser Alpine.

## Variables d'environnement Python importantes

```dockerfile
# Pas de fichiers .pyc (inutiles dans un conteneur)
ENV PYTHONDONTWRITEBYTECODE=1

# Pas de buffering sur stdout/stderr (logs immédiats)
ENV PYTHONUNBUFFERED=1

# Pas de vérification de version pip au lancement
ENV PIP_DISABLE_PIP_VERSION_CHECK=1

# Pas de cache pip
ENV PIP_NO_CACHE_DIR=1
```

## Bonus

- [ ] Ajouter un stage de test avec pytest
- [ ] Ajouter un stage de lint avec ruff
- [ ] Essayer avec Alpine et comparer les tailles et temps de build
- [ ] Ajouter un endpoint qui se connecte à une base de données (pour la suite)
