# Exercice 3 - Matrix Strategy et Cache

## Objectif

Optimiser votre pipeline CI/CD en utilisant la strategie **matrix** pour tester sur plusieurs versions de Node.js et le **cache** pour accelerer les builds Docker et l'installation des dependances.

---

## Contexte

Un pipeline lent, c'est un pipeline que personne n'aime utiliser. Dans cet exercice, vous allez :
1. Tester votre application sur Node.js 18, 20 et 22 en parallele
2. Mettre en cache les dependances npm
3. Mettre en cache les couches Docker avec BuildKit
4. Mesurer les gains de performance

---

## Partie 1 : Matrix Strategy

### Concept

La matrix genere automatiquement plusieurs jobs a partir de combinaisons de parametres :

```
Matrix: node=[18, 20, 22] × os=[ubuntu, macos]
        ↓
Genere 6 jobs en parallele :
  - node=18 + ubuntu
  - node=18 + macos
  - node=20 + ubuntu
  - node=20 + macos
  - node=22 + ubuntu
  - node=22 + macos
```

### Workflow avec Matrix

Creez `.github/workflows/ci-matrix.yml` :

```yaml
# ==============================================
# CI avec Matrix Strategy et Cache
# ==============================================
name: CI - Matrix & Cache

on:
  push:
    branches: [main, develop]
    paths-ignore: ['**.md']
  pull_request:
    branches: [main]

concurrency:
  group: matrix-${{ github.ref }}
  cancel-in-progress: true

permissions:
  contents: read

# ============================================
# Jobs
# ============================================
jobs:

  # ------------------------------------------
  # Job 1 : Tests multi-versions avec Matrix
  # ------------------------------------------
  test-matrix:
    name: Test Node ${{ matrix.node-version }} sur ${{ matrix.os }}
    runs-on: ${{ matrix.os }}
    timeout-minutes: 15

    strategy:
      # Ne pas arreter les autres si un echoue
      fail-fast: false
      # Maximum 4 jobs en parallele
      max-parallel: 4
      matrix:
        node-version: [18, 20, 22]
        os: [ubuntu-latest]

        # Ajouter des combinaisons specifiques
        include:
          # Tester aussi sur macOS mais seulement avec Node 20
          - node-version: 20
            os: macos-latest
          # Marquer Node 22 comme experimental
          - node-version: 22
            os: ubuntu-latest
            experimental: true

        # Exclure des combinaisons si necessaire
        # exclude:
        #   - node-version: 18
        #     os: macos-latest

    # Continuer si la version experimentale echoue
    continue-on-error: ${{ matrix.experimental || false }}

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      # ----- CACHE NPM -----
      - name: Cache des modules npm
        uses: actions/cache@v4
        id: npm-cache
        with:
          # Chemin a mettre en cache
          path: |
            ~/.npm
            node_modules
          # Cle unique basee sur l'OS et le lockfile
          key: npm-${{ matrix.os }}-node${{ matrix.node-version }}-${{ hashFiles('**/package-lock.json') }}
          # Cles de fallback (cache partiel)
          restore-keys: |
            npm-${{ matrix.os }}-node${{ matrix.node-version }}-
            npm-${{ matrix.os }}-

      - name: Setup Node.js ${{ matrix.node-version }}
        uses: actions/setup-node@v4
        with:
          node-version: ${{ matrix.node-version }}
          # L'action setup-node a aussi son propre cache
          # mais on utilise actions/cache pour plus de controle

      - name: Afficher les infos de cache
        run: |
          echo "Cache hit : ${{ steps.npm-cache.outputs.cache-hit }}"
          echo "Node version : $(node --version)"
          echo "npm version : $(npm --version)"

      - name: Installer les dependances
        # Installer seulement si le cache ne contient pas node_modules
        if: steps.npm-cache.outputs.cache-hit != 'true'
        run: |
          echo "Cache miss - installation des dependances..."
          npm ci

      - name: Executer les tests
        run: |
          echo "::group::Tests unitaires"
          npm test -- --coverage --watchAll=false
          echo "::endgroup::"
        env:
          CI: true
          NODE_ENV: test

      - name: Upload rapport de couverture
        if: matrix.node-version == 20 && matrix.os == 'ubuntu-latest'
        uses: actions/upload-artifact@v4
        with:
          name: coverage-node${{ matrix.node-version }}
          path: coverage/
          retention-days: 7

  # ------------------------------------------
  # Job 2 : Lint (une seule fois, pas de matrix)
  # ------------------------------------------
  lint:
    name: Lint
    runs-on: ubuntu-latest
    timeout-minutes: 10

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Cache npm pour lint
        uses: actions/cache@v4
        with:
          path: ~/.npm
          key: npm-lint-${{ hashFiles('**/package-lock.json') }}
          restore-keys: npm-lint-

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'

      - name: Install
        run: npm ci

      - name: ESLint
        run: npx eslint .

      - name: Lint Dockerfile
        uses: hadolint/hadolint-action@v3.1.0
        with:
          dockerfile: Dockerfile

  # ------------------------------------------
  # Job 3 : Build Docker avec cache
  # ------------------------------------------
  build-docker:
    name: Build Docker (avec cache)
    runs-on: ubuntu-latest
    timeout-minutes: 15
    needs: [test-matrix, lint]

    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v3

      # ----- METHODE 1 : Cache GitHub Actions (recommande) -----
      - name: Build avec cache GHA
        uses: docker/build-push-action@v5
        with:
          context: .
          push: false
          load: true
          tags: mon-app:${{ github.sha }}
          # Le cache GHA est stocke dans le backend GitHub Actions
          cache-from: type=gha
          cache-to: type=gha,mode=max

      # ----- METHODE 2 : Cache local avec actions/cache -----
      # Decommenter si vous preferez le cache local
      #
      # - name: Cache Docker layers
      #   uses: actions/cache@v4
      #   with:
      #     path: /tmp/.buildx-cache
      #     key: docker-${{ runner.os }}-${{ hashFiles('Dockerfile', 'package-lock.json') }}
      #     restore-keys: |
      #       docker-${{ runner.os }}-
      #
      # - name: Build avec cache local
      #   uses: docker/build-push-action@v5
      #   with:
      #     context: .
      #     push: false
      #     load: true
      #     tags: mon-app:${{ github.sha }}
      #     cache-from: type=local,src=/tmp/.buildx-cache
      #     cache-to: type=local,dest=/tmp/.buildx-cache-new,mode=max
      #
      # # Eviter que le cache grandisse indefiniment
      # - name: Rotation du cache
      #   run: |
      #     rm -rf /tmp/.buildx-cache
      #     mv /tmp/.buildx-cache-new /tmp/.buildx-cache

      - name: Verifier l'image
        run: |
          docker images mon-app
          echo "Taille: $(docker image inspect mon-app:${{ github.sha }} --format='{{.Size}}' | numfmt --to=iec)"

  # ------------------------------------------
  # Job 4 : Resume
  # ------------------------------------------
  summary:
    name: Resume CI
    runs-on: ubuntu-latest
    needs: [test-matrix, lint, build-docker]
    if: always()

    steps:
      - name: Generer le resume
        run: |
          echo "## Resume du pipeline CI" >> $GITHUB_STEP_SUMMARY
          echo "" >> $GITHUB_STEP_SUMMARY
          echo "| Job | Resultat |" >> $GITHUB_STEP_SUMMARY
          echo "|---|---|" >> $GITHUB_STEP_SUMMARY
          echo "| Tests Matrix | ${{ needs.test-matrix.result }} |" >> $GITHUB_STEP_SUMMARY
          echo "| Lint | ${{ needs.lint.result }} |" >> $GITHUB_STEP_SUMMARY
          echo "| Build Docker | ${{ needs.build-docker.result }} |" >> $GITHUB_STEP_SUMMARY
          echo "" >> $GITHUB_STEP_SUMMARY
          echo "**Commit:** \`${{ github.sha }}\`" >> $GITHUB_STEP_SUMMARY
          echo "**Branche:** \`${{ github.ref_name }}\`" >> $GITHUB_STEP_SUMMARY

      - name: Echouer si necessaire
        if: |
          needs.test-matrix.result == 'failure' ||
          needs.lint.result == 'failure' ||
          needs.build-docker.result == 'failure'
        run: exit 1
```

