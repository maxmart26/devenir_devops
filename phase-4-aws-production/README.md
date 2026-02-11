# Phase 4 - AWS Production

## Vue d'ensemble

Cette phase couvre la maitrise des services AWS au niveau production. Vous apprendrez
a concevoir, deployer et operer des architectures cloud robustes, securisees et
hautement disponibles en utilisant les meilleures pratiques de l'industrie.

**Duree** : 9 semaines (semaines 12 a 20)

**Prerequis obligatoires** :
- Phase 2 validee : CI/CD avec GitHub Actions
- Phase 3 validee : Terraform (HCL, modules, state management)
- Compte AWS avec acces administrateur (ou sandbox AWS)
- AWS CLI v2 installe et configure
- Terraform >= 1.5 installe
- Connaissances de base en reseaux (TCP/IP, DNS, HTTP/HTTPS)

**Objectif principal** : Maitriser les services AWS au niveau production et etre capable
de deployer une architecture complete, securisee, hautement disponible et optimisee
en couts.

---

## Structure du dossier

```
phase-4-aws-production/
|
|-- README.md                          # Ce fichier
|-- PROGRESSION.md                     # Suivi de progression avec checkboxes
|-- CHEATSHEET.md                      # Aide-memoire AWS CLI et patterns
|
|-- 01-vpc-networking-avance/          # Semaines 12-13
|   |-- README.md                      # Theorie VPC avancee
|   |-- exercice-1-vpc-production/     # VPC production multi-AZ
|   |-- exercice-2-vpc-endpoints/      # VPC Endpoints (Gateway + Interface)
|
|-- 02-iam-zero-trust/                 # Semaines 13-14
|   |-- README.md                      # Theorie IAM avancee
|   |-- exercice-1-policies-avancees/  # Policies least-privilege
|   |-- exercice-2-permission-boundaries/  # Permission boundaries
|   |-- exercice-3-cross-account/      # Cross-account access
|
|-- 03-compute-ecs-fargate/            # Semaines 15-16
|   |-- README.md                      # Theorie ECS/Fargate
|   |-- exercice-1-ecs-service-complet/  # Service ECS complet
|   |-- exercice-2-auto-scaling/       # Auto-scaling ECS
|
|-- 04-bases-de-donnees/               # Semaines 16-17
|   |-- README.md                      # Theorie RDS + ElastiCache
|   |-- exercice-1-rds-multi-az/       # RDS PostgreSQL multi-AZ
|   |-- exercice-2-elasticache-redis/  # ElastiCache Redis
|
|-- 05-haute-disponibilite/            # Semaines 18-19
|   |-- README.md                      # Theorie HA et DR
|   |-- exercice-1-architecture-ha/    # Architecture HA complete
|   |-- exercice-2-disaster-recovery/  # Disaster Recovery
|
|-- 06-cost-optimization/              # Semaine 19
|   |-- README.md                      # Theorie optimisation des couts
|   |-- exercice-1-analyse-optimisation/  # Analyse et optimisation
|
|-- mini-projet-app-ha/               # Semaine 19-20
|   |-- README.md                      # Application HA complete
|
|-- projet-ecommerce-aws/             # Semaine 20+
    |-- README.md                      # Projet final e-commerce
```

---

## Timeline de progression

### Semaines 12-13 : Reseaux avances (VPC)

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J2 | Theorie VPC, subnets, route tables | 4h |
| J3-J4 | Exercice 1 : VPC production multi-AZ | 6h |
| J5 | Theorie VPC Endpoints, Flow Logs | 2h |
| J6-J7 | Exercice 2 : VPC Endpoints | 4h |
| J8 | Revision et tests de connectivite | 2h |

### Semaines 13-14 : IAM Zero Trust

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J2 | Theorie IAM avancee, policy evaluation | 4h |
| J3-J4 | Exercice 1 : Policies avancees | 4h |
| J5-J6 | Exercice 2 : Permission boundaries | 4h |
| J7-J8 | Exercice 3 : Cross-account | 4h |
| J9 | Revision, Access Analyzer | 2h |

### Semaines 15-16 : Compute (ECS Fargate)

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J2 | Theorie ECS, Fargate, task definitions | 4h |
| J3-J5 | Exercice 1 : Service ECS complet | 8h |
| J6-J7 | Theorie auto-scaling | 2h |
| J8-J9 | Exercice 2 : Auto-scaling ECS | 6h |

### Semaines 16-17 : Bases de donnees

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J2 | Theorie RDS, ElastiCache | 4h |
| J3-J5 | Exercice 1 : RDS multi-AZ | 6h |
| J6-J8 | Exercice 2 : ElastiCache Redis | 6h |

### Semaines 18-19 : Haute disponibilite

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J2 | Theorie HA, DR, RTO/RPO | 4h |
| J3-J5 | Exercice 1 : Architecture HA complete | 8h |
| J6-J8 | Exercice 2 : Disaster Recovery | 6h |

### Semaine 19 : Optimisation des couts

| Jour | Activite | Duree |
|------|----------|-------|
| J1 | Theorie Cost Optimization | 2h |
| J2-J3 | Exercice : Analyse et optimisation | 4h |

### Semaines 19-20 : Projets

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J3 | Mini-projet : Application HA | 8h |
| J4-J8 | Projet final : E-commerce AWS | 16h |

---

## Criteres de validation

### Module 1 - VPC Networking

- [ ] VPC deploye avec 9 subnets (3 publics, 3 prives, 3 isoles) sur 3 AZ
- [ ] NAT Gateway fonctionnel avec route tables correctes
- [ ] VPC Flow Logs actives et consultables dans CloudWatch
- [ ] VPC Endpoints S3 et ECR configures
- [ ] Trafic prive verifie (pas de passage par Internet)

