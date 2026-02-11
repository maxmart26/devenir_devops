# Phase 3 - Terraform : Infrastructure as Code

## Vue d'ensemble

**Duree** : 7 semaines (Semaines 8 a 14)
**Objectif** : Maitriser Terraform pour provisionner, gerer et faire evoluer une infrastructure AWS de maniere reproductible, securisee et automatisee.

---

## Prerequis

Avant de commencer cette phase, vous devez avoir valide :

- **Phase 1 - Docker** : Conteneurisation d'applications, Docker Compose, registres d'images
- **Phase 2 - CI/CD** : GitHub Actions, pipelines, secrets, deploiement automatise
- **Connaissances AWS de base** : Compte AWS actif, AWS CLI configure, comprehension des services fondamentaux (EC2, S3, VPC, IAM)
- **Git** : Branches, pull requests, collaboration

### Outils a installer

```bash
# Terraform via tfenv (recommande pour gerer plusieurs versions)
brew install tfenv
tfenv install 1.7.0
tfenv use 1.7.0
terraform version

# AWS CLI
brew install awscli
aws configure
# Entrer : Access Key, Secret Key, Region (eu-west-3), Format (json)

# Outils complementaires
brew install tflint        # Linter Terraform
brew install checkov       # Scanner de securite
brew install tfsec         # Scanner de securite (alternatif)
pip install infracost      # Estimation des couts
brew install terraform-docs # Generation de documentation
```

---

## Structure du dossier

```
phase-3-terraform/
├── README.md                          # Ce fichier
├── PROGRESSION.md                     # Suivi de progression
├── CHEATSHEET.md                      # Aide-memoire Terraform
├── .gitignore                         # Fichiers a ignorer
│
├── 01-hcl-fondamentaux/               # Semaines 8-9
│   ├── README.md                      # Theorie HCL
│   ├── exercice-1-premier-deploy/     # Premier deploiement
│   ├── exercice-2-variables-outputs/  # Variables et outputs
│   └── exercice-3-data-sources-locals/# Data sources et locals
│
├── 02-state-management/               # Semaine 10
│   ├── README.md                      # Theorie du state
│   ├── exercice-1-bootstrap-backend/  # Backend S3/DynamoDB
│   └── exercice-2-state-operations/   # Operations sur le state
│
├── 03-modules/                        # Semaines 10-11
│   ├── README.md                      # Theorie des modules
│   ├── exercice-1-module-vpc/         # Module VPC
│   ├── exercice-2-module-ecs/         # Module ECS Fargate
│   └── exercice-3-module-rds/         # Module RDS
│
├── 04-multi-environnement/            # Semaine 12
│   ├── README.md                      # Theorie multi-env
│   ├── exercice-1-workspaces/         # Terraform workspaces
│   └── exercice-2-directory-structure/# Structure par repertoire
│
├── 05-tests-validation/               # Semaine 13
│   ├── README.md                      # Theorie tests et validation
│   ├── exercice-1-linting-validation/ # tflint, fmt, validate
│   └── exercice-2-security-scanning/  # checkov, tfsec
│
├── 06-terraform-cicd/                 # Semaine 13
│   ├── README.md                      # Theorie Terraform en CI/CD
│   └── exercice-1-pipeline-terraform/ # Pipeline GitHub Actions
│
├── mini-projet-infra-web/             # Semaine 14
│   └── README.md                      # Infra web complete
│
└── projet-plateforme-multi-env/       # Semaine 14
    └── README.md                      # Plateforme multi-env
```

---

## Calendrier de progression

