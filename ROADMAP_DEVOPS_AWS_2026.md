# Roadmap DevOps Cloud AWS — 2026
## Parcours optimisé : Intermédiaire → Job Ready en 6-9 mois

---

## 1. Vue d'ensemble du parcours

```
MOIS 1-2          MOIS 2-3          MOIS 3-4          MOIS 4-5          MOIS 5-6          MOIS 6-7         MOIS 7-9
┌──────────┐   ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│ Docker   │──▶│ CI/CD    │──▶│Terraform │──▶│ AWS Prod │──▶│ K8s/EKS  │──▶│ Monitoring│──▶│ Job Ready│
│ Avancé   │   │ Pro      │    │ Avancé   │    │ Ready    │    │ Scalable │    │ SecOps   │    │ Portfolio│
└──────────┘   └──────────┘    └──────────┘    └──────────┘    └──────────┘    └──────────┘    └──────────┘
```

**Principe directeur** : chaque phase produit un livrable concret réutilisable dans ton portfolio. Rien n'est jeté. Chaque exercice s'empile sur le précédent.

**Investissement estimé** : 15-20h/semaine minimum. 25h+ recommandé pour viser 6 mois.

**Budget AWS** : ~30-50€/mois avec le Free Tier + instances spot + nettoyage rigoureux. Utilise `aws-nuke` ou des scripts de cleanup systématiques.

---

## 2. Les 7 phases détaillées

---

## PHASE 1 — Docker & Conteneurisation avancée (Semaines 1-6)

### Compétences à acquérir

- Multi-stage builds optimisés (images < 50MB)
- Docker networking avancé (bridge custom, overlay)
- Docker Compose multi-services avec healthchecks
- Gestion des volumes et persistance production
- Sécurité des images (user non-root, scan de vulnérabilités)
- Registre privé (ECR, configuration auth)
- Docker buildx et builds multi-architecture
- Optimisation du layer caching pour CI

### Pourquoi c'est crucial en entreprise

Tout tourne dans des conteneurs en 2026. Un DevOps qui ne maîtrise pas Docker à un niveau avancé est bloqué dès le premier jour. Les multi-stage builds et la sécurité des images sont testés en entretien. La capacité à débugger un conteneur qui ne démarre pas en production est quotidienne.

### Exercices techniques concrets

**Exercice 1 — Multi-stage build optimisé**
```dockerfile
# Objectif : builder une app Go ou Node en multi-stage
# Contrainte : image finale < 30MB, user non-root, pas de shell
# Mesure : compare la taille avant/après optimisation
```

**Exercice 2 — Compose production-grade**
```yaml
# Objectif : Stack complète avec :
# - App backend (Node ou Python)
# - PostgreSQL avec volume persistant
# - Redis cache
# - Nginx reverse proxy
# - Healthchecks sur chaque service
# - Réseau isolé front/back
# - .env pour la config
# Contrainte : docker compose up doit lancer tout sans intervention
```

**Exercice 3 — Debug conteneur**
```bash
# Scénarios à résoudre :
# 1. Conteneur qui restart en boucle (OOMKilled)
# 2. Conteneur qui ne résout pas un DNS interne
# 3. Conteneur qui ne peut pas écrire dans un volume (permissions)
# 4. Build qui prend 10 min → optimiser à < 30s
# Outils : docker logs, docker inspect, docker exec, docker stats
```

**Exercice 4 — Scan de sécurité**
```bash
# Scanner tes images avec Trivy
# Objectif : 0 vulnérabilité CRITICAL/HIGH
# Fixer les vulnérabilités en changeant l'image de base ou en mettant à jour les packages
trivy image ton-image:latest
```

### Mini-projet

**API Microservices conteneurisée**
- 2 services backend (auth + api), 1 frontend, 1 BDD, 1 cache
- Docker Compose avec profiles (dev / prod)
- Makefile avec targets : build, test, lint, up, down, logs
- Images scannées avec Trivy, 0 vulnérabilité critique
- Documentation du setup dans un README clair

### Projet réel type production

**Plateforme de raccourcissement d'URL conteneurisée**
- Backend en Go ou Python (FastAPI)
- PostgreSQL pour le stockage
- Redis pour le cache des redirections fréquentes
- Nginx avec rate limiting
- Tout orchestré via Compose
- Tests d'intégration qui tournent dans des conteneurs
- Script de backup de la BDD conteneurisé
- Monitoring basique avec healthchecks

### Erreurs fréquentes

| Erreur | Correction |
|--------|-----------|
| Lancer les conteneurs en root | Toujours `USER nonroot` dans le Dockerfile |
| Images de 1GB+ | Multi-stage build avec alpine ou distroless |
| Pas de .dockerignore | Toujours exclure node_modules, .git, .env |
| Secrets dans les variables d'env du Compose | Utiliser Docker secrets ou les monter en fichier |
| Pas de healthcheck | Toujours définir un healthcheck sur les services critiques |
| Layer caching cassé | Copier les fichiers de dépendances AVANT le code source |

### Compétences réelles acquises

- [x] Créer et optimiser des images Docker production-grade
- [x] Orchestrer des stacks multi-services avec Compose
- [x] Débugger des problèmes de conteneurs en conditions réelles
- [x] Sécuriser des images et les scanner
- [x] Gérer le networking et la persistance Docker

---

## PHASE 2 — CI/CD professionnel (Semaines 5-10)

### Compétences à acquérir

- GitHub Actions : workflows, jobs, steps, matrix, cache
- Pipeline multi-étapes : lint → test → build → scan → push → deploy
- Gestion des secrets dans CI (GitHub Secrets, OIDC avec AWS)
- Artifact management (ECR, GitHub Packages)
- Stratégies de déploiement : blue/green, canary, rolling
- GitOps basics (déploiement déclenché par merge sur main)
- Branch protection et merge rules
- Pipeline de rollback automatisé

### Pourquoi c'est crucial en entreprise

Un DevOps qui ne sait pas écrire un pipeline CI/CD complet n'est pas opérationnel. En entreprise, les développeurs ne déploient jamais manuellement. La CI/CD est le premier point de contact entre les devs et l'infra. Si le pipeline est lent ou cassé, toute l'équipe est bloquée.

### Exercices techniques concrets

**Exercice 1 — Pipeline complet GitHub Actions**
```yaml
# .github/workflows/ci.yml
# Objectif : Pipeline qui se déclenche sur PR et push sur main
# Étapes :
# 1. Lint (hadolint pour Dockerfile, shellcheck pour scripts)
# 2. Tests unitaires
# 3. Build image Docker
# 4. Scan sécurité (Trivy)
# 5. Push sur ECR (seulement sur main)
# 6. Deploy sur staging (seulement sur main)
# Contraintes :
# - Cache Docker layers entre builds
# - Matrix strategy pour tester sur plusieurs versions
# - Utiliser OIDC pour l'auth AWS (pas d'access keys)
```

