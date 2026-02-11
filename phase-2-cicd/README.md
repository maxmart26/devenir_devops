# Phase 2 - CI/CD avec GitHub Actions

## Vue d'ensemble

Cette phase couvre la mise en place complete de pipelines CI/CD (Continuous Integration / Continuous Deployment) avec **GitHub Actions** pour automatiser le cycle de vie de vos applications, du commit au deploiement en production.

---

## Objectifs pedagogiques

A la fin de cette phase, vous serez capable de :

- Concevoir et implementer des workflows GitHub Actions complets
- Gerer les secrets et l'authentification de maniere securisee (OIDC)
- Configurer des environnements avec regles de protection
- Implementer des strategies de deploiement avancees (blue/green, canary)
- Creer des workflows reutilisables et des actions composites
- Mettre en place des notifications et du monitoring de pipeline

---

## Pre-requis

| Pre-requis | Detail |
|---|---|
| Phase 1 completee | Docker, Linux, Git, app conteneurisee fonctionnelle |
| Compte GitHub | Avec acces aux GitHub Actions (gratuit) |
| Compte AWS | Free tier suffisant pour les exercices |
| Docker installe | Pour les builds locaux |
| AWS CLI v2 | Configure avec un profil |

---

## Architecture du parcours

```
Phase 2 - CI/CD
│
├── 01-github-actions-fondamentaux/     # Semaine 1
│   ├── exercice-1-premier-workflow      # Premier workflow CI
│   ├── exercice-2-pipeline-complet      # Pipeline multi-jobs
│   └── exercice-3-matrix-cache          # Matrix + cache
│
├── 02-secrets-et-authentification/     # Semaine 1-2
│   ├── exercice-1-github-secrets        # Gestion des secrets
│   └── exercice-2-oidc-aws             # OIDC GitHub → AWS
│
├── 03-environnements-et-deploiement/   # Semaine 2
│   ├── exercice-1-staging-auto          # Deploy staging auto
│   └── exercice-2-production-approval   # Deploy prod + approval
│
├── 04-strategies-deploiement/          # Semaine 2-3
│   ├── exercice-1-blue-green            # Blue/Green deployment
│   ├── exercice-2-canary               # Canary deployment
│   └── exercice-3-rollback-automatique  # Rollback auto
│
├── 05-reusable-workflows/             # Semaine 3
│   └── exercice-1-workflows-reutilisables
│
├── 06-notifications-monitoring-pipeline/ # Semaine 3
│   └── exercice-1-slack-notifications
│
├── mini-projet-pipeline/              # Semaine 3-4
│   └── Pipeline CI/CD complet
│
└── projet-monorepo-cicd/              # Semaine 4
    └── CI/CD monorepo multi-services
```

---

## Duree estimee

| Module | Duree estimee |
|---|---|
| 01 - GitHub Actions fondamentaux | 4-6 heures |
| 02 - Secrets et authentification | 3-4 heures |
| 03 - Environnements et deploiement | 3-4 heures |
| 04 - Strategies de deploiement | 5-7 heures |
| 05 - Reusable workflows | 2-3 heures |
| 06 - Notifications et monitoring | 2-3 heures |
| Mini-projet pipeline | 4-6 heures |
| Projet monorepo CI/CD | 6-8 heures |
| **Total** | **29-41 heures** |

---

## Concepts cles abordes

### CI - Integration Continue
- Linting automatique du code et des Dockerfiles
- Execution de tests unitaires et d'integration
- Build et scan de securite des images Docker
- Rapports de couverture de code

### CD - Deploiement Continu
- Deploiement automatique en staging
- Approbation manuelle pour la production
- Strategies blue/green et canary
- Rollback automatique en cas de probleme

### Securite
- Gestion des secrets avec GitHub Secrets
- Authentification OIDC (zero credentials stockees)
- Scan de vulnerabilites avec Trivy
- Permissions minimales (principe du moindre privilege)

### Observabilite
- Notifications Slack en temps reel
- Metriques de pipeline (duree, taux de succes)
- Dashboards de suivi

---

## Outils utilises

| Outil | Usage |
|---|---|
| GitHub Actions | Orchestration CI/CD |
| Docker | Build d'images |
| Trivy | Scan de vulnerabilites |
| Hadolint | Lint de Dockerfiles |
| ShellCheck | Lint de scripts shell |
| AWS CLI | Deploiement |
| Amazon ECR | Registre d'images Docker |
| Amazon ECS | Execution des conteneurs |
| Slack API | Notifications |

---

## Comment utiliser ce module

1. **Lisez la theorie** : Chaque module commence par un README avec les concepts
2. **Faites les exercices** : Dans l'ordre, chaque exercice construit sur le precedent
3. **Experimentez** : Modifiez les workflows, cassez-les, corrigez-les
4. **Validez** : Chaque exercice a des criteres de succes clairs
5. **Notez votre progression** : Utilisez le fichier PROGRESSION.md

---

## Conseils importants

> **Ne committez JAMAIS de secrets dans Git.** Utilisez toujours GitHub Secrets ou OIDC.

> **Testez localement quand possible.** L'outil `act` permet de tester les workflows en local.

> **Lisez les logs attentivement.** 80% des problemes de CI/CD se resolvent en lisant les logs.

> **Commencez simple.** Un pipeline qui marche vaut mieux qu'un pipeline complexe qui echoue.

---

## Ressources complementaires

- [Documentation officielle GitHub Actions](https://docs.github.com/en/actions)
- [GitHub Actions Marketplace](https://github.com/marketplace?type=actions)
- [OIDC avec AWS](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/configuring-openid-connect-in-amazon-web-services)
- [act - Run GitHub Actions locally](https://github.com/nektos/act)
- [Trivy Documentation](https://aquasecurity.github.io/trivy/)
