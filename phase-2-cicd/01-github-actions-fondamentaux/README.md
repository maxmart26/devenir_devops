# Module 01 - GitHub Actions : Fondamentaux

## Objectifs du module

- Comprendre l'architecture de GitHub Actions
- Maitriser la syntaxe YAML des workflows
- Connaitre les differents types de declencheurs
- Utiliser les runners, expressions, contextes
- Implementer des strategies matrix et du cache

---

## 1. Architecture de GitHub Actions

### Hierarchie des composants

```
┌─────────────────────────────────────────────────────────┐
│                     WORKFLOW                             │
│  (fichier .github/workflows/*.yml)                      │
│                                                         │
│  ┌──────────────────────┐  ┌──────────────────────┐    │
│  │       JOB 1          │  │       JOB 2          │    │
│  │  (runs-on: ubuntu)   │  │  (runs-on: ubuntu)   │    │
│  │                      │  │                      │    │
│  │  ┌────────────────┐  │  │  ┌────────────────┐  │    │
│  │  │    STEP 1      │  │  │  │    STEP 1      │  │    │
│  │  │ actions/       │  │  │  │ actions/       │  │    │
│  │  │ checkout@v4    │  │  │  │ checkout@v4    │  │    │
│  │  └────────────────┘  │  │  └────────────────┘  │    │
│  │  ┌────────────────┐  │  │  ┌────────────────┐  │    │
│  │  │    STEP 2      │  │  │  │    STEP 2      │  │    │
│  │  │ run: npm test  │  │  │  │ run: npm build │  │    │
│  │  └────────────────┘  │  │  └────────────────┘  │    │
│  │  ┌────────────────┐  │  │  ┌────────────────┐  │    │
│  │  │    STEP 3      │  │  │  │    STEP 3      │  │    │
│  │  │ run: npm lint  │  │  │  │ docker push    │  │    │
│  │  └────────────────┘  │  │  └────────────────┘  │    │
│  └──────────────────────┘  └──────────────────────┘    │
│                                                         │
│  ┌──────────────────────┐                              │
│  │       JOB 3          │  needs: [job1, job2]         │
│  │  (depends on 1 & 2)  │                              │
│  └──────────────────────┘                              │
└─────────────────────────────────────────────────────────┘
```

### Definitions cles

| Concept | Description |
|---|---|
| **Workflow** | Processus automatise defini dans un fichier YAML. Declenche par un evenement. |
| **Job** | Ensemble de steps executees sur un meme runner. Les jobs sont paralleles par defaut. |
| **Step** | Action individuelle dans un job. Execute une action ou une commande shell. |
| **Action** | Unite de code reutilisable. Peut etre officielle, communautaire ou personnalisee. |
| **Runner** | Machine virtuelle qui execute les jobs. GitHub-hosted ou self-hosted. |
| **Event** | Ce qui declenche un workflow (push, PR, cron, etc.). |

---

## 2. Fichier de workflow minimal

```yaml
# Emplacement : .github/workflows/ci.yml
name: CI Pipeline

# Quand declencher ce workflow
on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

# Les jobs a executer
jobs:
  build:
    # Sur quel type de machine
    runs-on: ubuntu-latest

    # Les etapes
    steps:
      # Etape 1 : Recuperer le code
      - name: Checkout du code
        uses: actions/checkout@v4

      # Etape 2 : Executer une commande
      - name: Afficher un message
        run: echo "Hello, GitHub Actions !"

      # Etape 3 : Commande multi-lignes
      - name: Informations systeme
        run: |
          echo "OS: $(uname -a)"
          echo "Node: $(node --version || echo 'non installe')"
          echo "Docker: $(docker --version)"
```

---

## 3. Les declencheurs (Events)

### Push et Pull Request

```yaml
on:
  push:
    branches:
      - main
      - 'release/**'          # Toutes les branches release/*
    paths:
      - 'src/**'              # Seulement si src/ change
      - 'package.json'
    paths-ignore:
      - '**.md'               # Ignorer les changements de docs
      - 'docs/**'
    tags:
      - 'v*'                  # Declenche sur les tags v1.0, v2.0, etc.

  pull_request:
    branches: [main]
    types:
      - opened                # PR ouverte
      - synchronize           # Nouveau commit sur la PR
      - reopened              # PR re-ouverte
```

### Declenchement manuel

```yaml
on:
  workflow_dispatch:
    inputs:
      environment:
        description: 'Environnement cible'
        required: true
        default: 'staging'
        type: choice
        options:
          - staging
          - production
      version:
        description: 'Version a deployer'
        required: false
        type: string
      debug:
        description: 'Activer le mode debug'
        required: false
        type: boolean
        default: false
```

Utilisation dans le workflow :
```yaml
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - run: echo "Deploiement vers ${{ inputs.environment }}"
      - run: echo "Version: ${{ inputs.version }}"
      - if: inputs.debug
        run: echo "Mode debug active"
```

### Planification (Cron)