**Exercice 2 — Pipeline avec environnements**
```yaml
# Objectif : staging auto, production avec approbation manuelle
# Utiliser les GitHub Environments avec protection rules
# Ajouter des smoke tests post-deploy
# Rollback automatique si les smoke tests échouent
```

**Exercice 3 — Reusable workflows**
```yaml
# Créer des workflows réutilisables pour :
# - Build et push d'image Docker
# - Deploy sur ECS
# - Notification Slack
# Les appeler depuis les pipelines de chaque service
```

**Exercice 4 — OIDC AWS sans access keys**
```yaml
# Configurer l'authentification GitHub → AWS via OIDC
# Objectif : zéro access key dans les secrets
# Utiliser aws-actions/configure-aws-credentials avec role-to-assume
```

### Mini-projet

**Pipeline CI/CD pour l'app de la Phase 1**
- Pipeline complet : lint → test → build → scan → push ECR → deploy
- 2 environnements : staging (auto) et production (approval)
- Notifications (Slack webhook ou GitHub status)
- Dashboard de status du pipeline
- Temps de pipeline < 5 minutes

### Projet réel type production

**Monorepo avec CI/CD multi-services**
- 3 services dans un monorepo
- Détection des changements (paths filter) pour ne builder que ce qui a changé
- Pipeline indépendant par service
- Déploiement progressif (staging → canary → production)
- Rollback automatique sur échec des health checks
- Métriques de pipeline (temps de build, taux de succès)

### Erreurs fréquentes

| Erreur | Correction |
|--------|-----------|
| Access keys AWS en secrets GitHub | Utiliser OIDC (role-based auth) |
| Pipeline de 20+ minutes | Cache Docker layers, paralléliser les jobs |
| Pas de rollback | Toujours prévoir un mécanisme de rollback automatique |
| Tests qui passent en local mais échouent en CI | Utiliser le même Dockerfile pour dev et CI |
| Secrets en clair dans les logs | Masquer avec `::add-mask::` |
| Déployer sans smoke tests | Toujours vérifier que le service répond après deploy |

### Compétences réelles acquises

- [x] Écrire des pipelines CI/CD complets et maintenables
- [x] Gérer les secrets et l'authentification cloud en CI
- [x] Implémenter des stratégies de déploiement progressif
- [x] Optimiser les temps de pipeline
- [x] Mettre en place du GitOps basique

---

## PHASE 3 — Infrastructure as Code avec Terraform (Semaines 8-14)

### Compétences à acquérir

- HCL avancé : modules, workspaces, dynamic blocks, for_each
- State management : remote state (S3 + DynamoDB), state locking
- Structure de projet Terraform production (modules réutilisables)
- Terraform Cloud / remote execution
- Import de ressources existantes
- Gestion des secrets avec Terraform (SSM Parameter Store, Secrets Manager)
- Testing IaC : `terraform validate`, `terraform plan`, `tflint`, `checkov`
- Drift detection et réconciliation
- Modules communautaires vs custom

### Pourquoi c'est crucial en entreprise

L'infrastructure manuelle est morte. Tout est codé, versionné, reviewé. Terraform est le standard de facto multi-cloud. Un DevOps qui crée des ressources AWS dans la console n'est pas professionnel. Le code Terraform est reviewé en PR comme du code applicatif.

### Exercices techniques concrets

**Exercice 1 — Bootstrap Terraform**
```hcl
# Objectif : Créer le backend Terraform lui-même
# - Bucket S3 pour le state
# - DynamoDB table pour le locking
# - IAM role pour Terraform
# Contrainte : le premier apply est local, puis migrer vers remote
```

**Exercice 2 — Module VPC production**
```hcl
# Créer un module réutilisable VPC avec :
# - 3 subnets publics, 3 subnets privés (multi-AZ)
# - NAT Gateway (single ou multi-AZ selon variable)
# - Route tables
# - Network ACLs
# - Flow logs vers CloudWatch
# - Variables : cidr_block, environment, enable_nat_ha
# - Outputs : subnet_ids, vpc_id, nat_gateway_ids
```

**Exercice 3 — Module ECS complet**
```hcl
# Module qui déploie :
# - ECS Cluster (Fargate)
# - Task Definition
# - Service avec ALB
# - Auto Scaling policies
# - CloudWatch log group
# - Security Groups
# - IAM roles (task role + execution role)
# Paramétrable via variables
```

**Exercice 4 — Workspaces multi-environnement**
```hcl
# Même code, 3 environnements : dev, staging, prod
# Utiliser des tfvars par environnement
# OU utiliser Terraform workspaces
# Comparer les deux approches et documenter les trade-offs
```

**Exercice 5 — Tests et validation**
```bash
# Pipeline Terraform dans CI :
# 1. terraform fmt -check
# 2. terraform validate
# 3. tflint
# 4. checkov (scan sécurité)
# 5. terraform plan (avec output sauvegardé)
# 6. terraform apply (seulement sur main, avec approval)
```

### Mini-projet

**Infrastructure complète d'une app web**
- VPC multi-AZ
- ALB + ECS Fargate
- RDS PostgreSQL (multi-AZ en prod, single en dev)
- ElastiCache Redis
- S3 pour les assets statiques
- CloudFront CDN
- Route53 DNS
- Tout en modules Terraform réutilisables

### Projet réel type production

**Plateforme multi-environnement complète**
- Repo Terraform structuré :
```
terraform/
├── modules/
│   ├── vpc/
│   ├── ecs/
│   ├── rds/
│   ├── alb/
│   ├── monitoring/
│   └── security/
├── environments/
│   ├── dev/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── terraform.tfvars
│   ├── staging/
│   └── prod/
├── global/
│   ├── iam/
│   ├── route53/
│   └── ecr/
└── README.md
```
- Pipeline CI/CD Terraform (plan sur PR, apply sur merge)
- State séparé par environnement
- Coût estimé avec Infracost intégré au pipeline
- Documentation auto avec terraform-docs

### Erreurs fréquentes

| Erreur | Correction |
|--------|-----------|
| State local | Toujours remote state (S3 + DynamoDB lock) |
| Tout dans un seul fichier main.tf | Découper en fichiers logiques + modules |
| Hardcoder des valeurs | Variables + tfvars par environnement |
| Pas de state locking | DynamoDB obligatoire pour le locking |
| `terraform apply` sans plan | Toujours `plan -out=plan.tfplan` puis `apply plan.tfplan` |
| Ignorer le drift | Mettre en place une détection de drift régulière |
| Secrets dans le state | Utiliser SSM/Secrets Manager + data sources |
| Modules trop couplés | Un module = une responsabilité |

### Compétences réelles acquises

- [x] Structurer un projet Terraform professionnel
- [x] Créer des modules réutilisables et maintenables
- [x] Gérer le state de manière sécurisée
- [x] Intégrer Terraform dans une pipeline CI/CD
- [x] Déployer une infrastructure multi-environnement complète