---

## Partie 2 : Comprendre le cache

### Comment fonctionne `actions/cache`

```
┌────────────────────────────────────────────────────────┐
│                  PREMIER RUN                            │
│                                                         │
│  1. Cherche le cache avec la cle :                     │
│     npm-ubuntu-latest-node20-abc123                    │
│                                                         │
│  2. Pas trouve → cherche avec restore-keys :           │
│     npm-ubuntu-latest-node20-                          │
│     npm-ubuntu-latest-                                 │
│                                                         │
│  3. Rien trouve → CACHE MISS                           │
│                                                         │
│  4. npm ci s'execute (60 secondes)                     │
│                                                         │
│  5. A la fin du job, le cache est sauvegarde           │
│     sous la cle npm-ubuntu-latest-node20-abc123        │
└────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────┐
│                  DEUXIEME RUN                           │
│  (meme package-lock.json)                              │
│                                                         │
│  1. Cherche le cache avec la cle :                     │
│     npm-ubuntu-latest-node20-abc123                    │
│                                                         │
│  2. Trouve ! → CACHE HIT                               │
│                                                         │
│  3. Restaure ~/.npm et node_modules (5 secondes)       │
│                                                         │
│  4. npm ci n'est PAS execute (if: cache-hit != true)   │
│                                                         │
│  GAIN : 55 secondes !                                  │
└────────────────────────────────────────────────────────┘
```