| Semaine | Module | Contenu | Livrable |
|---------|--------|---------|----------|
| 8 | 01 - HCL Fondamentaux (1/2) | Syntaxe HCL, providers, ressources | Premier deploy S3 + DynamoDB |
| 9 | 01 - HCL Fondamentaux (2/2) | Variables, outputs, data sources, locals | Code refactorise avec variables |
| 10 | 02 - State + 03 - Modules (1/2) | State remote, backend S3, module VPC | Backend bootstrap + module VPC |
| 11 | 03 - Modules (2/2) | Modules ECS et RDS | Modules ECS + RDS fonctionnels |
| 12 | 04 - Multi-environnement | Workspaces et structure par repertoire | Infra dev/staging/prod |
| 13 | 05 - Tests + 06 - CI/CD | Linting, securite, pipeline Terraform | Pipeline CI/CD Terraform |
| 14 | Mini-projet + Projet final | Infra complete, plateforme multi-env | Plateforme de production |

---

## Criteres de validation

### Niveau 1 - Fondamentaux (Semaines 8-9)
- [ ] Deployer une ressource AWS via Terraform
- [ ] Utiliser des variables de differents types
- [ ] Exporter des outputs exploitables
- [ ] Utiliser des data sources et des locals

### Niveau 2 - Gestion du state (Semaine 10)
- [ ] Configurer un backend S3 avec verrouillage DynamoDB
- [ ] Importer une ressource existante dans le state
- [ ] Effectuer des operations sur le state (mv, rm)

### Niveau 3 - Modules (Semaines 10-11)
- [ ] Creer un module VPC reutilisable
- [ ] Creer un module ECS Fargate
- [ ] Creer un module RDS
- [ ] Composer des modules entre eux

### Niveau 4 - Multi-environnement (Semaine 12)
- [ ] Gerer plusieurs environnements avec workspaces
- [ ] Gerer plusieurs environnements avec structure de repertoires
- [ ] Comprendre les avantages et inconvenients de chaque approche

### Niveau 5 - Qualite et CI/CD (Semaine 13)
- [ ] Passer le linting (tflint) sans erreur
- [ ] Passer le scan de securite (checkov/tfsec) sans alerte critique
- [ ] Pipeline CI/CD Terraform fonctionnel

### Niveau 6 - Projet final (Semaine 14)
- [ ] Infrastructure web complete deployee
- [ ] Plateforme multi-environnement avec CI/CD

---

## Commandes Terraform essentielles

```bash
# Cycle de vie principal
terraform init          # Initialiser le projet (telecharger providers/modules)
terraform plan          # Previsualiser les changements
terraform apply         # Appliquer les changements
terraform destroy       # Detruire toute l'infrastructure

# Validation et formatage
terraform fmt           # Formater le code HCL
terraform fmt -check    # Verifier le formatage sans modifier
terraform validate      # Valider la syntaxe et la coherence

# State
terraform state list    # Lister les ressources dans le state
terraform state show    # Afficher les details d'une ressource
terraform state mv      # Deplacer une ressource dans le state
terraform state rm      # Retirer une ressource du state
terraform import        # Importer une ressource existante

# Workspaces
terraform workspace list    # Lister les workspaces
terraform workspace new     # Creer un workspace
terraform workspace select  # Changer de workspace

# Debug
terraform console       # Console interactive pour tester les expressions
terraform graph         # Generer un graphe de dependances (format DOT)
terraform output        # Afficher les outputs
TF_LOG=DEBUG terraform plan  # Mode debug verbose
```

---

## Regles d'or

1. **Ne jamais modifier le state manuellement** - Toujours utiliser les commandes `terraform state`
2. **Toujours executer `plan` avant `apply`** - Verifier chaque changement
3. **Versionner le code, jamais le state** - Le `.gitignore` est configure pour cela
4. **Utiliser des modules** - DRY (Don't Repeat Yourself)
5. **Verrouiller les versions** - Providers et modules doivent avoir des versions fixes
6. **Chiffrer le state** - Le state peut contenir des donnees sensibles
7. **Utiliser des variables pour tout ce qui change** - Jamais de valeurs en dur

---

## Ressources

- [Documentation officielle Terraform](https://developer.hashicorp.com/terraform/docs)
- [Terraform Registry](https://registry.terraform.io/) - Providers et modules
- [AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terraform Best Practices](https://www.terraform-best-practices.com/)
- [Learn Terraform (HashiCorp)](https://developer.hashicorp.com/terraform/tutorials)