---

## PHASE 4 — Cloud AWS Production Ready (Semaines 12-20)

### Compétences à acquérir

- **IAM** : policies avancées, conditions, permission boundaries, SCP, cross-account roles
- **VPC** : peering, endpoints (Gateway + Interface), Transit Gateway, flow logs
- **EC2** : ASG, launch templates, spot instances, placement groups
- **S3** : lifecycle policies, replication, encryption, bucket policies, presigned URLs
- **RDS** : multi-AZ, read replicas, backup/restore, parameter groups, Performance Insights
- **ALB/NLB** : path-based routing, host-based routing, WAF integration, SSL/TLS
- **ECS** : Fargate avancé, service discovery, task placement strategies
- **ECR** : lifecycle policies, image scanning, cross-account access
- **Route53** : hosted zones, health checks, routing policies (weighted, failover, latency)
- **CloudWatch** : metrics, alarms, dashboards, Logs Insights, composite alarms
- **Cost optimization** : Reserved Instances, Savings Plans, Cost Explorer, budgets

### Pourquoi c'est crucial en entreprise

AWS est le cloud dominant. Un DevOps AWS doit comprendre chaque service en profondeur, pas juste savoir les déployer. Les questions d'entretien portent sur le POURQUOI des choix d'architecture. Savoir que RDS multi-AZ fait du failover synchrone vs read replica qui est asynchrone, c'est ce qui fait la différence.

### Exercices techniques concrets

**Exercice 1 — Architecture réseau sécurisée**
```
Objectif : Déployer un VPC production avec :
- Public subnets (ALB uniquement)
- Private subnets (app servers)
- Isolated subnets (bases de données, aucun accès internet)
- NAT Gateway pour les subnets privés
- VPC Endpoints pour S3 et ECR (pas de trafic via internet)
- Flow logs activés
- Bastion host ou SSM Session Manager pour l'accès
Contrainte : aucune ressource applicative dans un subnet public
```

**Exercice 2 — IAM zero trust**
```
Objectif :
- Créer un IAM role pour ECS tasks avec le minimum de permissions
- Implémenter une permission boundary
- Configurer un cross-account role pour accéder à un bucket S3 d'un autre compte
- Utiliser des conditions IAM (source IP, MFA, tag-based)
- Auditer avec IAM Access Analyzer
```

**Exercice 3 — Haute disponibilité**
```
Objectif : Déployer une app qui survit à la perte d'une AZ :
- ALB multi-AZ
- ECS Fargate avec tasks réparties sur 3 AZ
- RDS multi-AZ avec failover automatique
- ElastiCache avec mode cluster
- Test : désactiver un subnet → l'app continue de fonctionner
```

**Exercice 4 — Disaster Recovery**
```
Objectif :
- Backup RDS automatique + copie cross-region
- S3 cross-region replication
- Route53 health check avec failover vers une région secondaire
- Documenter le RTO et RPO
- Tester le restore complet
```

**Exercice 5 — Cost optimization**
```
Objectif :
- Analyser une facture AWS (utiliser Cost Explorer)
- Identifier les gaspillages (instances idle, EBS non attachés, etc.)
- Mettre en place des budgets et alertes
- Scheduler l'arrêt des environnements dev la nuit/weekend
- Comparer on-demand vs spot vs reserved pour un workload donné
```

### Mini-projet

**App web haute disponibilité complète**
- Architecture 3 tiers (ALB → ECS → RDS)
- Auto-scaling basé sur CPU et requêtes
- CDN CloudFront pour les assets statiques
- DNS Route53 avec health checks
- WAF basique (rate limiting, geo-blocking)
- Logging centralisé dans CloudWatch
- Alertes sur les métriques clés

### Projet réel type production

**Plateforme e-commerce simplifiée AWS-native**
- Frontend : S3 + CloudFront
- API : ECS Fargate derrière ALB
- Auth : Cognito (ou service custom)
- BDD : RDS PostgreSQL multi-AZ
- Cache : ElastiCache Redis
- Stockage fichiers : S3 avec presigned URLs
- Queue : SQS pour le traitement asynchrone (emails, notifications)
- DNS : Route53 avec certificat ACM
- Monitoring : CloudWatch dashboards + alertes
- Infrastructure : 100% Terraform
- CI/CD : GitHub Actions → ECR → ECS
- Coût estimé et documenté

### Erreurs fréquentes

| Erreur | Correction |
|--------|-----------|
| Security groups trop permissifs (0.0.0.0/0) | Principe du moindre privilège, référencer d'autres SG |
| Pas de chiffrement | Tout chiffrer : EBS, RDS, S3, transit (TLS) |
| Single AZ | Multi-AZ obligatoire pour tout service critique |
| RDS accessible depuis internet | Toujours dans un subnet privé/isolé |
| Pas de tags | Tagger TOUTES les ressources (env, team, project, cost-center) |
| Oublier les coûts NAT Gateway | ~32$/mois par NAT GW par AZ. Prévoir et utiliser VPC endpoints |
| IAM policies trop larges (`*`) | Toujours spécifier les ressources et actions exactes |

### Compétences réelles acquises

- [x] Concevoir une architecture AWS multi-tiers sécurisée
- [x] Implémenter la haute disponibilité et le disaster recovery
- [x] Configurer IAM de manière sécurisée (zero trust)
- [x] Optimiser les coûts AWS
- [x] Opérer et maintenir une infrastructure production

---

## PHASE 5 — Kubernetes & Architecture Scalable (Semaines 18-26)

### Compétences à acquérir

- Kubernetes core : Pods, Deployments, Services, ConfigMaps, Secrets, Namespaces
- Kubernetes avancé : HPA, PDB, Resource Quotas, Network Policies
- EKS : provisionnement, node groups (managed + Fargate), IRSA, add-ons
- Helm : charts, values, templating, umbrella charts
- Ingress : AWS Load Balancer Controller, cert-manager
- Service Mesh basics : comprendre le concept (pas obligatoire de déployer Istio)
- GitOps avec ArgoCD ou Flux
- Kubernetes RBAC
- Persistent Volumes avec EBS CSI driver
- Debugging Kubernetes (kubectl, logs, events, describe)

### Pourquoi c'est crucial en entreprise

Kubernetes est devenu le standard pour l'orchestration en production. EKS est le service managé le plus utilisé chez AWS. Un DevOps qui sait déployer et opérer un cluster EKS a un avantage compétitif majeur. Les entreprises migrent massivement de ECS vers EKS pour la portabilité et l'écosystème.

### Exercices techniques concrets

**Exercice 1 — Cluster EKS avec Terraform**
```hcl
# Déployer un cluster EKS avec :
# - Managed node group (2-5 nodes, t3.medium)
# - OIDC provider pour IRSA
# - AWS Load Balancer Controller (Helm)
# - EBS CSI Driver
# - CoreDNS, kube-proxy add-ons
# - Cluster autoscaler ou Karpenter
# Le tout via Terraform
```

