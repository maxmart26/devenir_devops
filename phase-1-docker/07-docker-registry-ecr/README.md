# 07 — Docker Registry & AWS ECR

## Théorie

### Qu'est-ce qu'un registry ?

Un registry est un serveur qui stocke et distribue des images Docker. C'est l'équivalent de GitHub mais pour les images Docker.

```
Build local → Push au registry → Pull depuis le serveur de prod

docker build → docker push → docker pull (sur le serveur)
```

### Les registries courants

| Registry | Type | Usage |
|----------|------|-------|
| Docker Hub | Public/Privé | Images publiques, projets perso |
| AWS ECR | Privé | Production AWS |
| GitHub Container Registry (ghcr.io) | Public/Privé | Projets GitHub |
| Google Artifact Registry | Privé | Production GCP |
| Registry self-hosted | Privé | On-premise |

### Docker Hub — les bases

```bash
# Login
docker login

# Tagger pour push
docker tag mon-app:v1 username/mon-app:v1

# Push
docker push username/mon-app:v1

# Pull
docker pull username/mon-app:v1
```

### AWS ECR (Elastic Container Registry)

ECR est le registry Docker managé d'AWS. C'est là que tu stockeras tes images en production AWS.

```bash
# 1. Créer un repo ECR (via AWS CLI)
aws ecr create-repository \
    --repository-name mon-app \
    --image-scanning-configuration scanOnPush=true \
    --region eu-west-1

# 2. S'authentifier auprès d'ECR
aws ecr get-login-password --region eu-west-1 | \
    docker login --username AWS --password-stdin \
    123456789012.dkr.ecr.eu-west-1.amazonaws.com

# 3. Tagger l'image pour ECR
docker tag mon-app:v1 \
    123456789012.dkr.ecr.eu-west-1.amazonaws.com/mon-app:v1

# 4. Push
docker push 123456789012.dkr.ecr.eu-west-1.amazonaws.com/mon-app:v1

# 5. Lister les images
aws ecr list-images --repository-name mon-app

# 6. Describe les images (voir les scans de vulnérabilités)
aws ecr describe-image-scan-findings \
    --repository-name mon-app \
    --image-id imageTag=v1
```

### Tags et versioning

```bash
# MAUVAIS — :latest ne veut rien dire en production
docker push app:latest

# BON — version sémantique
docker push app:1.2.3
docker push app:1.2.3-alpine

# BON — hash du commit Git
docker push app:abc123f

# BON — les deux (tag + latest pour la dernière version stable)
docker push app:1.2.3
docker push app:latest    # pointe vers 1.2.3

# EN PRATIQUE dans un pipeline CI/CD :
# - PR/branch : app:pr-123, app:feature-login
# - Main : app:main-abc123f, app:latest
# - Release : app:v1.2.3, app:latest
```

### Lifecycle policies ECR

ECR permet de nettoyer automatiquement les vieilles images :

```json
{
  "rules": [
    {
      "rulePriority": 1,
      "description": "Garder les 10 dernières images taguées",
      "selection": {
        "tagStatus": "tagged",
        "tagPrefixList": ["v"],
        "countType": "imageCountMoreThan",
        "countNumber": 10
      },
      "action": {
        "type": "expire"
      }
    },
    {
      "rulePriority": 2,
      "description": "Supprimer les images non taguées après 7 jours",
      "selection": {
        "tagStatus": "untagged",
        "countType": "sinceImagePushed",
        "countUnit": "days",
        "countNumber": 7
      },
      "action": {
        "type": "expire"
      }
    }
  ]
}
```

---

## Exercices

### Exercice 1 — Registry local

Dossier : `exercice-1-registry-local/`

#### Objectif

Déployer un registry Docker privé local pour comprendre le fonctionnement.

#### Instructions

1. Lance un registry local :
```yaml
# docker-compose.yml
services:
  registry:
    image: registry:2
    ports:
      - "5000:5000"
    volumes:
      - registry-data:/var/lib/registry
    environment:
      REGISTRY_STORAGE_DELETE_ENABLED: "true"

  registry-ui:
    image: joxit/docker-registry-ui
    ports:
      - "8080:80"
    environment:
      REGISTRY_TITLE: "Mon Registry Local"
      REGISTRY_URL: http://registry:5000
      SINGLE_REGISTRY: "true"
    depends_on:
      - registry

volumes:
  registry-data:
```

