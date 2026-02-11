# Phase 4 - AWS Production - Suivi de progression

## Instructions

Cochez chaque element au fur et a mesure de votre avancement.
Syntaxe : remplacez `[ ]` par `[x]` quand l'element est complete.

---

## Module 1 : VPC et Networking avance (Semaines 12-13)

### Theorie

- [ ] Lire le README.md du module 01-vpc-networking-avance
- [ ] Comprendre l'architecture VPC 3-tier (public / prive / isole)
- [ ] Comprendre le fonctionnement des NAT Gateways
- [ ] Comprendre la difference entre VPC Endpoints Gateway et Interface
- [ ] Comprendre le routage (route tables, associations)
- [ ] Comprendre les NACLs vs Security Groups
- [ ] Comprendre le VPC Flow Logs
- [ ] Comprendre les concepts de CIDR et planification d'adressage

### Exercice 1 : VPC Production

- [ ] Lire le README.md de l'exercice 1
- [ ] Creer le fichier providers.tf avec la configuration AWS
- [ ] Creer le VPC principal avec le CIDR /16
- [ ] Creer les 3 subnets publics (un par AZ)
- [ ] Creer les 3 subnets prives (un par AZ)
- [ ] Creer les 3 subnets isoles (un par AZ)
- [ ] Configurer l'Internet Gateway
- [ ] Configurer le(s) NAT Gateway(s)
- [ ] Creer les route tables (publique, privee, isolee)
- [ ] Associer les route tables aux subnets
- [ ] Configurer les NACLs de base
- [ ] Activer les VPC Flow Logs vers CloudWatch
- [ ] Configurer l'acces bastion via SSM
- [ ] Tester la connectivite entre les tiers
- [ ] Valider avec `terraform plan` sans erreurs
- [ ] Deployer avec `terraform apply`
- [ ] Verifier dans la console AWS
- [ ] Documenter l'architecture deployee

### Exercice 2 : VPC Endpoints

- [ ] Lire le README.md de l'exercice 2
- [ ] Creer le VPC Endpoint Gateway pour S3
- [ ] Creer le VPC Endpoint Interface pour ECR (api + dkr)
- [ ] Creer le VPC Endpoint Interface pour STS
- [ ] Creer le VPC Endpoint Interface pour CloudWatch Logs
- [ ] Configurer les Security Groups des endpoints
- [ ] Mettre a jour les route tables (pour le Gateway endpoint)
- [ ] Tester l'acces S3 depuis un subnet prive sans Internet
- [ ] Verifier que le trafic reste prive (via Flow Logs)
- [ ] Deployer et valider
- [ ] Comparer les couts Gateway vs Interface

---

## Module 2 : IAM Zero Trust (Semaines 13-14)

### Theorie

- [ ] Lire le README.md du module 02-iam-zero-trust
- [ ] Comprendre les types de principals (users, roles, services)
- [ ] Comprendre la logique d'evaluation des policies
- [ ] Comprendre les types de policies (identity, resource, boundary, SCP)
- [ ] Maitriser les conditions IAM
- [ ] Comprendre AWS Organizations et les SCP
- [ ] Comprendre Access Analyzer

### Exercice 1 : Policies avancees

- [ ] Lire le README.md de l'exercice 1
- [ ] Creer un role IAM pour les taches ECS
- [ ] Ecrire une policy d'acces S3 avec restriction par prefix
- [ ] Ajouter des conditions basees sur les tags
- [ ] Ajouter des conditions de restriction par region
- [ ] Ajouter des conditions de restriction par IP source
- [ ] Tester avec `aws iam simulate-principal-policy`
- [ ] Verifier le fonctionnement via des appels API reels
- [ ] Deployer et valider

### Exercice 2 : Permission Boundaries

- [ ] Lire le README.md de l'exercice 2
- [ ] Creer la policy de permission boundary
- [ ] Definir les actions autorisees pour les developpeurs
- [ ] Empecher la creation de roles sans boundary
- [ ] Empecher la modification de la boundary elle-meme
- [ ] Appliquer la boundary aux roles developpeurs
- [ ] Tester l'escalade de privileges (doit echouer)
- [ ] Valider que les actions legitimes fonctionnent
- [ ] Deployer et valider