**Exercice 2 — Déploiement d'app sur EKS**
```yaml
# Déployer l'app de la Phase 1 sur EKS :
# - Deployment avec resources requests/limits
# - Service (ClusterIP)
# - Ingress avec ALB (AWS LB Controller)
# - HPA (scaling sur CPU et custom metrics)
# - PDB (minimum 2 pods toujours up)
# - ConfigMap pour la config
# - Secret pour les credentials (via External Secrets Operator + AWS Secrets Manager)
# - Network Policy pour isoler les namespaces
```

**Exercice 3 — Helm chart custom**
```
# Créer un Helm chart pour ton app avec :
# - values.yaml pour dev/staging/prod
# - Templates : deployment, service, ingress, hpa, pdb
# - Helpers pour les labels et annotations
# - Tests Helm (helm test)
# - README auto-généré avec helm-docs
```

**Exercice 4 — GitOps avec ArgoCD**
```
# Installer ArgoCD sur EKS
# Configurer un Application qui :
# - Surveille un repo Git (branche main)
# - Synchronise automatiquement les manifests
# - Gère les environnements via des overlays Kustomize ou Helm values
# - Permet le rollback en un clic
```

**Exercice 5 — Debug Kubernetes**
```
# Scénarios à résoudre :
# 1. Pod en CrashLoopBackOff → identifier la cause
# 2. Pod en Pending → résoudre le scheduling
# 3. Service qui ne route pas vers les pods → vérifier selectors/labels
# 4. Ingress qui retourne 404 → debug ALB + target groups
# 5. HPA qui ne scale pas → vérifier metrics-server
# 6. Node NotReady → investiguer et récupérer
```

### Mini-projet

**Migration ECS → EKS**
- Prendre l'app déployée sur ECS (Phase 4)
- La migrer sur EKS avec Helm charts
- Comparer les deux approches (coûts, complexité, features)
- Documenter les trade-offs

### Projet réel type production