2. Push une image vers ton registry local :
```bash
docker compose up -d

# Tag pour le registry local
docker tag mon-app:v1 localhost:5000/mon-app:v1

# Push
docker push localhost:5000/mon-app:v1

# Vérifier via l'API
curl http://localhost:5000/v2/_catalog
curl http://localhost:5000/v2/mon-app/tags/list

# Pull depuis le registry
docker rmi localhost:5000/mon-app:v1   # supprime local
docker pull localhost:5000/mon-app:v1  # re-pull depuis registry

# UI : ouvre http://localhost:8080
```

3. Teste le push de 3 versions différentes de ton app

#### Critères de réussite

- [ ] Le registry local fonctionne
- [ ] Tu peux push/pull des images
- [ ] L'API REST du registry répond
- [ ] L'UI affiche les images

---

### Exercice 2 — Push vers ECR

Dossier : `exercice-2-ecr-push/`

#### Objectif

Pousser une image vers AWS ECR. Cet exercice nécessite un compte AWS.

**Si tu n'as pas encore de compte AWS**, documente les commandes et fais cet exercice quand tu attaqueras la Phase 4. Pour l'instant, lis et comprends le flow.

#### Instructions

1. Crée un script `ecr-setup.sh` :
```bash
#!/bin/bash
set -euo pipefail

REGION="eu-west-1"
REPO_NAME="mon-app"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ECR_URI="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"

echo "=== Creating ECR repository ==="
aws ecr create-repository \
    --repository-name "$REPO_NAME" \
    --image-scanning-configuration scanOnPush=true \
    --region "$REGION" \
    2>/dev/null || echo "Repository already exists"

echo "=== Logging in to ECR ==="
aws ecr get-login-password --region "$REGION" | \
    docker login --username AWS --password-stdin "$ECR_URI"

echo "=== ECR URI: ${ECR_URI}/${REPO_NAME} ==="
```

2. Crée un script `ecr-push.sh` :
```bash
#!/bin/bash
set -euo pipefail

REGION="eu-west-1"
REPO_NAME="mon-app"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ECR_URI="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"
IMAGE_TAG=${1:-latest}

echo "=== Building image ==="
docker build -t "${REPO_NAME}:${IMAGE_TAG}" .

echo "=== Tagging for ECR ==="
docker tag "${REPO_NAME}:${IMAGE_TAG}" "${ECR_URI}/${REPO_NAME}:${IMAGE_TAG}"

echo "=== Pushing to ECR ==="
docker push "${ECR_URI}/${REPO_NAME}:${IMAGE_TAG}"

echo "=== Verifying ==="
aws ecr describe-images \
    --repository-name "$REPO_NAME" \
    --region "$REGION" \
    --query 'imageDetails[*].{Tag:imageTags[0],Size:imageSizeInBytes,Pushed:imagePushedAt}' \
    --output table

echo "=== Done! Image: ${ECR_URI}/${REPO_NAME}:${IMAGE_TAG} ==="
```

3. Crée un script `ecr-cleanup.sh` :
```bash
#!/bin/bash
set -euo pipefail

REGION="eu-west-1"
REPO_NAME="mon-app"

echo "=== Deleting all images ==="
aws ecr batch-delete-image \
    --repository-name "$REPO_NAME" \
    --region "$REGION" \
    --image-ids "$(aws ecr list-images --repository-name "$REPO_NAME" --region "$REGION" --query 'imageIds' --output json)" \
    2>/dev/null || echo "No images to delete"

echo "=== Deleting repository ==="
aws ecr delete-repository \
    --repository-name "$REPO_NAME" \
    --region "$REGION" \
    --force

echo "=== Done ==="
```

#### Critères de réussite

- [ ] Les scripts sont écrits et documentés
- [ ] Tu comprends le flow : auth → tag → push
- [ ] Tu sais que le login ECR expire après 12h
- [ ] Tu connais les lifecycle policies