### Types de cache Docker

| Type | Description | Avantage | Inconvenient |
|---|---|---|---|
| `type=gha` | Cache GitHub Actions natif | Simple, integre | Limite a 10 Go par repo |
| `type=local` | Cache sur le filesystem | Controle total | Necessite actions/cache |
| `type=registry` | Cache dans un registre Docker | Partage entre branches | Plus lent |
| `type=inline` | Cache dans l'image elle-meme | Simple | Limite aux layers exportees |

### Bonnes pratiques du cache

```yaml
# BON : Cle deterministe basee sur les fichiers lock
key: npm-${{ runner.os }}-${{ hashFiles('**/package-lock.json') }}

# MAUVAIS : Cle qui change a chaque run (cache jamais reutilise)
key: npm-${{ runner.os }}-${{ github.sha }}

# BON : Restore-keys du plus specifique au moins specifique
restore-keys: |
  npm-${{ runner.os }}-node${{ matrix.node-version }}-
  npm-${{ runner.os }}-

# BON : Cacher les bons dossiers
path: |
  ~/.npm                    # Cache npm global
  node_modules              # Dependances installees

# ATTENTION : Le cache a une limite de 10 Go par repository
# Les caches inutilises depuis 7 jours sont supprimes automatiquement
```

---

## Partie 3 : Optimisation du Dockerfile pour le cache

Un Dockerfile bien structure profite mieux du cache Docker :

```dockerfile
# ---- ETAPE 1 : Dependances (cache si package.json ne change pas) ----
FROM node:20-alpine AS deps
WORKDIR /app

# Copier SEULEMENT les fichiers de dependances en premier
COPY package.json package-lock.json ./

# Installer les dependances
RUN npm ci --only=production

# ---- ETAPE 2 : Build ----
FROM node:20-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

# Copier le code source APRES les dependances
COPY . .
RUN npm run build

# ---- ETAPE 3 : Image finale ----
FROM node:20-alpine AS runner
WORKDIR /app

# Utilisateur non-root
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Copier depuis les etapes precedentes
COPY --from=deps /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/package.json ./

USER appuser
EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["node", "dist/index.js"]
```

**Pourquoi cet ordre est important ?**

