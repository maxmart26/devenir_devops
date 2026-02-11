# Cheatsheet - GitHub Actions

> Reference rapide pour GitHub Actions. Gardez cette page ouverte pendant vos exercices.

---

## Structure d'un workflow

```yaml
name: Nom du workflow              # Nom affiche dans l'onglet Actions

on:                                 # Declencheurs
  push:
    branches: [main]
  pull_request:
    branches: [main]

permissions:                        # Permissions du token GITHUB_TOKEN
  contents: read

env:                                # Variables globales
  NODE_ENV: production

jobs:                               # Un ou plusieurs jobs
  nom-du-job:
    runs-on: ubuntu-latest          # Type de runner
    steps:                          # Etapes du job
      - uses: actions/checkout@v4   # Action externe
      - run: echo "Hello"          # Commande shell
```

---

## Declencheurs (on:)

```yaml
# Push sur des branches specifiques
on:
  push:
    branches: [main, develop]
    paths: ['src/**', '*.json']        # Seulement si ces fichiers changent
    paths-ignore: ['docs/**']          # Ignorer ces chemins
    tags: ['v*']                       # Sur creation de tags

# Pull Request
on:
  pull_request:
    branches: [main]
    types: [opened, synchronize, reopened]

# Planification (cron)
on:
  schedule:
    - cron: '0 2 * * 1'               # Chaque lundi a 2h UTC

# Declenchement manuel
on:
  workflow_dispatch:
    inputs:
      environment:
        description: 'Environnement cible'
        required: true
        default: 'staging'
        type: choice
        options: [staging, production]

# Appel depuis un autre workflow
on:
  workflow_call:
    inputs:
      image-tag:
        required: true
        type: string
    secrets:
      aws-role-arn:
        required: true

# Apres un autre workflow
on:
  workflow_run:
    workflows: ["CI"]
    types: [completed]
```

---

## Contextes et expressions

```yaml
# Contexte github
${{ github.sha }}                     # Hash du commit
${{ github.ref }}                     # Ref complete (refs/heads/main)
${{ github.ref_name }}                # Nom de branche (main)
${{ github.event_name }}              # Type d'evenement (push, pull_request)
${{ github.repository }}              # owner/repo
${{ github.actor }}                   # Utilisateur qui a declenche
${{ github.run_id }}                  # ID unique du run
${{ github.run_number }}              # Numero du run
${{ github.workspace }}               # Chemin du workspace

# Contexte env
${{ env.MA_VARIABLE }}

# Contexte secrets
${{ secrets.MON_SECRET }}

# Contexte needs (outputs d'un job precedent)
${{ needs.build.outputs.image-tag }}

# Contexte steps (outputs d'une etape precedente)
${{ steps.mon-step.outputs.result }}

# Contexte matrix
${{ matrix.node-version }}

# Contexte runner
${{ runner.os }}                      # Linux, Windows, macOS
${{ runner.arch }}                    # X64, ARM64
```

---

## Conditions (if:)

```yaml
# Conditions simples
if: github.ref == 'refs/heads/main'
if: github.event_name == 'pull_request'
if: success()                          # Job/step precedent reussi
if: failure()                          # Job/step precedent echoue
if: always()                           # Toujours executer
if: cancelled()                        # Si annule

# Conditions combinees
if: github.ref == 'refs/heads/main' && github.event_name == 'push'
if: contains(github.event.head_commit.message, '[skip ci]') == false

# Verifier un output
if: steps.cache.outputs.cache-hit != 'true'
if: needs.build.result == 'success'
```

---

## Jobs et dependances

```yaml
jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - run: echo "Linting..."

  test:
    runs-on: ubuntu-latest
    needs: lint                        # Depend de lint
    steps:
      - run: echo "Testing..."

  build:
    runs-on: ubuntu-latest
    needs: [lint, test]                # Depend de lint ET test
    outputs:
      image-tag: ${{ steps.meta.outputs.tags }}
    steps:
      - id: meta
        run: echo "tags=v1.0" >> $GITHUB_OUTPUT

  deploy:
    runs-on: ubuntu-latest
    needs: build
    if: github.ref == 'refs/heads/main'
    environment: production            # Environnement avec protection
    steps:
      - run: echo "Deploying ${{ needs.build.outputs.image-tag }}"
```

---

## Matrix strategy

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    strategy:
      fail-fast: false                 # Ne pas arreter les autres si un echoue
      max-parallel: 3                  # Max 3 en parallele
      matrix:
        node-version: [18, 20, 22]
        os: [ubuntu-latest, macos-latest]
        exclude:                       # Exclure des combinaisons
          - node-version: 18
            os: macos-latest
        include:                       # Ajouter des combinaisons
          - node-version: 22
            os: ubuntu-latest
            experimental: true
    steps:
      - uses: actions/setup-node@v4
        with:
          node-version: ${{ matrix.node-version }}
```

---

## Cache

```yaml
# Cache npm
- uses: actions/cache@v4
  with:
    path: ~/.npm
    key: npm-${{ runner.os }}-${{ hashFiles('**/package-lock.json') }}
    restore-keys: |
      npm-${{ runner.os }}-

# Cache pip
- uses: actions/cache@v4
  with:
    path: ~/.cache/pip
    key: pip-${{ runner.os }}-${{ hashFiles('**/requirements.txt') }}