```yaml
on:
  schedule:
    # ┌───────── minute (0-59)
    # │ ┌─────── heure (0-23, UTC)
    # │ │ ┌───── jour du mois (1-31)
    # │ │ │ ┌─── mois (1-12)
    # │ │ │ │ ┌─ jour de la semaine (0-6, 0=dimanche)
    # │ │ │ │ │
    - cron: '0 2 * * 1-5'     # Du lundi au vendredi a 2h UTC
    - cron: '0 6 * * 0'       # Chaque dimanche a 6h UTC
```

### Apres un autre workflow

```yaml
on:
  workflow_run:
    workflows: ["CI"]          # Nom du workflow a surveiller
    types:
      - completed              # Quand il est termine
    branches: [main]
```

---

## 4. Les Runners

### Runners heberges par GitHub

| Runner | Label | Specs |
|---|---|---|
| Ubuntu 22.04 | `ubuntu-latest` | 2 vCPU, 7 Go RAM, 14 Go SSD |
| Ubuntu 24.04 | `ubuntu-24.04` | 2 vCPU, 7 Go RAM, 14 Go SSD |
| Windows Server 2022 | `windows-latest` | 2 vCPU, 7 Go RAM, 14 Go SSD |
| macOS 14 | `macos-latest` | 3 vCPU (M1), 7 Go RAM, 14 Go SSD |

### Logiciels pre-installes sur ubuntu-latest

- Docker, Docker Compose
- Node.js, npm
- Python, pip
- AWS CLI, Azure CLI, gcloud
- Terraform, kubectl, helm
- Git, curl, jq, wget

### Self-hosted runners

```yaml
jobs:
  build:
    runs-on: self-hosted       # Runner auto-heberge
    # Ou avec des labels
    runs-on: [self-hosted, linux, x64, gpu]
```

---

## 5. Expressions et contextes

### Expressions conditionnelles

```yaml
steps:
  # Executer seulement sur la branche main
  - name: Deploy
    if: github.ref == 'refs/heads/main'
    run: ./deploy.sh

  # Executer seulement sur les pull requests
  - name: PR Check
    if: github.event_name == 'pull_request'
    run: ./check-pr.sh

  # Executer meme si une etape precedente a echoue
  - name: Cleanup
    if: always()
    run: ./cleanup.sh

  # Executer seulement si une etape precedente a echoue
  - name: Notifier l'echec
    if: failure()
    run: ./notify-failure.sh

  # Condition combinee
  - name: Deploy production
    if: |
      github.ref == 'refs/heads/main' &&
      github.event_name == 'push' &&
      !contains(github.event.head_commit.message, '[skip deploy]')
    run: ./deploy-prod.sh
```

### Fonctions disponibles dans les expressions

```yaml
# contains() - Verifier si une chaine contient une sous-chaine
if: contains(github.event.head_commit.message, '[skip ci]')

# startsWith() / endsWith()
if: startsWith(github.ref, 'refs/tags/v')

# format() - Formater une chaine
run: echo ${{ format('Hello {0} {1}', 'World', '!') }}

# join() - Joindre un tableau
run: echo ${{ join(matrix.os, ', ') }}

# toJSON() / fromJSON() - Conversion JSON
run: echo '${{ toJSON(github.event) }}'

# hashFiles() - Hash de fichiers (utile pour le cache)
key: ${{ hashFiles('**/package-lock.json') }}
```

### Passer des donnees entre steps

```yaml
steps:
  - name: Generer une valeur
    id: generate
    run: |
      VERSION="1.2.3"
      echo "version=$VERSION" >> $GITHUB_OUTPUT
      echo "sha_short=$(git rev-parse --short HEAD)" >> $GITHUB_OUTPUT

  - name: Utiliser la valeur
    run: |
      echo "Version: ${{ steps.generate.outputs.version }}"
      echo "SHA: ${{ steps.generate.outputs.sha_short }}"
```

### Passer des donnees entre jobs

```yaml
jobs:
  build:
    runs-on: ubuntu-latest
    outputs:
      image-tag: ${{ steps.meta.outputs.tag }}
    steps:
      - id: meta
        run: echo "tag=v1.0.0-$(git rev-parse --short HEAD)" >> $GITHUB_OUTPUT

  deploy:
    needs: build
    runs-on: ubuntu-latest
    steps:
      - run: echo "Deploying image ${{ needs.build.outputs.image-tag }}"
```

---

## 6. Strategie Matrix

La matrix permet d'executer un meme job avec differentes combinaisons de parametres.

```yaml
jobs:
  test:
    runs-on: ${{ matrix.os }}
    strategy:
      fail-fast: false         # Continuer meme si une combinaison echoue
      max-parallel: 4          # Maximum 4 jobs en parallele
      matrix:
        os: [ubuntu-latest, macos-latest]
        node: [18, 20, 22]
        # Cela genere 6 combinaisons (2 OS x 3 versions Node)

        # Exclure une combinaison specifique
        exclude:
          - os: macos-latest
            node: 18

        # Ajouter une combinaison avec des variables supplementaires
        include:
          - os: ubuntu-latest
            node: 22
            experimental: true

    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: ${{ matrix.node }}
      - run: node --version
      - run: npm test
        continue-on-error: ${{ matrix.experimental || false }}
```

