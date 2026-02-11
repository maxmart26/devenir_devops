# Exercice 1 - Premier Workflow CI

## Objectif

Creer votre premier workflow GitHub Actions qui effectue du linting et des tests unitaires automatiquement a chaque push et pull request.

---

## Contexte

Vous avez une application (celle de la Phase 1) avec :
- Un `Dockerfile`
- Des scripts shell (`*.sh`)
- Du code applicatif avec des tests unitaires

Vous allez mettre en place un workflow CI qui verifie automatiquement la qualite du code a chaque modification.

---

## Pre-requis

- Un repository GitHub avec votre code de la Phase 1
- Une application avec des tests unitaires
- Un Dockerfile

---

## Etapes detaillees

### Etape 1 : Creer la structure de dossiers

GitHub Actions cherche les workflows dans `.github/workflows/`. Creez cette structure :

```bash
mkdir -p .github/workflows
```

### Etape 2 : Creer le fichier de workflow

Creez le fichier `.github/workflows/ci.yml` :

```yaml
# ==============================================
# Workflow CI - Linting et Tests
# ==============================================
name: CI - Lint & Test

# Declencheurs : quand ce workflow s'execute
on:
  push:
    branches:
      - main
      - develop
    paths-ignore:
      - '**.md'
      - 'docs/**'
      - '.gitignore'

  pull_request:
    branches:
      - main
    types:
      - opened
      - synchronize
      - reopened

# Annuler les runs precedents sur la meme branche
concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true

# Permissions minimales
permissions:
  contents: read

# Variables d'environnement globales
env:
  NODE_VERSION: '20'

# ============================================
# Jobs
# ============================================
jobs:

  # ------------------------------------------
  # Job 1 : Lint du Dockerfile
  # ------------------------------------------
  lint-dockerfile:
    name: Lint Dockerfile
    runs-on: ubuntu-latest
    timeout-minutes: 5

    steps:
      - name: Checkout du code
        uses: actions/checkout@v4

      - name: Linter le Dockerfile avec Hadolint
        uses: hadolint/hadolint-action@v3.1.0
        with:
          dockerfile: Dockerfile
          # Niveaux : error, warning, info, style
          failure-threshold: warning
          # Ignorer certaines regles si necessaire
          # ignore: DL3008,DL3013

  # ------------------------------------------
  # Job 2 : Lint des scripts shell
  # ------------------------------------------
  lint-shell:
    name: Lint Shell Scripts
    runs-on: ubuntu-latest
    timeout-minutes: 5

    steps:
      - name: Checkout du code
        uses: actions/checkout@v4

      - name: Trouver les scripts shell
        id: find-scripts
        run: |
          # Trouver tous les fichiers .sh
          SCRIPTS=$(find . -name "*.sh" -type f | tr '\n' ' ')
          echo "scripts=$SCRIPTS" >> $GITHUB_OUTPUT
          echo "Scripts trouves : $SCRIPTS"

      - name: Linter les scripts avec ShellCheck
        if: steps.find-scripts.outputs.scripts != ''
        run: |
          # ShellCheck est pre-installe sur ubuntu-latest
          echo "::group::Version de ShellCheck"
          shellcheck --version
          echo "::endgroup::"

          # Analyser chaque script
          ERRORS=0
          for script in ${{ steps.find-scripts.outputs.scripts }}; do
            echo "::group::Analyse de $script"
            if shellcheck -x "$script"; then
              echo "OK : $script"
            else
              echo "::error file=$script::ShellCheck a trouve des problemes"
              ERRORS=$((ERRORS + 1))
            fi
            echo "::endgroup::"
          done

          if [ $ERRORS -gt 0 ]; then
            echo "::error::$ERRORS script(s) avec des erreurs"
            exit 1
          fi

  # ------------------------------------------
  # Job 3 : Lint du code applicatif
  # ------------------------------------------
  lint-code:
    name: Lint Code
    runs-on: ubuntu-latest
    timeout-minutes: 10

    steps:
      - name: Checkout du code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: 'npm'

      - name: Installer les dependances
        run: npm ci

      - name: Executer ESLint
        run: |
          echo "::group::ESLint"
          npx eslint . --format=compact || true
          echo "::endgroup::"

          # Version stricte (fait echouer le pipeline)
          npx eslint .

  # ------------------------------------------
  # Job 4 : Tests unitaires
  # ------------------------------------------
  unit-tests:
    name: Tests Unitaires
    runs-on: ubuntu-latest
    timeout-minutes: 15
    needs: [lint-code]  # Les tests ne s'executent que si le lint passe

    steps:
      - name: Checkout du code
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: ${{ env.NODE_VERSION }}
          cache: 'npm'

      - name: Installer les dependances
        run: npm ci

      - name: Executer les tests
        run: |
          npm test -- --coverage --watchAll=false
        env:
          CI: true

      - name: Sauvegarder le rapport de couverture
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: coverage-report
          path: coverage/
          retention-days: 7

  # ------------------------------------------
  # Job 5 : Resume du pipeline
  # ------------------------------------------
  ci-status:
    name: CI Status
    runs-on: ubuntu-latest
    needs: [lint-dockerfile, lint-shell, lint-code, unit-tests]
    if: always()

    steps:
      - name: Verifier le statut
        run: |
          echo "## Resultats CI" >> $GITHUB_STEP_SUMMARY
          echo "" >> $GITHUB_STEP_SUMMARY
          echo "| Job | Statut |" >> $GITHUB_STEP_SUMMARY
          echo "|---|---|" >> $GITHUB_STEP_SUMMARY
          echo "| Lint Dockerfile | ${{ needs.lint-dockerfile.result }} |" >> $GITHUB_STEP_SUMMARY
          echo "| Lint Shell | ${{ needs.lint-shell.result }} |" >> $GITHUB_STEP_SUMMARY
          echo "| Lint Code | ${{ needs.lint-code.result }} |" >> $GITHUB_STEP_SUMMARY
          echo "| Tests Unitaires | ${{ needs.unit-tests.result }} |" >> $GITHUB_STEP_SUMMARY

      - name: Echouer si un job a echoue
        if: |
          needs.lint-dockerfile.result == 'failure' ||
          needs.lint-shell.result == 'failure' ||
          needs.lint-code.result == 'failure' ||
          needs.unit-tests.result == 'failure'
        run: exit 1
```