# Cache Docker layers
- uses: actions/cache@v4
  with:
    path: /tmp/.buildx-cache
    key: docker-${{ runner.os }}-${{ hashFiles('Dockerfile') }}
    restore-keys: |
      docker-${{ runner.os }}-
```

---

## Actions courantes

```yaml
# Checkout du code
- uses: actions/checkout@v4
  with:
    fetch-depth: 0                     # Historique complet

# Setup Node.js
- uses: actions/setup-node@v4
  with:
    node-version: '20'
    cache: 'npm'

# Setup Python
- uses: actions/setup-python@v5
  with:
    python-version: '3.12'
    cache: 'pip'

# Login Docker ECR
- uses: aws-actions/amazon-ecr-login@v2

# Configure AWS credentials (OIDC)
- uses: aws-actions/configure-aws-credentials@v4
  with:
    role-to-assume: ${{ secrets.AWS_ROLE_ARN }}
    aws-region: eu-west-1

# Build et push Docker
- uses: docker/build-push-action@v5
  with:
    context: .
    push: true
    tags: ${{ steps.meta.outputs.tags }}
    cache-from: type=gha
    cache-to: type=gha,mode=max

# Upload artifact
- uses: actions/upload-artifact@v4
  with:
    name: test-results
    path: coverage/

# Download artifact
- uses: actions/download-artifact@v4
  with:
    name: test-results
```

---

## Secrets et variables

```yaml
# Utiliser un secret
env:
  DATABASE_URL: ${{ secrets.DATABASE_URL }}

# Masquer une valeur dans les logs
- run: |
    echo "::add-mask::${{ steps.token.outputs.value }}"

# Definir une variable d'environnement pour les steps suivants
- run: echo "IMAGE_TAG=v1.0.0" >> $GITHUB_ENV

# Definir un output pour les jobs suivants
- run: echo "tag=v1.0.0" >> $GITHUB_OUTPUT
  id: version

# Variables d'environnement GitHub (predefinies)
- run: |
    echo "Repo: $GITHUB_REPOSITORY"
    echo "SHA: $GITHUB_SHA"
    echo "Ref: $GITHUB_REF"
    echo "Workflow: $GITHUB_WORKFLOW"
```

---

## Environnements

```yaml
jobs:
  deploy-staging:
    runs-on: ubuntu-latest
    environment:
      name: staging
      url: https://staging.monapp.com
    steps:
      - run: echo "Deploy to staging"

  deploy-production:
    runs-on: ubuntu-latest
    needs: deploy-staging
    environment:
      name: production
      url: https://monapp.com
    steps:
      - run: echo "Deploy to production"
```

---

## Commandes de workflow

```yaml
# Grouper les logs
- run: |
    echo "::group::Installation des dependances"
    npm install
    echo "::endgroup::"

# Avertissement
- run: echo "::warning file=app.js,line=1::Attention, version depreciee"

# Erreur
- run: echo "::error file=app.js,line=10::Erreur critique"

# Debug (visible si ACTIONS_STEP_DEBUG=true)
- run: echo "::debug::Information de debug"

# Masquer une valeur
- run: echo "::add-mask::valeur-sensible"

# Arreter le workflow
- run: echo "::error::Echec critique" && exit 1
```

---

## Permissions du GITHUB_TOKEN

```yaml
permissions:
  contents: read          # Lire le code
  packages: write         # Pousser des packages
  id-token: write         # OIDC (authentification AWS)
  pull-requests: write    # Commenter les PR
  issues: write           # Creer/modifier les issues
  actions: read           # Lire les workflows
  security-events: write  # Upload SARIF (Trivy)
```

---

## Patterns utiles

### Deployer seulement sur main
```yaml
deploy:
  if: github.ref == 'refs/heads/main' && github.event_name == 'push'
```

### Notification en cas d'echec uniquement
```yaml
notify:
  needs: [build, test, deploy]
  if: failure()
  steps:
    - run: curl -X POST ${{ secrets.SLACK_WEBHOOK }} ...
```

### Concurrence (annuler les anciens runs)
```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true
```

### Timeout
```yaml
jobs:
  build:
    timeout-minutes: 15
    steps:
      - run: npm test
        timeout-minutes: 5
```

### Continue on error
```yaml
steps:
  - run: npm audit
    continue-on-error: true
```

---

## Debugging

```bash
# Activer le debug dans le repo
# Settings → Secrets → Actions → New secret
# ACTIONS_STEP_DEBUG = true
# ACTIONS_RUNNER_DEBUG = true

# Re-executer un workflow en echec
gh run rerun <run-id>

# Voir les logs d'un run
gh run view <run-id> --log

# Lister les runs recents
gh run list --limit 10

# Declencher manuellement
gh workflow run ci.yml -f environment=staging
```

---

## Bonnes pratiques resumees

1. **Toujours epingler les versions des actions** : `actions/checkout@v4` et non `@main`
2. **Permissions minimales** : Declarer `permissions:` explicitement
3. **Secrets jamais en dur** : Utiliser `${{ secrets.X }}`
4. **Cache agressif** : Cacher npm, pip, Docker layers
5. **Concurrence** : Utiliser `concurrency:` pour eviter les deploiements simultanes
6. **Timeout** : Toujours definir un timeout-minutes
7. **fail-fast: false** : Dans les matrix, pour voir tous les echecs
8. **Artifacts** : Sauvegarder les rapports de test et couverture