---

## 7. Cache

Le cache permet de sauvegarder des dependances entre les executions pour accelerer les pipelines.

```yaml
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      # Cache des dependances npm
      - name: Cache npm
        uses: actions/cache@v4
        id: npm-cache
        with:
          path: ~/.npm
          key: npm-${{ runner.os }}-${{ hashFiles('**/package-lock.json') }}
          restore-keys: |
            npm-${{ runner.os }}-

      # Installer seulement si le cache n'est pas disponible
      - name: Install dependencies
        if: steps.npm-cache.outputs.cache-hit != 'true'
        run: npm ci

      # Cache des couches Docker avec BuildKit
      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Build Docker avec cache
        uses: docker/build-push-action@v5
        with:
          context: .
          push: false
          tags: monapp:latest
          cache-from: type=gha          # Cache GitHub Actions
          cache-to: type=gha,mode=max   # Sauvegarder toutes les couches
```

### Fonctionnement du cache

```
Premier run (cache miss) :
┌─────────┐    ┌──────────┐    ┌───────────────┐
│  Cherche │───>│  Pas de  │───>│  npm install  │──> Sauvegarde
│  le cache│    │  cache   │    │  (60 sec)     │    le cache
└─────────┘    └──────────┘    └───────────────┘

Deuxieme run (cache hit) :
┌─────────┐    ┌──────────┐    ┌───────────────┐
│  Cherche │───>│  Cache   │───>│  Restaure     │──> 5 sec !
│  le cache│    │  trouve  │    │  le cache     │
└─────────┘    └──────────┘    └───────────────┘
```

---

## 8. Concurrence

Eviter que deux deploiements s'executent en meme temps :

```yaml
# Au niveau du workflow
concurrency:
  group: deploy-${{ github.ref }}
  cancel-in-progress: true        # Annuler le run precedent

# Au niveau d'un job
jobs:
  deploy:
    concurrency:
      group: production-deploy
      cancel-in-progress: false    # Attendre (ne pas annuler)
```

---

## 9. Services (conteneurs de support)

Utile pour les tests d'integration avec une base de donnees :

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    services:
      postgres:
        image: postgres:16
        env:
          POSTGRES_USER: testuser
          POSTGRES_PASSWORD: testpass
          POSTGRES_DB: testdb
        ports:
          - 5432:5432
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5

      redis:
        image: redis:7
        ports:
          - 6379:6379
        options: >-
          --health-cmd "redis-cli ping"
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5

    steps:
      - uses: actions/checkout@v4
      - run: npm test
        env:
          DATABASE_URL: postgres://testuser:testpass@localhost:5432/testdb
          REDIS_URL: redis://localhost:6379
```

---

## 10. Erreurs courantes

| Erreur | Cause | Solution |
|---|---|---|
| `The workflow is not valid` | Erreur de syntaxe YAML | Verifier l'indentation (espaces, pas tabs) |
| `Resource not accessible by integration` | Permissions insuffisantes | Ajouter `permissions:` dans le workflow |
| `Context access might be invalid` | Mauvais contexte | Verifier le nom du contexte (github, env, secrets) |
| `Job not found` | `needs:` reference un job inexistant | Verifier le nom exact du job |
| Cache jamais utilise | Cle de cache differente a chaque run | Utiliser `hashFiles()` sur un fichier lock |
| Secret vide | Secret pas configure dans le repo | Settings → Secrets → Actions |
| `Process completed with exit code 1` | Commande shell echouee | Verifier les logs de l'etape |
| `No space left on device` | Disque plein du runner | Ajouter une etape de nettoyage |
| Matrix trop grande | Trop de combinaisons | Reduire avec `exclude:` ou limiter les axes |
| `Error: Timeout` | Job trop long | Ajouter `timeout-minutes:` |

---

## Exercices de ce module

1. **[Exercice 1 - Premier Workflow](exercice-1-premier-workflow/)** : Creer votre premier workflow CI
2. **[Exercice 2 - Pipeline Complet](exercice-2-pipeline-complet/)** : Pipeline multi-jobs avec Docker
3. **[Exercice 3 - Matrix et Cache](exercice-3-matrix-cache/)** : Optimisation avec matrix et cache

---

## Ressources

- [Syntaxe des workflows](https://docs.github.com/en/actions/using-workflows/workflow-syntax-for-github-actions)
- [Contextes et expressions](https://docs.github.com/en/actions/learn-github-actions/contexts)
- [Evenements declencheurs](https://docs.github.com/en/actions/using-workflows/events-that-trigger-workflows)
- [Runners heberges](https://docs.github.com/en/actions/using-github-hosted-runners/about-github-hosted-runners)
- [Cache des dependances](https://docs.github.com/en/actions/using-workflows/caching-dependencies-to-speed-up-workflows)