```
Modification du code source (src/) :
  Layer 1: FROM node:20-alpine     → CACHE (pas change)
  Layer 2: COPY package*.json      → CACHE (pas change)
  Layer 3: RUN npm ci              → CACHE (pas change) ← GROS GAIN
  Layer 4: COPY . .                → REBUILD (code change)
  Layer 5: RUN npm run build       → REBUILD

Si on faisait COPY . . AVANT npm ci :
  Layer 1: FROM node:20-alpine     → CACHE
  Layer 2: COPY . .                → REBUILD (code change)
  Layer 3: RUN npm ci              → REBUILD ← Reinstalle tout !
```

---

## Partie 4 : Mesurer les gains

### Exercice pratique

1. **Run 1 (sans cache)** : Notez le temps total
2. **Run 2 (avec cache)** : Notez le temps total
3. **Calculez le gain**

Tableau de mesures a remplir :

| Metrique | Sans cache | Avec cache | Gain |
|---|---|---|---|
| npm install | ___s | ___s | ___% |
| Docker build | ___s | ___s | ___% |
| Temps total | ___min | ___min | ___% |

### Script pour mesurer

Ajoutez ces steps a votre workflow :

```yaml
      - name: Debut du chronometre
        id: timer-start
        run: echo "start=$(date +%s)" >> $GITHUB_OUTPUT

      # ... vos etapes ...

      - name: Fin du chronometre
        id: timer-end
        run: |
          START=${{ steps.timer-start.outputs.start }}
          END=$(date +%s)
          DURATION=$((END - START))
          echo "Duree: ${DURATION} secondes"
          echo "duration=${DURATION}" >> $GITHUB_OUTPUT

      - name: Resume des temps
        run: |
          echo "## Performances" >> $GITHUB_STEP_SUMMARY
          echo "| Etape | Duree |" >> $GITHUB_STEP_SUMMARY
          echo "|---|---|" >> $GITHUB_STEP_SUMMARY
          echo "| Total | ${{ steps.timer-end.outputs.duration }}s |" >> $GITHUB_STEP_SUMMARY
          echo "| Cache npm | ${{ steps.npm-cache.outputs.cache-hit == 'true' && 'HIT' || 'MISS' }} |" >> $GITHUB_STEP_SUMMARY
```

---

## Criteres de succes

| Critere | Validation |
|---|---|
| La matrix genere 4 jobs (3 Ubuntu + 1 macOS) | Visible dans l'onglet Actions |
| Les tests passent sur Node 18, 20 et 22 | Les 3 jobs sont verts |
| Le cache npm fonctionne (cache-hit = true au 2e run) | Verifier dans les logs |
| Le cache Docker fonctionne | Le build est plus rapide au 2e run |
| Le Dockerfile est optimise (multi-stage) | Les layers sont bien ordonnees |
| Le gain de temps est mesure | Tableau rempli |
| `fail-fast: false` est configure | Un echec ne bloque pas les autres |
| Les versions experimentales ne bloquent pas | `continue-on-error` fonctionne |

---

## Erreurs frequentes

| Erreur | Cause | Solution |
|---|---|---|
| Le cache n'est jamais utilise | La cle change a chaque run | Utiliser `hashFiles()` sur un fichier stable |
| `npm ci` ne beneficie pas du cache | Le cache restaure ~/.npm mais pas node_modules | Inclure `node_modules` dans le `path` |
| Le build Docker est toujours lent | Le Dockerfile n'est pas optimise | Copier package.json avant le code source |
| La matrix est trop lente | Trop de combinaisons | Reduire les axes ou utiliser `max-parallel` |
| Cache depasse la limite de 10 Go | Trop de cles de cache differentes | Nettoyer les anciens caches via l'API |

---

## Pour aller plus loin

1. **Cache de registre Docker** : Utilisez `type=registry` pour partager le cache entre les branches
2. **Turbo Cache** (pour les monorepos) : Utilisez Turborepo avec le cache distant
3. **Cache cross-workflow** : Le cache est partage entre les workflows du meme repo
4. **Nettoyage du cache** : `gh cache list` et `gh cache delete` pour gerer les caches

---

## Prochaine etape

Passez au [Module 02 - Secrets et Authentification](../../02-secrets-et-authentification/) pour securiser votre pipeline avec GitHub Secrets et OIDC.