### Exercice 3 : Cross-Account

- [ ] Lire le README.md de l'exercice 3
- [ ] Creer le role dans le compte cible (trust policy)
- [ ] Configurer la policy d'assume-role dans le compte source
- [ ] Tester le STS AssumeRole
- [ ] Verifier les permissions dans le compte cible
- [ ] Configurer l'external ID pour la securite
- [ ] Tester avec AWS CLI (profil avec role_arn)
- [ ] Deployer et valider

---

## Module 3 : Compute - ECS Fargate (Semaines 15-16)

### Theorie

- [ ] Lire le README.md du module 03-compute-ecs-fargate
- [ ] Comprendre les concepts ECS (cluster, task def, service)
- [ ] Comprendre Fargate vs EC2 launch type
- [ ] Comprendre le networking des tasks (awsvpc)
- [ ] Comprendre le service discovery
- [ ] Comprendre les strategies de deploiement ECS
- [ ] Comprendre les roles IAM pour ECS (execution role, task role)

### Exercice 1 : Service ECS complet

- [ ] Lire le README.md de l'exercice 1
- [ ] Creer le cluster ECS
- [ ] Creer la task definition avec container definition
- [ ] Configurer les roles IAM (execution + task)
- [ ] Creer le groupe de logs CloudWatch
- [ ] Creer l'ALB avec target group
- [ ] Configurer les health checks
- [ ] Creer le service ECS Fargate
- [ ] Configurer les security groups (ALB + tasks)
- [ ] Deployer une image de test (nginx ou app simple)
- [ ] Verifier l'acces via l'URL de l'ALB
- [ ] Consulter les logs dans CloudWatch
- [ ] Deployer et valider

### Exercice 2 : Auto-scaling

- [ ] Lire le README.md de l'exercice 2
- [ ] Configurer l'Application Auto Scaling pour ECS
- [ ] Creer la politique target tracking (CPU 70%)
- [ ] Creer la politique step scaling (metrique custom)
- [ ] Configurer le scaling programme (scheduled)
- [ ] Tester le scale-out avec un outil de charge
- [ ] Verifier le scale-in apres reduction de la charge
- [ ] Consulter les metriques CloudWatch
- [ ] Deployer et valider

---

## Module 4 : Bases de donnees (Semaines 16-17)

### Theorie

- [ ] Lire le README.md du module 04-bases-de-donnees
- [ ] Comprendre les moteurs RDS (PostgreSQL, MySQL, Aurora)
- [ ] Comprendre Multi-AZ vs Read Replicas
- [ ] Comprendre les parameter groups et option groups
- [ ] Comprendre les backups et la restauration
- [ ] Comprendre Performance Insights
- [ ] Comprendre ElastiCache Redis vs Memcached
- [ ] Comprendre le cluster mode et la replication Redis

### Exercice 1 : RDS Multi-AZ

- [ ] Lire le README.md de l'exercice 1
- [ ] Creer le subnet group RDS (subnets isoles)
- [ ] Creer le parameter group personnalise
- [ ] Configurer le security group RDS
- [ ] Deployer l'instance RDS PostgreSQL Multi-AZ
- [ ] Activer le chiffrement at-rest (KMS)
- [ ] Configurer les backups automatiques
- [ ] Creer un snapshot manuel
- [ ] Tester la connexion depuis un bastion / ECS
- [ ] Tester le failover Multi-AZ
- [ ] Activer Performance Insights
- [ ] Deployer et valider

### Exercice 2 : ElastiCache Redis

- [ ] Lire le README.md de l'exercice 2
- [ ] Creer le subnet group ElastiCache
- [ ] Creer le parameter group Redis
- [ ] Configurer le security group
- [ ] Deployer le replication group Redis
- [ ] Configurer le chiffrement at-rest et in-transit
- [ ] Tester la connexion avec redis-cli
- [ ] Tester l'ecriture et la lecture
- [ ] Verifier la replication (lecture sur replica)
- [ ] Deployer et valider

---

## Module 5 : Haute disponibilite (Semaines 18-19)

### Theorie

- [ ] Lire le README.md du module 05-haute-disponibilite
- [ ] Comprendre les concepts RTO et RPO
- [ ] Comprendre les patterns HA Multi-AZ
- [ ] Comprendre les strategies DR
- [ ] Comprendre les health checks et failover
- [ ] Comprendre Route53 et le DNS failover

