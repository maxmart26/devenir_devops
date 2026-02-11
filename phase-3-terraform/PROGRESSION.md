# Phase 3 - Terraform : Suivi de progression

## Instructions

Cochez chaque element au fur et a mesure de votre avancement.
Chaque module contient un checkpoint de connaissances a valider avant de passer au suivant.

---

## Module 01 - HCL Fondamentaux (Semaines 8-9)

### Theorie
- [ ] Comprendre la syntaxe HCL (blocs, arguments, attributs)
- [ ] Comprendre le concept de provider et sa configuration
- [ ] Connaitre les types de variables (string, number, bool, list, map, object)
- [ ] Comprendre la difference entre variables, locals et outputs
- [ ] Comprendre les data sources et leur utilite
- [ ] Connaitre les expressions HCL (conditionnelles, boucles for, splat)
- [ ] Comprendre les blocs dynamiques et les regles de lifecycle

### Exercice 1 - Premier deploiement
- [ ] Terraform installe et configure
- [ ] AWS CLI configure avec les credentials
- [ ] Provider AWS configure dans le code
- [ ] Bucket S3 deploye via Terraform
- [ ] Table DynamoDB deployee via Terraform
- [ ] `terraform plan` execute sans erreur
- [ ] `terraform apply` execute avec succes
- [ ] `terraform destroy` execute pour nettoyer

### Exercice 2 - Variables et outputs
- [ ] Variables de type string definies
- [ ] Variables de type number definies
- [ ] Variables de type bool definies
- [ ] Variables de type list definies
- [ ] Variables de type map definies
- [ ] Variables de type object definies
- [ ] Fichier terraform.tfvars cree
- [ ] Locals utilises pour les valeurs calculees
- [ ] Outputs definis et exploitables
- [ ] Valeurs par defaut et validation de variables

### Exercice 3 - Data sources et locals
- [ ] Data source aws_ami utilise
- [ ] Data source aws_availability_zones utilise
- [ ] Locals avec expressions conditionnelles
- [ ] Boucles for dans les locals
- [ ] Blocs dynamiques implementes
- [ ] Code fonctionnel et teste

### Checkpoint de connaissances - Module 01
Repondez a ces questions pour valider votre comprehension :
- [ ] Quelle est la difference entre `variable` et `local` ?
- [ ] Comment passer des variables a Terraform ? (au moins 3 methodes)
- [ ] Que fait `terraform plan` exactement ?
- [ ] Quelle est la difference entre un `resource` et un `data` ?
- [ ] Comment fonctionne l'operateur splat `[*]` ?
- [ ] A quoi servent les regles `lifecycle` ?

---

## Module 02 - State Management (Semaine 10)

### Theorie
- [ ] Comprendre le role du fichier state
- [ ] Comprendre la difference entre state local et remote
- [ ] Comprendre le verrouillage du state (locking)
- [ ] Connaitre les risques lies au state (donnees sensibles)
- [ ] Comprendre la detection de drift

### Exercice 1 - Bootstrap du backend
- [ ] Bucket S3 cree pour le state
- [ ] Table DynamoDB creee pour le verrouillage
- [ ] Backend S3 configure dans le code
- [ ] Migration local vers remote effectuee (`terraform init -migrate-state`)
- [ ] Verification que le state est bien dans S3
- [ ] Verification que le verrouillage fonctionne

### Exercice 2 - Operations sur le state
- [ ] `terraform import` d'un bucket S3 existant
- [ ] `terraform state list` pour lister les ressources
- [ ] `terraform state show` pour inspecter une ressource
- [ ] `terraform state mv` pour renommer une ressource
- [ ] `terraform state rm` pour retirer une ressource
- [ ] Comprendre l'impact de chaque operation

### Checkpoint de connaissances - Module 02
- [ ] Pourquoi ne faut-il jamais modifier le state manuellement ?
- [ ] Quel est le probleme "chicken-and-egg" du backend Terraform ?
- [ ] Comment fonctionne le verrouillage avec DynamoDB ?
- [ ] Que se passe-t-il si on fait `terraform state rm` sur une ressource ?
- [ ] Comment detecter un drift entre le state et l'infrastructure reelle ?

---

## Module 03 - Modules (Semaines 10-11)

### Theorie
- [ ] Comprendre la structure d'un module (main.tf, variables.tf, outputs.tf)
- [ ] Comprendre les sources de modules (local, GitHub, Registry)
- [ ] Comprendre le versioning des modules
- [ ] Connaitre les bonnes pratiques de creation de modules

### Exercice 1 - Module VPC
- [ ] Module cree avec la structure standard
- [ ] VPC avec CIDR configurable
- [ ] 3 subnets publics crees
- [ ] 3 subnets prives crees
- [ ] NAT Gateway configure
- [ ] Tables de routage configurees
- [ ] VPC Flow Logs actives
- [ ] Variables d'entree documentees
- [ ] Outputs exploitables (vpc_id, subnet_ids, etc.)
- [ ] Module appele depuis la racine avec succes

### Exercice 2 - Module ECS
- [ ] Cluster ECS Fargate cree
- [ ] Task definition parametrable
- [ ] Service ECS configure
- [ ] Application Load Balancer integre
- [ ] Security groups configures
- [ ] Roles IAM crees
- [ ] CloudWatch Logs configure
- [ ] Module fonctionnel et teste

### Exercice 3 - Module RDS
- [ ] Instance RDS creee
- [ ] Subnet group configure
- [ ] Parameter group configure
- [ ] Security group configure
- [ ] Configuration de backup
- [ ] Option Multi-AZ
- [ ] Module fonctionnel et teste