### Module 2 - IAM Zero Trust

- [ ] Policies IAM respectant le principe de moindre privilege
- [ ] Conditions IAM (region, IP, tags) fonctionnelles
- [ ] Permission boundary empechant l'escalade de privileges
- [ ] Cross-account role assumption fonctionnel
- [ ] Access Analyzer sans findings critiques

### Module 3 - ECS Fargate

- [ ] Service ECS Fargate fonctionnel derriere un ALB
- [ ] Health checks configures et operationnels
- [ ] Logs centralises dans CloudWatch
- [ ] Auto-scaling (target tracking + step scaling) valide
- [ ] Deploiement blue/green ou rolling update fonctionnel

### Module 4 - Bases de donnees

- [ ] RDS PostgreSQL multi-AZ deploye et accessible depuis ECS
- [ ] Backups automatiques et snapshot manuels configures
- [ ] Chiffrement at-rest et in-transit actifs
- [ ] ElastiCache Redis deploye avec replication
- [ ] Connexion applicative a Redis verifiee

### Module 5 - Haute disponibilite

- [ ] Architecture HA testee avec simulation de panne AZ
- [ ] Failover RDS teste (temps < 2 minutes)
- [ ] DR cross-region configure (snapshots, replication S3)
- [ ] Route53 failover policy fonctionnel
- [ ] RTO et RPO documentes et verifies

### Module 6 - Optimisation des couts

- [ ] Dashboard Cost Explorer configure
- [ ] Budgets et alertes en place
- [ ] Recommandations de right-sizing analysees
- [ ] Extinction automatique des environnements de dev

---

## Commandes AWS CLI essentielles

### Configuration initiale

```bash
# Configurer le profil AWS
aws configure --profile production
aws configure --profile staging

# Verifier l'identite
aws sts get-caller-identity --profile production

# Lister les regions disponibles
aws ec2 describe-regions --output table
```

### VPC et Reseaux

```bash
# Lister les VPC
aws ec2 describe-vpcs --output table

# Lister les subnets avec filtres
aws ec2 describe-subnets \
  --filters "Name=vpc-id,Values=vpc-xxxxx" \
  --query 'Subnets[*].[SubnetId,CidrBlock,AvailabilityZone,Tags[?Key==`Name`].Value|[0]]' \
  --output table

# Verifier les route tables
aws ec2 describe-route-tables \
  --filters "Name=vpc-id,Values=vpc-xxxxx" \
  --output table

# Consulter les Flow Logs
aws logs filter-log-events \
  --log-group-name /vpc/flow-logs \
  --start-time $(date -d '1 hour ago' +%s000) \
  --output text
```

### IAM

```bash
# Lister les roles
aws iam list-roles --query 'Roles[*].[RoleName,Arn]' --output table

# Simuler une policy
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::123456789012:role/MonRole \
  --action-names s3:GetObject \
  --resource-arns arn:aws:s3:::mon-bucket/*

# Analyser les acces
aws accessanalyzer list-findings \
  --analyzer-arn arn:aws:access-analyzer:eu-west-1:123456789012:analyzer/mon-analyzer
```

### ECS

```bash
# Lister les clusters
aws ecs list-clusters

# Decrire un service
aws ecs describe-services \
  --cluster mon-cluster \
  --services mon-service

# Forcer un nouveau deploiement
aws ecs update-service \
  --cluster mon-cluster \
  --service mon-service \
  --force-new-deployment

# Consulter les logs d'un container
aws logs get-log-events \
  --log-group-name /ecs/mon-service \
  --log-stream-name ecs/mon-container/xxxxx
```

### RDS

```bash
# Lister les instances RDS
aws rds describe-db-instances \
  --query 'DBInstances[*].[DBInstanceIdentifier,Engine,DBInstanceStatus,MultiAZ]' \
  --output table

# Creer un snapshot
aws rds create-db-snapshot \
  --db-instance-identifier ma-base \
  --db-snapshot-identifier snapshot-manuel-$(date +%Y%m%d)

# Verifier les backups automatiques
aws rds describe-db-instance-automated-backups \
  --db-instance-identifier ma-base
```

### Couts

```bash
# Cout du mois en cours
aws ce get-cost-and-usage \
  --time-period Start=$(date +%Y-%m-01),End=$(date +%Y-%m-%d) \
  --granularity MONTHLY \
  --metrics BlendedCost \
  --output table

# Cout par service
aws ce get-cost-and-usage \
  --time-period Start=$(date +%Y-%m-01),End=$(date +%Y-%m-%d) \
  --granularity MONTHLY \
  --metrics BlendedCost \
  --group-by Type=DIMENSION,Key=SERVICE \
  --output table
```

---

## Conventions du projet

### Nommage des ressources

```
{projet}-{environnement}-{service}-{composant}
Exemple : ecommerce-prod-vpc-public-subnet-1a
```

### Tags obligatoires

```hcl
locals {
  common_tags = {
    Project     = "phase-4-aws-production"
    Environment = var.environment
    ManagedBy   = "terraform"
    Owner       = "devops-team"
    CostCenter  = "training"
  }
}
```

### Structure Terraform par exercice

```
exercice-X/
|-- main.tf          # Ressources principales
|-- variables.tf     # Variables d'entree
|-- outputs.tf       # Valeurs de sortie
|-- providers.tf     # Configuration des providers
|-- terraform.tfvars.example  # Exemple de variables
|-- data.tf          # Data sources
|-- locals.tf        # Variables locales
```

---

## Ressources complementaires

- [AWS Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/framework/)
- [AWS Architecture Center](https://aws.amazon.com/architecture/)
- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Pricing Calculator](https://calculator.aws/)
- [AWS re:Post](https://repost.aws/)
