# Suivi de progression - Phase 2 : CI/CD avec GitHub Actions

> Cochez les cases au fur et a mesure de votre avancement.
> Utilisez `[x]` pour marquer un element comme termine.

---

## Module 01 - GitHub Actions Fondamentaux

### Theorie
- [ ] J'ai lu le README du module 01
- [ ] Je comprends la hierarchie workflow → job → step
- [ ] Je comprends les differents types de triggers (push, pull_request, schedule, workflow_dispatch)
- [ ] Je comprends le concept de runners (GitHub-hosted vs self-hosted)
- [ ] Je comprends les expressions et les contextes GitHub Actions
- [ ] Je comprends la strategie matrix
- [ ] Je comprends le mecanisme de cache

### Exercice 1 - Premier Workflow
- [ ] J'ai cree le fichier .github/workflows/ci.yml
- [ ] Le workflow se declenche sur push et pull_request
- [ ] Le linting fonctionne (hadolint et/ou shellcheck)
- [ ] Les tests unitaires s'executent avec succes
- [ ] Je comprends chaque ligne du fichier YAML
- [ ] Le badge de statut est visible dans le README

### Exercice 2 - Pipeline Complet
- [ ] J'ai cree un pipeline multi-jobs (lint → test → build → scan → push)
- [ ] Les dependances entre jobs fonctionnent (needs)
- [ ] Le build Docker fonctionne dans le pipeline
- [ ] Le scan Trivy detecte les vulnerabilites
- [ ] Le push vers ECR fonctionne
- [ ] J'ai verifie que les jobs s'executent dans le bon ordre

### Exercice 3 - Matrix et Cache
- [ ] J'ai configure une strategie matrix (multiple versions de Node)
- [ ] Le cache Docker layer fonctionne
- [ ] Le cache npm/pip fonctionne
- [ ] J'ai mesure le gain de temps avec le cache
- [ ] Je comprends la difference entre cache hit et cache miss

---

## Module 02 - Secrets et Authentification

### Theorie
- [ ] J'ai lu le README du module 02
- [ ] Je comprends pourquoi ne jamais stocker de credentials dans le code
- [ ] Je comprends le fonctionnement de GitHub Secrets
- [ ] Je comprends le concept OIDC et les tokens JWT
- [ ] Je comprends la difference entre secrets de repo et secrets d'organisation

### Exercice 1 - GitHub Secrets
- [ ] J'ai configure des secrets dans les settings du repo
- [ ] J'utilise ${{ secrets.NOM_SECRET }} dans mes workflows
- [ ] Les secrets sont masques dans les logs (::add-mask::)
- [ ] J'ai teste qu'un secret ne s'affiche jamais en clair
- [ ] J'ai configure des secrets d'environnement

### Exercice 2 - OIDC AWS
- [ ] J'ai cree l'Identity Provider OIDC dans AWS IAM
- [ ] J'ai cree le role IAM avec la trust policy correcte
- [ ] J'utilise aws-actions/configure-aws-credentials avec OIDC
- [ ] L'authentification fonctionne sans access keys
- [ ] J'ai verifie les permissions minimales du role

---

## Module 03 - Environnements et Deploiement

### Theorie
- [ ] J'ai lu le README du module 03
- [ ] Je comprends le concept d'environnements GitHub
- [ ] Je comprends les regles de protection
- [ ] Je comprends les deployment branches
- [ ] Je comprends les wait timers et required reviewers

### Exercice 1 - Staging Automatique
- [ ] J'ai configure l'environnement "staging" dans GitHub
- [ ] Le deploiement se declenche automatiquement sur merge vers main
- [ ] Le workflow utilise `environment: staging`
- [ ] Les secrets specifiques a staging sont configures
- [ ] Les smoke tests post-deploiement passent