### Etape 3 : Comprendre chaque section

#### Le bloc `on:`
```yaml
on:
  push:
    branches: [main, develop]     # Se declenche quand on push sur main ou develop
    paths-ignore: ['**.md']        # Ignore les changements de fichiers markdown
  pull_request:
    branches: [main]              # Se declenche sur les PR vers main
```

**Pourquoi ?** On ne veut pas lancer le CI si on modifie seulement la documentation.

#### Le bloc `concurrency:`
```yaml
concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: true
```

**Pourquoi ?** Si vous poussez 3 commits en rafale, seul le dernier sera teste. Les precedents sont annules pour economiser des minutes.

#### Le bloc `permissions:`
```yaml
permissions:
  contents: read
```

**Pourquoi ?** Principe du moindre privilege. Le workflow n'a besoin que de lire le code, pas de le modifier.

### Etape 4 : Ajouter un badge de statut

Dans votre `README.md` a la racine du projet, ajoutez :

```markdown
![CI Status](https://github.com/VOTRE_USERNAME/VOTRE_REPO/actions/workflows/ci.yml/badge.svg)
```

Remplacez `VOTRE_USERNAME` et `VOTRE_REPO` par vos valeurs.

### Etape 5 : Pousser et verifier

```bash
# Ajouter les fichiers
git add .github/workflows/ci.yml

# Commiter
git commit -m "ci: ajout du workflow CI avec lint et tests"

# Pousser
git push origin main
```

### Etape 6 : Observer le workflow

1. Allez sur votre repo GitHub
2. Cliquez sur l'onglet **Actions**
3. Observez l'execution du workflow
4. Cliquez sur un job pour voir les logs detailles

---

## Variante Python

Si votre application est en Python plutot qu'en Node.js :

```yaml
  lint-code:
    name: Lint Python
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.12'
          cache: 'pip'
      - run: pip install -r requirements.txt
      - run: pip install flake8 black
      - name: Flake8
        run: flake8 . --count --show-source --statistics
      - name: Black (formatage)
        run: black --check .

  unit-tests:
    name: Tests Unitaires
    runs-on: ubuntu-latest
    needs: [lint-code]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.12'
          cache: 'pip'
      - run: pip install -r requirements.txt
      - run: pip install pytest pytest-cov
      - run: pytest --cov=app --cov-report=xml --cov-report=html
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: coverage-report
          path: htmlcov/
```

---

## Verification de la structure

Votre arborescence devrait ressembler a ceci :

```
mon-projet/
├── .github/
│   └── workflows/
│       └── ci.yml              # <-- Votre workflow
├── src/
│   └── ...                     # Code applicatif
├── tests/
│   └── ...                     # Tests unitaires
├── Dockerfile
├── package.json                # (ou requirements.txt)
└── README.md
```

---

## Criteres de succes

| Critere | Validation |
|---|---|
| Le workflow se declenche sur push | Verifier dans l'onglet Actions apres un push |
| Le workflow se declenche sur PR | Creer une PR et verifier |
| Hadolint analyse le Dockerfile | Le job `lint-dockerfile` s'execute |
| ShellCheck analyse les scripts | Le job `lint-shell` s'execute |
| Les tests unitaires passent | Le job `unit-tests` est vert |
| Le rapport de couverture est genere | Verifier dans les Artifacts du run |
| Le badge s'affiche dans le README | Verifier la page d'accueil du repo |
| Le pipeline echoue si un test echoue | Modifier un test pour le faire echouer |

---

## Exercices supplementaires

1. **Modifier le Dockerfile** pour introduire une violation Hadolint (ex: `apt-get install` sans `--no-install-recommends`). Verifier que le pipeline echoue.

2. **Ajouter un script shell** avec une erreur de syntaxe. Verifier que ShellCheck le detecte.

3. **Casser un test unitaire** volontairement. Verifier que le pipeline echoue et que le rapport de couverture est quand meme genere (grace a `if: always()`).

4. **Ajouter le path filtering** : faire en sorte que le pipeline ne se declenche pas si seul le README est modifie.

---

## Erreurs frequentes

| Erreur | Solution |
|---|---|
| `No such file or directory` pour le Dockerfile | Verifier le chemin dans `dockerfile:` |
| `npm ci` echoue | Verifier que `package-lock.json` est commite |
| Les tests echouent en CI mais pas en local | Verifier les variables d'environnement et les chemins |
| Le workflow ne se declenche pas | Verifier le nom de branche dans `on.push.branches` |
| `Permission denied` | Verifier que les scripts ont les droits d'execution (`chmod +x`) |

---

## Prochaine etape

Une fois cet exercice termine, passez a l'[Exercice 2 - Pipeline Complet](../exercice-2-pipeline-complet/) pour construire un pipeline multi-jobs avec build Docker et scan de securite.