### Checkpoint de connaissances - Module 03
- [ ] Quelle est la difference entre un module racine et un module enfant ?
- [ ] Comment passer des outputs d'un module a un autre ?
- [ ] Pourquoi versionner les modules ?
- [ ] Comment gerer les dependances entre modules ?
- [ ] Quels sont les fichiers obligatoires dans un module ?

---

## Module 04 - Multi-environnement (Semaine 12)

### Theorie
- [ ] Comprendre l'approche par workspaces
- [ ] Comprendre l'approche par repertoires
- [ ] Connaitre les avantages et inconvenients de chaque approche
- [ ] Savoir choisir la bonne approche selon le contexte

### Exercice 1 - Workspaces
- [ ] Workspace dev cree
- [ ] Workspace staging cree
- [ ] Workspace prod cree
- [ ] Conditionnels bases sur `terraform.workspace`
- [ ] Tailles d'instances differentes par environnement
- [ ] Tags differents par environnement
- [ ] Test de deploiement sur chaque workspace

### Exercice 2 - Structure par repertoire
- [ ] Repertoire environments/dev cree
- [ ] Repertoire environments/staging cree
- [ ] Repertoire environments/prod cree
- [ ] Modules partages entre environnements
- [ ] Backend separe par environnement
- [ ] Variables specifiques par environnement
- [ ] Test de deploiement sur chaque environnement

### Checkpoint de connaissances - Module 04
- [ ] Quand utiliser les workspaces vs la structure par repertoire ?
- [ ] Comment isoler les states entre environnements ?
- [ ] Comment partager des modules entre environnements ?
- [ ] Quels sont les risques d'un `terraform apply` sur le mauvais environnement ?

---

## Module 05 - Tests et validation (Semaine 13)

### Theorie
- [ ] Comprendre le role de `terraform fmt`
- [ ] Comprendre le role de `terraform validate`
- [ ] Comprendre tflint et ses plugins
- [ ] Comprendre checkov et ses politiques
- [ ] Comprendre tfsec et ses regles
- [ ] Comprendre infracost pour l'estimation des couts

### Exercice 1 - Linting et validation
- [ ] tflint installe et configure avec plugin AWS
- [ ] `terraform fmt -check` passe sans erreur
- [ ] `terraform validate` passe sans erreur
- [ ] tflint passe sans erreur
- [ ] Toutes les erreurs identifiees et corrigees

### Exercice 2 - Scan de securite
- [ ] checkov installe et execute
- [ ] tfsec installe et execute
- [ ] Resultats interpretes et comprends
- [ ] Problemes de securite corriges
- [ ] Exemptions ajoutees pour les faux positifs
- [ ] Rapport de securite propre

### Checkpoint de connaissances - Module 05
- [ ] Quelle est la difference entre `validate` et `tflint` ?
- [ ] Quels types de problemes detecte checkov ?
- [ ] Comment exempter un faux positif dans checkov ?
- [ ] Pourquoi integrer ces outils dans le CI/CD ?

---

## Module 06 - Terraform CI/CD (Semaine 13)

### Theorie
- [ ] Comprendre le workflow Terraform en CI/CD
- [ ] Comprendre le plan sur PR et apply sur merge
- [ ] Comprendre le verrouillage du state en CI/CD
- [ ] Comprendre la gestion de la concurrence

### Exercice 1 - Pipeline Terraform
- [ ] Workflow GitHub Actions cree
- [ ] Etape `terraform fmt` integree
- [ ] Etape `terraform validate` integree
- [ ] Etape tflint integree
- [ ] Etape checkov integree
- [ ] `terraform plan` sur pull request
- [ ] Commentaire du plan sur la PR
- [ ] `terraform apply` sur merge vers main
- [ ] Pipeline fonctionnel de bout en bout

### Checkpoint de connaissances - Module 06
- [ ] Pourquoi faire le plan sur la PR et l'apply sur le merge ?
- [ ] Comment empecher deux apply simultanees ?
- [ ] Comment securiser les credentials AWS dans le pipeline ?
- [ ] Que faire si le plan et l'apply sont differents ?

---

## Mini-projet - Infrastructure Web (Semaine 14)

- [ ] Architecture definie et diagrammee
- [ ] Module VPC deploye
- [ ] Module ECS deploye avec application
- [ ] Module RDS deploye
- [ ] ALB configure avec HTTPS
- [ ] S3 + CloudFront pour les assets statiques
- [ ] Route53 pour le DNS
- [ ] Tous les modules connectes entre eux
- [ ] Infrastructure fonctionnelle de bout en bout
- [ ] Documentation generee avec terraform-docs

---

## Projet final - Plateforme Multi-environnement (Semaine 14)

- [ ] Structure multi-environnement choisie et implementee
- [ ] Environnement dev deploye
- [ ] Environnement staging deploye
- [ ] Environnement prod deploye
- [ ] Pipeline CI/CD Terraform fonctionnel
- [ ] Scan de securite integre au pipeline
- [ ] Estimation des couts avec infracost
- [ ] Documentation auto-generee avec terraform-docs
- [ ] Code propre, formate et lint
- [ ] Presentation et demonstration effectuee

---

## Resume de progression

| Module | Statut | Date debut | Date fin |
|--------|--------|------------|----------|
| 01 - HCL Fondamentaux | Non commence | | |
| 02 - State Management | Non commence | | |
| 03 - Modules | Non commence | | |
| 04 - Multi-environnement | Non commence | | |
| 05 - Tests et validation | Non commence | | |
| 06 - Terraform CI/CD | Non commence | | |
| Mini-projet | Non commence | | |
| Projet final | Non commence | | |

**Progression globale** : 0 / 8 modules completes