### Exercice 2 - Production avec Approbation
- [ ] J'ai configure l'environnement "production" avec required reviewers
- [ ] L'approbation manuelle fonctionne
- [ ] Les smoke tests post-deploiement sont implementes
- [ ] Le rollback automatique fonctionne en cas d'echec
- [ ] J'ai teste le processus complet staging → production

---

## Module 04 - Strategies de Deploiement

### Theorie
- [ ] J'ai lu le README du module 04
- [ ] Je comprends la strategie Blue/Green
- [ ] Je comprends la strategie Canary
- [ ] Je comprends le Rolling Update
- [ ] Je sais quand utiliser chaque strategie

### Exercice 1 - Blue/Green
- [ ] J'ai implemente un deploiement blue/green
- [ ] Le basculement de trafic fonctionne
- [ ] Le rollback instantane est possible
- [ ] J'ai teste un scenario de rollback

### Exercice 2 - Canary
- [ ] J'ai implemente un deploiement canary (10% → 50% → 100%)
- [ ] Les health checks valident chaque etape
- [ ] La progression du canary est automatique
- [ ] Le rollback fonctionne si un health check echoue

### Exercice 3 - Rollback Automatique
- [ ] J'ai implemente la surveillance du taux d'erreur
- [ ] Le rollback se declenche automatiquement si le seuil est depasse
- [ ] Les notifications de rollback fonctionnent
- [ ] J'ai teste le mecanisme complet

---

## Module 05 - Reusable Workflows

### Theorie
- [ ] J'ai lu le README du module 05
- [ ] Je comprends les reusable workflows (workflow_call)
- [ ] Je comprends les composite actions
- [ ] Je sais quand utiliser l'un ou l'autre

### Exercice 1 - Workflows Reutilisables
- [ ] J'ai cree le workflow reutilisable docker-build-push
- [ ] J'ai cree le workflow reutilisable deploy-ecs
- [ ] J'ai cree le workflow reutilisable notify-slack
- [ ] Les workflows sont appeles depuis le pipeline principal
- [ ] Les inputs et secrets sont passes correctement

---

## Module 06 - Notifications et Monitoring

### Theorie
- [ ] J'ai lu le README du module 06
- [ ] Je comprends l'importance de l'observabilite des pipelines
- [ ] Je connais les metriques cles (build time, success rate, MTTR)

### Exercice 1 - Notifications Slack
- [ ] J'ai configure un webhook Slack
- [ ] Les notifications de succes/echec fonctionnent
- [ ] La duree du pipeline est incluse dans les notifications
- [ ] Le format des messages est clair et informatif

---

## Mini-Projet Pipeline

- [ ] Le pipeline complet est fonctionnel (lint → test → build → scan → push → deploy)
- [ ] Le temps total du pipeline est < 5 minutes
- [ ] Le deploiement staging est automatique
- [ ] Le deploiement production necessite une approbation
- [ ] Les notifications sont en place
- [ ] Le rollback fonctionne
- [ ] La documentation est a jour

---

## Projet Final - Monorepo CI/CD

- [ ] L'architecture monorepo est en place (3 services)
- [ ] Le path filtering fonctionne (seuls les services modifies sont deployes)
- [ ] Les pipelines sont independants par service
- [ ] Le deploiement canary est implemente
- [ ] Le rollback automatique fonctionne
- [ ] Les metriques sont collectees
- [ ] Le dashboard est fonctionnel
- [ ] La documentation complete est redigee

---

## Resume de progression

| Module | Statut | Date debut | Date fin |
|---|---|---|---|
| 01 - GitHub Actions fondamentaux | En attente | | |
| 02 - Secrets et authentification | En attente | | |
| 03 - Environnements et deploiement | En attente | | |
| 04 - Strategies de deploiement | En attente | | |
| 05 - Reusable workflows | En attente | | |
| 06 - Notifications et monitoring | En attente | | |
| Mini-projet pipeline | En attente | | |
| Projet monorepo CI/CD | En attente | | |

---

## Notes personnelles

_Utilisez cet espace pour vos notes, questions et observations._

```
Date :
Notes :


```