### Exercice 1 : Architecture HA

- [ ] Lire le README.md de l'exercice 1
- [ ] Deployer l'ALB multi-AZ
- [ ] Deployer le service ECS multi-AZ
- [ ] Deployer RDS multi-AZ
- [ ] Configurer les health checks a tous les niveaux
- [ ] Tester la panne d'une AZ (arreter les tasks dans une AZ)
- [ ] Verifier la continuite de service
- [ ] Mesurer le temps de failover
- [ ] Documenter les resultats
- [ ] Deployer et valider

### Exercice 2 : Disaster Recovery

- [ ] Lire le README.md de l'exercice 2
- [ ] Configurer la copie cross-region des snapshots RDS
- [ ] Configurer la replication cross-region S3
- [ ] Creer la hosted zone Route53
- [ ] Configurer la health check Route53
- [ ] Configurer le failover DNS
- [ ] Simuler une panne de la region primaire
- [ ] Verifier le basculement vers la region secondaire
- [ ] Documenter le RTO et RPO obtenus
- [ ] Deployer et valider

---

## Module 6 : Optimisation des couts (Semaine 19)

### Theorie

- [ ] Lire le README.md du module 06-cost-optimization
- [ ] Comprendre Cost Explorer et les dimensions d'analyse
- [ ] Comprendre les Reserved Instances et Savings Plans
- [ ] Comprendre les instances Spot
- [ ] Comprendre le right-sizing
- [ ] Comprendre les tags d'allocation des couts

### Exercice 1 : Analyse et optimisation

- [ ] Lire le README.md de l'exercice 1
- [ ] Configurer Cost Explorer
- [ ] Analyser les couts par service, region, tag
- [ ] Creer un budget mensuel avec alertes
- [ ] Analyser les recommandations de right-sizing
- [ ] Configurer l'extinction automatique des envs de dev
- [ ] Comparer les modeles de tarification
- [ ] Documenter les economies realisees
- [ ] Deployer et valider

---

## Projets

### Mini-projet : Application HA

- [ ] Lire le README.md du mini-projet
- [ ] Deployer le VPC complet
- [ ] Deployer l'ALB avec certificat ACM
- [ ] Deployer le service ECS Fargate
- [ ] Deployer RDS PostgreSQL
- [ ] Configurer l'auto-scaling
- [ ] Configurer CloudFront (CDN)
- [ ] Configurer Route53
- [ ] Configurer WAF (regles de base)
- [ ] Creer le dashboard CloudWatch
- [ ] Tester la haute disponibilite
- [ ] Documenter l'architecture

### Projet final : E-commerce AWS

- [ ] Lire le README.md du projet final
- [ ] Concevoir l'architecture complete
- [ ] Deployer le frontend (S3 + CloudFront)
- [ ] Deployer l'API (ECS Fargate)
- [ ] Deployer la base de donnees (RDS PostgreSQL)
- [ ] Deployer le cache (ElastiCache Redis)
- [ ] Configurer la file de messages (SQS)
- [ ] Configurer l'authentification (Cognito)
- [ ] Configurer le DNS (Route53 + ACM)
- [ ] Configurer le monitoring (CloudWatch)
- [ ] Deployer 100% avec Terraform
- [ ] Integrer avec GitHub Actions CI/CD
- [ ] Tester le deploiement complet
- [ ] Tester la haute disponibilite
- [ ] Optimiser les couts
- [ ] Rediger la documentation finale

---

## Recapitulatif

| Module | Statut | Date debut | Date fin |
|--------|--------|------------|----------|
| 01 - VPC Networking | Non commence | | |
| 02 - IAM Zero Trust | Non commence | | |
| 03 - ECS Fargate | Non commence | | |
| 04 - Bases de donnees | Non commence | | |
| 05 - Haute disponibilite | Non commence | | |
| 06 - Cost Optimization | Non commence | | |
| Mini-projet | Non commence | | |
| Projet final | Non commence | | |

**Progression globale** : 0 / 148 elements

**Date de debut de la phase** : ____/____/________

**Date de fin prevue** : ____/____/________

**Date de fin reelle** : ____/____/________
