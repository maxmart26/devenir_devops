# Exercice 2 - Pipeline CI/CD Complet

## Objectif

Creer un pipeline multi-jobs complet qui enchaine : lint, tests, build Docker, scan de vulnerabilites avec Trivy, et push vers Amazon ECR.

---

## Contexte

Vous allez construire un vrai pipeline de production avec des dependances entre les jobs. Le pipeline suit ce flux :

```
┌──────┐     ┌──────┐     ┌───────────┐     ┌───────────┐     ┌──────────┐
│ LINT │────>│ TEST │────>│   BUILD   │────>│   SCAN    │────>│   PUSH   │
│      │     │      │     │  Docker   │     │  Trivy    │     │   ECR    │
└──────┘     └──────┘     └───────────┘     └───────────┘     └──────────┘
  Job 1        Job 2         Job 3             Job 4             Job 5
              needs:        needs:            needs:            needs:
              [lint]        [test]            [build]           [scan]
```

---

## Pre-requis

- Exercice 1 termine (vous savez creer un workflow basique)
- Un repository ECR cree dans AWS (ou le creer dans cet exercice)
- Des credentials AWS configures (nous utiliserons des secrets GitHub pour l'instant)

---

## Le workflow complet

Creez ou remplacez `.github/workflows/ci.yml` :

```yaml
# ==============================================
# Pipeline CI/CD Complet
# Lint → Test → Build → Scan → Push
# ==============================================
name: CI/CD Pipeline

on:
  push:
    branches: [main]
    paths-ignore:
      - '**.md'
      - 'docs/**'
  pull_request:
    branches: [main]

concurrency:
  group: cicd-${{ github.ref }}
  cancel-in-progress: true

permissions:
  contents: read
  security-events: write      # Pour uploader les resultats Trivy au format SARIF

env:
  AWS_REGION: eu-west-1
  ECR_REPOSITORY: mon-application
  IMAGE_NAME: mon-application

# ============================================
# Jobs
# ============================================
jobs:

  # ------------------------------------------
  # Job 1 : Linting
  # ------------------------------------------
  lint:
    name: Lint
    runs-on: ubuntu-latest
    timeout-minutes: 10

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Lint Dockerfile
        uses: hadolint/hadolint-action@v3.1.0
        with:
          dockerfile: Dockerfile
          failure-threshold: warning

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'

      - name: Install dependencies
        run: npm ci

      - name: ESLint
        run: npx eslint . --format=compact

  # ------------------------------------------
  # Job 2 : Tests unitaires et d'integration
  # ------------------------------------------
  test:
    name: Tests
    runs-on: ubuntu-latest
    timeout-minutes: 15
    needs: [lint]

    # Services pour les tests d'integration
    services:
      postgres:
        image: postgres:16-alpine
        env:
          POSTGRES_USER: test
          POSTGRES_PASSWORD: test
          POSTGRES_DB: testdb
        ports:
          - 5432:5432
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'

      - name: Install dependencies
        run: npm ci

      - name: Tests unitaires
        run: npm test -- --coverage --watchAll=false
        env:
          CI: true
          DATABASE_URL: postgres://test:test@localhost:5432/testdb

      - name: Tests d'integration
        run: npm run test:integration || echo "Pas de tests d'integration"
        env:
          DATABASE_URL: postgres://test:test@localhost:5432/testdb

      - name: Upload couverture
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: coverage-report
          path: coverage/
          retention-days: 14

  # ------------------------------------------
  # Job 3 : Build de l'image Docker
  # ------------------------------------------
  build:
    name: Build Docker
    runs-on: ubuntu-latest
    timeout-minutes: 15
    needs: [test]

    outputs:
      image-tag: ${{ steps.meta.outputs.version }}
      image-digest: ${{ steps.build.outputs.digest }}

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Generer les metadonnees de l'image
        id: meta
        run: |
          # Tag base sur le SHA du commit
          SHA_SHORT=$(git rev-parse --short HEAD)
          TIMESTAMP=$(date +%Y%m%d%H%M%S)

          if [ "${{ github.event_name }}" == "pull_request" ]; then
            VERSION="pr-${{ github.event.number }}-${SHA_SHORT}"
          else
            VERSION="${TIMESTAMP}-${SHA_SHORT}"
          fi

          echo "version=${VERSION}" >> $GITHUB_OUTPUT
          echo "Image tag: ${VERSION}"

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      - name: Build l'image Docker
        id: build
        uses: docker/build-push-action@v5
        with:
          context: .
          file: ./Dockerfile
          push: false
          load: true
          tags: |
            ${{ env.IMAGE_NAME }}:${{ steps.meta.outputs.version }}
            ${{ env.IMAGE_NAME }}:latest
          cache-from: type=gha
          cache-to: type=gha,mode=max
          build-args: |
            BUILD_DATE=${{ github.event.head_commit.timestamp }}
            VCS_REF=${{ github.sha }}
            VERSION=${{ steps.meta.outputs.version }}

      - name: Verifier l'image
        run: |
          echo "::group::Images Docker"
          docker images ${{ env.IMAGE_NAME }}
          echo "::endgroup::"

          echo "::group::Taille de l'image"
          docker image inspect ${{ env.IMAGE_NAME }}:${{ steps.meta.outputs.version }} \
            --format='Taille: {{.Size}}' | numfmt --to=iec
          echo "::endgroup::"

      - name: Tester l'image (smoke test)
        run: |
          # Demarrer le conteneur
          docker run -d --name test-container \
            -p 3000:3000 \
            ${{ env.IMAGE_NAME }}:${{ steps.meta.outputs.version }}

          # Attendre que l'application demarre
          echo "Attente du demarrage..."
          sleep 5

          # Verifier que l'application repond
          HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:3000/health || echo "000")
          echo "Code HTTP: $HTTP_CODE"

          if [ "$HTTP_CODE" != "200" ]; then
            echo "::error::L'application ne repond pas correctement (HTTP $HTTP_CODE)"
            docker logs test-container
            exit 1
          fi

          echo "Smoke test reussi !"
          docker stop test-container
          docker rm test-container

      - name: Sauvegarder l'image comme artifact
        run: |
          docker save ${{ env.IMAGE_NAME }}:${{ steps.meta.outputs.version }} | gzip > image.tar.gz

      - name: Upload image artifact
        uses: actions/upload-artifact@v4
        with:
          name: docker-image
          path: image.tar.gz
          retention-days: 1

  # ------------------------------------------
  # Job 4 : Scan de vulnerabilites
  # ------------------------------------------
  scan:
    name: Scan Securite
    runs-on: ubuntu-latest
    timeout-minutes: 10
    needs: [build]

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Download image artifact
        uses: actions/download-artifact@v4
        with:
          name: docker-image

      - name: Charger l'image Docker
        run: |
          docker load < image.tar.gz
          docker images

      - name: Scan avec Trivy (table)
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: '${{ env.IMAGE_NAME }}:${{ needs.build.outputs.image-tag }}'
          format: 'table'
          severity: 'CRITICAL,HIGH'
          exit-code: '0'

      - name: Scan avec Trivy (SARIF)
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: '${{ env.IMAGE_NAME }}:${{ needs.build.outputs.image-tag }}'
          format: 'sarif'
          output: 'trivy-results.sarif'
          severity: 'CRITICAL,HIGH'

      - name: Upload resultats Trivy
        uses: github/codeql-action/upload-sarif@v3
        if: always()
        with:
          sarif_file: 'trivy-results.sarif'

      - name: Verifier les vulnerabilites critiques
        uses: aquasecurity/trivy-action@master
        with:
          image-ref: '${{ env.IMAGE_NAME }}:${{ needs.build.outputs.image-tag }}'
          format: 'table'
          severity: 'CRITICAL'
          exit-code: '1'             # Echouer si des CRITICAL sont trouvees

  # ------------------------------------------
  # Job 5 : Push vers ECR
  # ------------------------------------------
  push:
    name: Push ECR
    runs-on: ubuntu-latest
    timeout-minutes: 10
    needs: [build, scan]
    # Seulement sur push vers main (pas sur les PRs)
    if: github.event_name == 'push' && github.ref == 'refs/heads/main'

    outputs:
      image-uri: ${{ steps.push.outputs.image-uri }}

    steps:
      - name: Download image artifact
        uses: actions/download-artifact@v4
        with:
          name: docker-image

      - name: Charger l'image Docker
        run: docker load < image.tar.gz

      - name: Configurer les credentials AWS
        uses: aws-actions/configure-aws-credentials@v4
        with:
          # Pour l'instant on utilise des secrets, on migrera vers OIDC dans le module 02
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: ${{ env.AWS_REGION }}

      - name: Login ECR
        id: ecr-login
        uses: aws-actions/amazon-ecr-login@v2

      - name: Tag et push l'image
        id: push
        run: |
          ECR_REGISTRY=${{ steps.ecr-login.outputs.registry }}
          IMAGE_TAG=${{ needs.build.outputs.image-tag }}

          # Tag pour ECR
          docker tag ${{ env.IMAGE_NAME }}:${IMAGE_TAG} \
            ${ECR_REGISTRY}/${{ env.ECR_REPOSITORY }}:${IMAGE_TAG}

          docker tag ${{ env.IMAGE_NAME }}:${IMAGE_TAG} \
            ${ECR_REGISTRY}/${{ env.ECR_REPOSITORY }}:latest

          # Push
          docker push ${ECR_REGISTRY}/${{ env.ECR_REPOSITORY }}:${IMAGE_TAG}
          docker push ${ECR_REGISTRY}/${{ env.ECR_REPOSITORY }}:latest

          # Output
          IMAGE_URI="${ECR_REGISTRY}/${{ env.ECR_REPOSITORY }}:${IMAGE_TAG}"
          echo "image-uri=${IMAGE_URI}" >> $GITHUB_OUTPUT
          echo "Image pushee : ${IMAGE_URI}"

      - name: Resume du pipeline
        run: |
          echo "## Pipeline CI/CD - Resume" >> $GITHUB_STEP_SUMMARY
          echo "" >> $GITHUB_STEP_SUMMARY
          echo "| Element | Valeur |" >> $GITHUB_STEP_SUMMARY
          echo "|---|---|" >> $GITHUB_STEP_SUMMARY
          echo "| Image | \`${{ steps.push.outputs.image-uri }}\` |" >> $GITHUB_STEP_SUMMARY
          echo "| Tag | \`${{ needs.build.outputs.image-tag }}\` |" >> $GITHUB_STEP_SUMMARY
          echo "| Commit | \`${{ github.sha }}\` |" >> $GITHUB_STEP_SUMMARY
          echo "| Branche | \`${{ github.ref_name }}\` |" >> $GITHUB_STEP_SUMMARY
          echo "| Auteur | ${{ github.actor }} |" >> $GITHUB_STEP_SUMMARY
```

---

## Diagramme des dependances entre jobs

```
Temps ──────────────────────────────────────────────>

     ┌──────┐
     │ LINT │ ─────┐
     └──────┘      │
                   ▼
              ┌──────┐
              │ TEST │ ─────┐
              └──────┘      │
                           ▼
                      ┌───────┐
                      │ BUILD │ ─────┐
                      └───────┘      │
                                    ▼
                               ┌──────┐
                               │ SCAN │ ─────┐
                               └──────┘      │
                                            ▼
                                       ┌──────┐
                                       │ PUSH │
                                       │ ECR  │
                                       └──────┘
                                   (main only)
```

---

## Explication des concepts cles

### Le mot-cle `needs`

```yaml
test:
  needs: [lint]          # test attend que lint soit termine

build:
  needs: [test]          # build attend que test soit termine

scan:
  needs: [build]         # scan attend que build soit termine

push:
  needs: [build, scan]   # push attend build ET scan
```

Sans `needs`, les jobs s'executent en **parallele**. Avec `needs`, ils s'executent **sequentiellement**.

### Les `outputs` entre jobs

Le job `build` declare des outputs :
```yaml
build:
  outputs:
    image-tag: ${{ steps.meta.outputs.version }}
```

Le job `push` les utilise :
```yaml
push:
  needs: [build, scan]
  steps:
    - run: echo "${{ needs.build.outputs.image-tag }}"
```

### Le filtrage conditionnel

Le job `push` ne s'execute que sur `main` :
```yaml
push:
  if: github.event_name == 'push' && github.ref == 'refs/heads/main'
```

Sur une PR, le pipeline s'arrete apres le scan (pas de push en registre).

### Les artifacts entre jobs

Comme chaque job s'execute sur une machine differente, on utilise les artifacts pour passer l'image Docker :
```yaml
# Job build : sauvegarder
- uses: actions/upload-artifact@v4
  with:
    name: docker-image
    path: image.tar.gz

# Job scan : recuperer
- uses: actions/download-artifact@v4
  with:
    name: docker-image
```

---

## Configuration des secrets GitHub

Avant de pousser, configurez les secrets dans votre repo :

1. Allez dans **Settings** → **Secrets and variables** → **Actions**
2. Ajoutez les secrets suivants :

| Secret | Description |
|---|---|
| `AWS_ACCESS_KEY_ID` | Cle d'acces AWS (temporaire, on migrera vers OIDC) |
| `AWS_SECRET_ACCESS_KEY` | Cle secrete AWS |

---

## Creation du repository ECR

Si vous n'avez pas encore de repository ECR :

```bash
aws ecr create-repository \
  --repository-name mon-application \
  --region eu-west-1 \
  --image-scanning-configuration scanOnPush=true \
  --encryption-configuration encryptionType=AES256
```

---

## Criteres de succes

| Critere | Validation |
|---|---|
| Le pipeline a 5 jobs distincts | Visible dans l'onglet Actions |
| Les jobs s'executent dans le bon ordre | Verifier le graphe de dependances |
| Le lint echoue si le Dockerfile a des erreurs | Tester en introduisant une erreur |
| Les tests s'executent avec la base PostgreSQL | Verifier les logs du job test |
| L'image Docker est buildee et testee | Verifier le smoke test |
| Trivy scan l'image et rapporte les vulnerabilites | Verifier les resultats SARIF |
| L'image est pushee vers ECR sur main | Verifier dans la console ECR |
| Le push ne se fait PAS sur les PRs | Creer une PR et verifier |
| Le temps total est < 10 minutes | Verifier dans le resume du run |

---

## Exercices supplementaires

1. **Ajouter un job `test-integration`** qui demarre l'image Docker et execute des tests contre l'API.

2. **Ajouter le versioning semantique** : utiliser les tags Git pour generer les tags d'image (v1.0.0, v1.0.1, etc.).

3. **Ajouter un commentaire automatique sur la PR** avec le lien vers le rapport de scan Trivy.

---

## Prochaine etape

Passez a l'[Exercice 3 - Matrix et Cache](../exercice-3-matrix-cache/) pour optimiser votre pipeline avec des strategies matrix et du caching.