**Plateforme microservices sur EKS**
- 4+ microservices déployés sur EKS
- Helm charts pour chaque service
- ArgoCD pour le GitOps
- Ingress avec TLS (cert-manager + Let's Encrypt ou ACM)
- HPA + Cluster Autoscaler (ou Karpenter)
- Namespaces séparés par environnement
- Network Policies pour l'isolation
- External Secrets Operator pour les secrets
- Logging centralisé (Fluent Bit → CloudWatch)
- Infrastructure EKS 100% Terraform

### Erreurs fréquentes

| Erreur | Correction |
|--------|-----------|
| Pas de resource requests/limits | Toujours définir pour éviter le noisy neighbor |
| Secrets en clair dans les manifests | External Secrets Operator + Secrets Manager |
| Un seul replica | Minimum 2, avec PDB |
| Pas de Network Policies | Isoler les namespaces par défaut |
| kubectl apply manuellement en prod | GitOps uniquement (ArgoCD/Flux) |
| Node group unique | Séparer system/workload, utiliser spot pour non-critique |
| Ignorer les RBAC | Principle of least privilege sur le cluster aussi |

### Compétences réelles acquises

- [x] Déployer et opérer un cluster EKS production
- [x] Créer des Helm charts maintenables
- [x] Implémenter du GitOps avec ArgoCD
- [x] Débugger des problèmes Kubernetes complexes
- [x] Gérer le scaling et la haute disponibilité sur K8s

---

## PHASE 6 — Monitoring, Sécurité & DevSecOps (Semaines 24-30)

### Compétences à acquérir

- **Prometheus** : installation, configuration, PromQL, alerting rules, service discovery
- **Grafana** : dashboards, variables, alerting, data sources multiples
- **Logging** : stack centralisée (Fluent Bit → CloudWatch / OpenSearch)
- **Tracing** : concepts de distributed tracing (X-Ray ou OpenTelemetry)
- **Alerting** : SLI/SLO/SLA, alerting basé sur les SLO, PagerDuty/OpsGenie
- **Sécurité IAM avancée** : SCPs, permission boundaries, Access Analyzer, credential rotation
- **Secrets Management** : AWS Secrets Manager, rotation automatique, External Secrets
- **Sécurité réseau** : WAF, Shield, GuardDuty, Security Hub
- **DevSecOps pipeline** : SAST, DAST, dependency scanning, image scanning dans CI
- **Compliance** : AWS Config rules, conformance packs

### Pourquoi c'est crucial en entreprise

Un système sans monitoring est un système qui crashe sans prévenir. Un système sans sécurité est une faille qui attend d'être exploitée. En 2026, le DevSecOps n'est plus optionnel — la sécurité est intégrée dans le pipeline, pas ajoutée après coup. Les incidents de sécurité coûtent des millions et détruisent la confiance.

### Exercices techniques concrets

**Exercice 1 — Stack Prometheus + Grafana sur EKS**
```
# Déployer avec le Helm chart kube-prometheus-stack :
# - Prometheus avec retention 15 jours
# - Grafana avec dashboards pré-configurés
# - AlertManager avec notification Slack/email
# - Node exporter + kube-state-metrics
# Créer des dashboards custom :
# - Vue d'ensemble cluster (CPU, RAM, pods, nodes)
# - Vue par namespace
# - Vue par service (latency, error rate, throughput — RED method)
```

**Exercice 2 — Alerting SLO-based**
```
# Définir pour ton app :
# - SLI : latency p99 < 200ms, error rate < 0.1%
# - SLO : 99.9% availability sur 30 jours
# - Créer des alerting rules Prometheus basées sur le burn rate
# - Configurer les niveaux : warning (Slack) → critical (PagerDuty)
# - Créer un dashboard SLO avec error budget restant
```

**Exercice 3 — Pipeline DevSecOps complet**
```yaml
# Ajouter au pipeline CI/CD :
# 1. SAST : semgrep (analyse statique du code)
# 2. Dependency scan : trivy fs / npm audit / pip-audit
# 3. Image scan : trivy image (0 CRITICAL)
# 4. IaC scan : checkov / tfsec sur le code Terraform
# 5. Secret detection : gitleaks
# Bloquer le merge si une étape critique échoue
```

**Exercice 4 — Sécurité AWS hardening**
```
# Objectif :
# 1. Activer GuardDuty
# 2. Configurer AWS Config avec des rules (s3-bucket-public-read-prohibited, etc.)
# 3. Activer Security Hub et vérifier le score
# 4. Configurer IAM Access Analyzer
# 5. Mettre en place la rotation automatique des secrets (Secrets Manager)
# 6. Configurer WAF sur l'ALB (rate limiting, SQL injection protection)
# 7. Activer CloudTrail pour l'audit
```

**Exercice 5 — Incident Response drill**
```
# Simuler et résoudre :
# 1. Un service qui dépasse son SLO → identifier via dashboards, résoudre
# 2. Un pic de trafic → vérifier que l'autoscaling fonctionne
# 3. Une fuite de secret → rotation immédiate, audit des accès
# 4. Un node qui tombe → vérifier le self-healing K8s
# Documenter chaque incident dans un post-mortem template
```

### Mini-projet

**Observability complète de la plateforme**
- Prometheus + Grafana + AlertManager sur EKS
- Dashboards : cluster, services (RED method), SLO
- Logging centralisé avec Fluent Bit → CloudWatch Logs
- Alertes multi-niveaux configurées
- Runbooks pour chaque alerte

### Projet réel type production

**Plateforme sécurisée et observable**
- Reprendre l'infra de la Phase 5
- Ajouter l'observability complète (metrics, logs, alerting)
- Implémenter le pipeline DevSecOps
- Hardening AWS complet
- Documenter les SLI/SLO
- Créer un incident response playbook
- Dashboard exécutif (uptime, performance, coûts)

### Erreurs fréquentes

| Erreur | Correction |
|--------|-----------|
| Alerter sur tout | Alerter uniquement sur ce qui nécessite une action humaine |
| Pas de runbook | Chaque alerte doit avoir un runbook associé |
| Monitoring mais pas d'action | Le monitoring sans alertes configurées est inutile |
| Sécurité en dernier | Shift-left : intégrer dès le début dans le pipeline |
| Rotation manuelle des secrets | Automatiser avec Secrets Manager |
| Dashboards mais personne ne les regarde | Dashboards ciblés + alertes proactives |

### Compétences réelles acquises

- [x] Déployer et configurer une stack d'observability complète
- [x] Définir et monitorer des SLI/SLO
- [x] Implémenter un pipeline DevSecOps
- [x] Hardener une infrastructure AWS
- [x] Répondre à des incidents de manière structurée

---

## PHASE 7 — Job Ready : Simulation Entreprise (Semaines 28-36)

### Compétences à acquérir

- Architecture decision records (ADR)
- Documentation technique professionnelle
- Estimation de coûts et capacity planning
- Collaboration avec les développeurs (code review infra, PR process)
- On-call et incident management
- Communication technique (expliquer des choix à des non-techniques)
- Préparation aux entretiens techniques DevOps

### Pourquoi c'est crucial

Le gap entre "je sais faire" et "je suis embauchable" est énorme. Un employeur veut quelqu'un qui sait travailler en équipe, documenter ses choix, communiquer, et gérer des situations de stress (incidents). Cette phase transforme tes compétences techniques en compétences professionnelles.

### Exercices techniques concrets

**Exercice 1 — Architecture review**
```
# On te donne un schéma d'architecture (dessine-le toi-même) :
# - App monolithique sur un seul EC2 t2.micro
# - Base de données MySQL sur la même machine
# - Pas de backup, pas de monitoring, pas de CI/CD
# Objectif : produire un plan de migration vers une architecture production
# avec estimation des coûts, timeline, et risques
```

**Exercice 2 — Post-mortem rédaction**
```
# Simuler un incident :
# "Le service d'API est tombé pendant 45 minutes à 14h un mardi.
#  Cause : déploiement d'une nouvelle version avec un bug de connexion BDD."
# Écrire un post-mortem complet :
# - Timeline
# - Impact
# - Root cause analysis (5 Whys)
# - Action items avec owners et deadlines
```

**Exercice 3 — Entretien technique simulé**
```
# Questions typiques :
# 1. "Décris-moi l'architecture de ton dernier projet"
# 2. "Ton app reçoit 10x plus de trafic soudainement, que se passe-t-il ?"
# 3. "Comment tu gères un secret qui a fuité en production ?"
# 4. "Explique la différence entre blue/green et canary"
# 5. "Comment tu debugges un pod Kubernetes qui ne démarre pas ?"
# 6. "Dessine-moi une architecture AWS pour une app web scalable"
# Préparer des réponses structurées pour chacune
```

### Projet réel type production — Le projet capstone

**Voir section "3 projets portfolio" ci-dessous**

### Compétences réelles acquises

- [x] Communiquer techniquement de manière professionnelle
- [x] Prendre des décisions d'architecture et les justifier
- [x] Gérer des incidents et écrire des post-mortems
- [x] Passer un entretien technique DevOps avec confiance

---

## 3. Trois projets portfolio impressionnants

---

### Projet 1 : Infrastructure Platform (le plus impressionnant)

**Nom** : `cloud-platform` — Internal Developer Platform

**Description** : Plateforme qui permet à un développeur de déployer une app en production en une seule commande/PR.

**Architecture** :
```
┌─────────────────────────────────────────────────────────────────────┐
│                           Route53 (DNS)                             │
│                      *.app.tondomaine.com                           │
└───────────────┬─────────────────────────────────┬───────────────────┘
                │                                 │
        ┌───────▼───────┐                 ┌───────▼───────┐
        │  CloudFront   │                 │    WAF        │
        │  (Frontend)   │                 │  (Protection) │
        └───────┬───────┘                 └───────┬───────┘
                │                                 │
        ┌───────▼─────────────────────────────────▼───────┐
        │              ALB (Application Load Balancer)     │
        │           Path-based + Host-based routing        │
        └──────┬──────────────┬──────────────┬────────────┘
               │              │              │
        ┌──────▼──┐    ┌──────▼──┐    ┌──────▼──┐
        │ Service │    │ Service │    │ Service │
        │    A    │    │    B    │    │    C    │
        │(EKS Pod)│    │(EKS Pod)│    │(EKS Pod)│
        └────┬────┘    └────┬────┘    └────┬────┘
             │              │              │
        ┌────▼──────────────▼──────────────▼────┐
        │        Private Subnets (App Tier)      │
        └────────────────┬───────────────────────┘
                         │
        ┌────────────────▼───────────────────────┐
        │       Isolated Subnets (Data Tier)      │
        │  ┌─────────┐  ┌──────┐  ┌───────────┐ │
        │  │ RDS     │  │Redis │  │ S3        │ │
        │  │ (Multi- │  │(Elas-│  │ (VPC      │ │
        │  │  AZ)    │  │ tiC) │  │ Endpoint) │ │
        │  └─────────┘  └──────┘  └───────────┘ │
        └────────────────────────────────────────┘
```

**Stack** :
- Terraform modules pour chaque composant
- EKS avec Karpenter pour le scaling
- ArgoCD pour le GitOps
- Prometheus + Grafana pour l'observability
- GitHub Actions pour le CI/CD
- External Secrets Operator + AWS Secrets Manager
- Cert-manager pour les certificats TLS

**Ce qui impressionne un recruteur** :
- C'est une vraie plateforme, pas un tutorial
- Ça montre que tu comprends les besoins des développeurs
- L'architecture est celle d'une vraie entreprise
- Tout est codé, documenté, et reproductible

**Livrables** :
- Repo GitHub avec README professionnel
- Schéma d'architecture (draw.io ou Excalidraw)
- ADR (Architecture Decision Records) pour les choix clés
- Estimation de coûts AWS mensuels
- Guide de contribution

---

### Projet 2 : Pipeline CI/CD Multi-environnement

**Nom** : `deployment-pipeline` — Zero-downtime Deployment Platform

**Description** : Pipeline complet qui déploie une application de la PR au production avec zero downtime.

**Features** :
- PR ouvre un environnement preview éphémère
- Merge sur develop → deploy staging automatique
- Merge sur main → deploy production avec canary (10% → 50% → 100%)
- Rollback automatique si error rate > 1%
- Smoke tests + integration tests post-deploy
- Notification Slack à chaque étape
- Dashboard de déploiement (quelle version tourne où)
- Infrastructure de preview créée/détruite par Terraform

**Stack** :
- GitHub Actions (workflows réutilisables)
- Terraform pour les environnements preview
- ECS ou EKS pour le runtime
- CloudWatch + custom metrics pour les canary checks
- Slack webhook pour les notifications

**Ce qui impressionne** :
- Les environnements preview montrent une vraie maturité DevOps
- Le canary deployment avec rollback automatique est un sujet d'entretien classique
- C'est exactement ce que font les équipes DevOps senior

---

### Projet 3 : Observability & Incident Response Platform

**Nom** : `ops-platform` — Full Observability Stack

**Description** : Stack d'observability complète avec SLO monitoring et incident response automatisé.

**Features** :
- Prometheus + Grafana avec dashboards :
  - Golden signals par service (latency, traffic, errors, saturation)
  - SLO dashboard avec error budget burn rate
  - Cluster overview (nodes, pods, resources)
  - Cost dashboard (instances, data transfer, storage)
- AlertManager avec routing intelligent :
  - Warning → Slack
  - Critical → PagerDuty
  - P1 → auto-create incident ticket
- Runbooks automatisés (Kubernetes self-healing + custom scripts)
- Chaos engineering : injection de failles contrôlée (pod kill, network latency)
- Post-mortem template + process documenté
- Synthetic monitoring (health checks depuis l'extérieur)

**Ce qui impressionne** :
- Montre une compréhension mature de l'opérationnel
- Le SLO monitoring est très recherché
- Le chaos engineering montre une mentalité proactive

---

## 4. Architecture AWS complète expliquée comme en entreprise

### Contexte entreprise

Tu rejoins une startup SaaS B2B (100 clients, 50k users, croissance 20%/mois). Ils ont une app monolithique sur EC2 qu'ils veulent moderniser.

### Architecture cible

```
                              ┌──────────────┐
                              │   Route53     │
                              │  DNS + Health │
                              └──────┬───────┘
                                     │
                              ┌──────▼───────┐
                              │  CloudFront   │
                              │  CDN + WAF    │
                              │  ACM (TLS)    │
                              └──────┬───────┘
                                     │
                    ┌────────────────┼────────────────┐
                    │                │                │
             ┌──────▼───────┐       │         ┌──────▼───────┐
             │  S3 Bucket   │       │         │    ALB       │
             │  (Frontend)  │       │         │  (API)       │
             │  React SPA   │       │         └──────┬───────┘
             └──────────────┘       │                │
                                    │         ┌──────▼───────────────────┐
                                    │         │    EKS Cluster           │
                                    │         │  ┌─────────────────────┐ │
                                    │         │  │ Namespace: prod     │ │
                                    │         │  │ ┌─────┐ ┌─────┐   │ │
                                    │         │  │ │Auth │ │API  │   │ │
                                    │         │  │ │Svc  │ │Svc  │   │ │
                                    │         │  │ └──┬──┘ └──┬──┘   │ │
                                    │         │  │    │       │      │ │
                                    │         │  │ ┌──▼──┐ ┌──▼──┐  │ │
                                    │         │  │ │Notif│ │Worker│  │ │
                                    │         │  │ │Svc  │ │Svc   │  │ │
                                    │         │  │ └─────┘ └──────┘  │ │
                                    │         │  └─────────────────────┘ │
                                    │         │                          │
                                    │         │  ArgoCD | Prometheus     │
                                    │         │  Grafana | FluentBit     │
                                    │         └──────────────────────────┘
                                    │                │
                    ┌───────────────┼────────────────┼──────────────┐
                    │               │                │              │
             ┌──────▼──────┐ ┌─────▼──────┐ ┌──────▼─────┐ ┌─────▼──────┐
             │   RDS       │ │ ElastiCache│ │    SQS     │ │    S3      │
             │ PostgreSQL  │ │   Redis    │ │  Queues    │ │  Assets    │
             │ Multi-AZ    │ │  Cluster   │ │            │ │  Uploads   │
             │ Encrypted   │ │            │ │            │ │  Encrypted │
             └─────────────┘ └────────────┘ └────────────┘ └────────────┘

         ┌──────────────────────────────────────────────────────────────┐
         │                    VPC 10.0.0.0/16                          │
         │  ┌─────────────┐  ┌──────────────┐  ┌───────────────────┐  │
         │  │Public       │  │Private        │  │Isolated           │  │
         │  │Subnets      │  │Subnets        │  │Subnets            │  │
         │  │ALB, NAT GW  │  │EKS nodes,     │  │RDS, ElastiCache   │  │
         │  │Bastion (opt)│  │Lambda (opt)   │  │No internet access │  │
         │  └─────────────┘  └──────────────┘  └───────────────────┘  │
         │                                                             │
         │  VPC Endpoints: S3, ECR, STS, Logs, Secrets Manager        │
         │  Flow Logs → CloudWatch                                     │
         └─────────────────────────────────────────────────────────────┘

         ┌──────────────────────────────────────────────────────────────┐
         │                    Sécurité & Compliance                     │
         │  GuardDuty | Security Hub | CloudTrail | AWS Config          │
         │  IAM Access Analyzer | Secrets Manager (rotation auto)      │
         └──────────────────────────────────────────────────────────────┘

         ┌──────────────────────────────────────────────────────────────┐
         │                    CI/CD Pipeline                            │
         │  GitHub → GitHub Actions → ECR → ArgoCD → EKS              │
         │  Terraform plan (PR) → apply (merge main)                  │
         └──────────────────────────────────────────────────────────────┘
```

### Décisions d'architecture et justifications

| Décision | Pourquoi | Alternative rejetée |
|----------|----------|-------------------|
| EKS vs ECS | Portabilité, écosystème riche, standard industrie | ECS plus simple mais vendor lock-in |
| Fargate vs EC2 nodes | EC2 managed nodes pour le contrôle + coût | Fargate plus cher pour du workload constant |
| RDS Multi-AZ | Failover auto < 60s, RPO ~0 | RDS single (risque de downtime) |
| CloudFront + S3 | Frontend découplé, cache global, coût minimal | Servir depuis EKS (coût + latence) |
| SQS pour async | Découplage, retry natif, DLQ | Redis pub/sub (pas de persistance garantie) |
| ArgoCD | GitOps, audit trail, rollback facile | Déploiement direct depuis CI (pas d'audit) |
| Karpenter | Scaling nodes rapide, cost-aware | Cluster Autoscaler (plus lent) |

### Estimation des coûts mensuels (production)

| Service | Config | Coût estimé |
|---------|--------|-------------|
| EKS Cluster | 1 cluster | ~73$ |
| EC2 (nodes) | 3x t3.large (RI 1 an) | ~140$ |
| RDS | db.r6g.large Multi-AZ (RI) | ~220$ |
| ElastiCache | cache.r6g.large cluster | ~150$ |
| ALB | 1 ALB + trafic | ~30$ |
| NAT Gateway | 2 AZ | ~65$ |
| CloudFront | 100GB/mois | ~10$ |
| S3 | 100GB + requêtes | ~5$ |
| Route53 | 1 hosted zone | ~1$ |
| CloudWatch | Logs + metrics | ~30$ |
| ECR | Images | ~5$ |
| Secrets Manager | 10 secrets | ~5$ |
| **Total** | | **~734$/mois** |

*Note : les coûts baissent significativement avec Reserved Instances et Savings Plans.*

---

## 5. Quand commencer à postuler

### Tu es prêt quand :

- [x] Tu peux déployer une app conteneurisée sur AWS (ECS ou EKS) de A à Z sans tutorial
- [x] Tu peux écrire un pipeline CI/CD complet de mémoire
- [x] Tu peux créer une infrastructure multi-environnement en Terraform
- [x] Tu sais expliquer POURQUOI tu fais chaque choix d'architecture
- [x] Tu peux dessiner une architecture AWS complète sur un tableau blanc
- [x] Tu sais debugger sans Google les problèmes Docker/K8s/Terraform courants
- [x] Tu as au moins 2 des 3 projets portfolio terminés et documentés
- [x] Tu peux répondre à 80% des questions d'entretien ci-dessous

### Timeline réaliste :

| Mois | Action |
|------|--------|
| Mois 4-5 | Commencer à postuler sur des postes junior DevOps / Cloud Engineer |
| Mois 5-6 | Postuler activement (postes mid-level si projets solides) |
| Mois 6-7 | Interviews techniques avec confiance |
| Mois 7-9 | Cibler les postes mid-level DevOps / SRE |

**Commence à postuler AVANT d'être "parfaitement prêt"**. Les entretiens sont un muscle — il faut s'entraîner. Les premiers seront des échecs d'apprentissage, et c'est normal.

---

## 6. Compétences testées en entretien DevOps

### Questions techniques fréquentes

**Docker & Conteneurisation**
1. Quelle est la différence entre CMD et ENTRYPOINT ?
2. Comment optimiser la taille d'une image Docker ?
3. Explique le multi-stage build et quand l'utiliser.
4. Comment debugger un conteneur qui ne démarre pas ?
5. Quelle est la différence entre COPY et ADD ?

**CI/CD**
1. Décris un pipeline CI/CD complet pour une app en production.
2. Quelle est la différence entre blue/green, canary et rolling update ?
3. Comment gères-tu les secrets dans un pipeline CI/CD ?
4. Comment implémentes-tu un rollback automatique ?
5. Quels sont tes critères pour valider un déploiement en production ?

**Terraform / IaC**
1. Comment gères-tu le state Terraform en équipe ?
2. Explique la différence entre `terraform import` et écrire la ressource from scratch.
3. Comment structures-tu un projet Terraform multi-environnement ?
4. Qu'est-ce qu'un state lock et pourquoi c'est important ?
5. Comment gères-tu les secrets dans Terraform ?

**AWS**
1. Dessine-moi une architecture 3-tiers haute disponibilité sur AWS.
2. Explique la différence entre Security Groups et NACLs.
3. Comment sécurises-tu l'accès à une base RDS ?
4. Qu'est-ce qu'un VPC endpoint et pourquoi l'utiliser ?
5. Comment optimises-tu les coûts AWS ?
6. Explique le principe de least privilege avec IAM.
7. Quelle est la différence entre RDS Multi-AZ et Read Replica ?
8. Comment gères-tu le disaster recovery ?

**Kubernetes**
1. Un pod est en CrashLoopBackOff, comment tu investigues ?
2. Explique la différence entre un Deployment et un StatefulSet.
3. Comment fonctionne le HPA ?
4. Qu'est-ce qu'un Ingress et comment ça fonctionne sur EKS ?
5. Comment gères-tu les secrets dans Kubernetes ?
6. Explique les Resource Requests vs Limits.

**Monitoring & Sécurité**
1. Quels sont les golden signals / RED method ?
2. Comment définis-tu un SLO et comment le monitores-tu ?
3. Comment gères-tu un secret qui a fuité en production ?
4. Décris ton pipeline DevSecOps.
5. Qu'est-ce qu'un post-mortem et comment l'écris-tu ?

### Soft skills testées

- Capacité à expliquer des concepts techniques simplement
- Réaction face à un incident (calme, méthodique, communication)
- Capacité à challenger un choix technique et proposer des alternatives
- Connaissance des trade-offs (coût vs performance vs complexité)
- Esprit d'automatisation ("si je le fais 2 fois, j'automatise")

### Format d'entretien courant (2026)

1. **Screening** (30 min) : culture fit + questions basiques
2. **Technique 1** (60 min) : questions théoriques + design d'architecture sur tableau blanc
3. **Technique 2** (60-90 min) : exercice pratique (écrire un Terraform, un pipeline, un Dockerfile, débugger un problème)
4. **System Design** (45 min) : concevoir une architecture complète pour un cas d'usage
5. **Behavioral** (30 min) : gestion d'incidents, travail en équipe, communication

---

## 7. Certification AWS — Plan de préparation

### AWS Solutions Architect Associate (SAA-C03)

**Quand** : Mois 4-5 (après la Phase 4)

**Pourquoi** : C'est LA certification AWS de référence. Elle valide tes connaissances d'architecture et ouvre des portes. De nombreuses offres d'emploi la mentionnent explicitement.

**Plan de préparation (4-6 semaines)**

| Semaine | Focus |
|---------|-------|
| S1 | IAM, VPC, EC2, Security Groups — Revoir en profondeur |
| S2 | S3, RDS, DynamoDB, ElastiCache — Stockage et BDD |
| S3 | ELB, Auto Scaling, Route53, CloudFront — High availability |
| S4 | SQS, SNS, Lambda, API Gateway — Serverless et messaging |
| S5 | CloudWatch, CloudTrail, AWS Config — Monitoring et compliance |
| S6 | Practice exams (minimum 4 examens blancs complets) |

**Ressources** :
- Adrian Cantrill (cantrill.io) — Le meilleur cours, très orienté pratique
- Tutorials Dojo — Practice exams (indispensable)
- AWS Skill Builder — Labs officiels gratuits
- La documentation officielle AWS pour approfondir

**Conseil** : Si tu fais les phases 1-4 sérieusement, tu connais déjà 60-70% du contenu de l'examen. La préparation spécifique sert surtout à couvrir les services que tu n'as pas pratiqués (serverless, DynamoDB, etc.) et à t'habituer au format des questions.

### AWS DevOps Engineer Professional (DOP-C02)

**Quand** : Mois 7-9 (après la Phase 6)

**Pourquoi** : C'est la certification qui dit "je suis un DevOps AWS senior". Elle est significativement plus difficile que la SAA et très respectée. Elle couvre exactement ton parcours : CI/CD, IaC, monitoring, sécurité, incident response.

**Plan de préparation (6-8 semaines)**

| Semaine | Focus |
|---------|-------|
| S1-2 | SDLC Automation : CodePipeline, CodeBuild, CodeDeploy, CI/CD patterns |
| S3-4 | Configuration Management & IaC : CloudFormation avancé, Terraform parallèle, SSM |
| S5 | Monitoring & Logging : CloudWatch avancé, X-Ray, OpenSearch |
| S6 | Policies & Standards : Config Rules, SCPs, compliance automation |
| S7 | Incident & Event Response : auto-remediation, Lambda, EventBridge |
| S8 | Practice exams (minimum 5 examens blancs) |

**Ressources** :
- Adrian Cantrill (cours DevOps Pro)
- Tutorials Dojo practice exams (DevOps Pro)
- Whizlabs practice exams
- AWS Well-Architected Framework (lire les piliers)

**Conseil** : Cette certification est DURE. Score de passage : 750/1000. Les questions sont des scénarios longs avec des réponses très proches. La clé est de comprendre le "AWS way" de résoudre les problèmes.

### Stratégie de certification

```
Mois 1-4 : Focus sur l'apprentissage pratique (pas de certif)
Mois 4-5 : Passer SAA-C03 → boost immédiat du CV
Mois 5-7 : Continuer l'apprentissage + postuler
Mois 7-9 : Passer DOP-C02 → positionnement senior
```

**Important** : Les certifications SEULES ne suffisent pas. Un candidat avec des projets portfolio + une certif bat toujours un candidat avec 3 certifs mais aucun projet concret.

---

## 8. Planning semaine par semaine (vue condensée)

| Semaine | Phase | Focus principal | Livrable |
|---------|-------|----------------|----------|
| 1-2 | P1 | Docker multi-stage, Compose | Stack Compose complète |
| 3-4 | P1 | Networking, sécurité, debug | App microservices conteneurisée |
| 5-6 | P1+P2 | Projet Docker + début CI/CD | URL shortener + premier pipeline |
| 7-8 | P2 | GitHub Actions avancé | Pipeline multi-env |
| 9-10 | P2 | Déploiement strategies, GitOps | Pipeline canary + rollback |
| 11-12 | P3 | Terraform basics → modules | Bootstrap + module VPC |
| 13-14 | P3 | Modules avancés, multi-env | Infra complète Terraform |
| 15-16 | P3+P4 | Terraform CI/CD + AWS core | Pipeline Terraform + IAM/VPC |
| 17-18 | P4 | AWS HA, ECS, RDS | App déployée sur ECS |
| 19-20 | P4 | AWS avancé, cost, DR | Projet e-commerce AWS |
| 21-22 | P4+P5 | **Passer SAA-C03** + K8s basics | Certification + premiers pods |
| 23-24 | P5 | EKS, Helm, déploiements | App sur EKS avec Helm |
| 25-26 | P5 | ArgoCD, GitOps, scaling | Plateforme microservices EKS |
| 27-28 | P6 | Prometheus, Grafana, alerting | Stack observability |
| 29-30 | P6 | DevSecOps, sécurité AWS | Pipeline sécurisé |
| 31-32 | P7 | Projet portfolio 1 | Cloud Platform |
| 33-34 | P7 | Projet portfolio 2 + entretiens | Deployment Pipeline |
| 35-36 | P7 | Projet portfolio 3 + **DOP-C02** | Ops Platform + Certification |

---

## 9. Checklist finale — "Suis-je prêt ?"

### Compétences techniques (score /10 pour chaque)

```
[ ] Docker : build optimisé, debug, sécurité                    /10
[ ] CI/CD : pipeline complet, stratégies de deploy               /10
[ ] Terraform : modules, multi-env, state management             /10
[ ] AWS : architecture 3-tiers, HA, sécurité, coûts             /10
[ ] Kubernetes : EKS, Helm, GitOps, debug                        /10
[ ] Monitoring : Prometheus/Grafana, SLO, alerting               /10
[ ] Sécurité : IAM, DevSecOps, secrets management                /10
[ ] Communication : expliquer, documenter, post-mortem            /10
```

**Score minimum pour postuler : 6/10 sur chaque compétence, 7+ sur AWS et Terraform.**

### Portfolio

```
[ ] Au moins 2 projets sur GitHub avec README professionnel
[ ] Schémas d'architecture pour chaque projet
[ ] Code Terraform propre et modulaire
[ ] Pipelines CI/CD fonctionnels
[ ] Au moins 1 certification AWS
```

### Présence en ligne

```
[ ] GitHub avec activité régulière (commits verts)
[ ] LinkedIn à jour avec titre "DevOps Engineer | AWS"
[ ] Optionnel : blog technique (même 2-3 articles)
```

---

## 10. Règles d'or du parcours

1. **Jamais de console AWS** — Tout en Terraform. Si tu crées une ressource dans la console, tu la supprimes et tu la recrées en Terraform.

2. **Jamais de déploiement manuel** — Tout passe par un pipeline. Si tu fais `kubectl apply` manuellement en prod, c'est un échec.

3. **Toujours versionner** — Git pour tout. Terraform, pipelines, configs, scripts, documentation.

4. **Toujours documenter** — README pour chaque projet. ADR pour chaque décision. Runbook pour chaque alerte.

5. **Toujours sécuriser** — Least privilege, chiffrement, scan, rotation. La sécurité n'est pas une feature, c'est un standard.

6. **Détruire et recréer** — Si tu ne peux pas recréer ton infra from scratch en 30 minutes, c'est qu'elle n'est pas correctement codée.

7. **Nettoyage systématique** — `terraform destroy` à la fin de chaque session de pratique. AWS coûte cher si tu oublies.

8. **Apprendre en profondeur** — Ne pas juste copier un tutorial. Comprendre CHAQUE ligne de code/config. Savoir POURQUOI.

---

*Dernière mise à jour : Février 2026*
*Adaptée au marché DevOps/Cloud français et européen*
