# Terraform - Aide-memoire complet

## Commandes principales

### Cycle de vie

```bash
# Initialiser un projet (telecharger providers et modules)
terraform init

# Re-initialiser en mettant a jour les providers
terraform init -upgrade

# Previsualiser les changements
terraform plan

# Sauvegarder le plan dans un fichier
terraform plan -out=tfplan

# Appliquer les changements (avec confirmation)
terraform apply

# Appliquer un plan sauvegarde (sans confirmation)
terraform apply tfplan

# Appliquer sans confirmation interactive
terraform apply -auto-approve

# Detruire toute l'infrastructure
terraform destroy

# Detruire sans confirmation
terraform destroy -auto-approve

# Cibler une ressource specifique
terraform plan -target=aws_s3_bucket.mon_bucket
terraform apply -target=aws_s3_bucket.mon_bucket
terraform destroy -target=aws_s3_bucket.mon_bucket
```

### Formatage et validation

```bash
# Formater le code HCL
terraform fmt

# Formater recursivement
terraform fmt -recursive

# Verifier le formatage sans modifier
terraform fmt -check

# Valider la syntaxe et la coherence
terraform validate
```

### State

```bash
# Lister toutes les ressources dans le state
terraform state list

# Afficher les details d'une ressource
terraform state show aws_s3_bucket.mon_bucket

# Deplacer/renommer une ressource dans le state
terraform state mv aws_s3_bucket.ancien_nom aws_s3_bucket.nouveau_nom

# Retirer une ressource du state (sans la detruire)
terraform state rm aws_s3_bucket.mon_bucket

# Importer une ressource existante dans le state
terraform import aws_s3_bucket.mon_bucket nom-du-bucket

# Telecharger le state (backend remote)
terraform state pull

# Envoyer un state (DANGEREUX - usage avance)
terraform state push
```

### Workspaces

```bash
# Lister les workspaces
terraform workspace list

# Creer un nouveau workspace
terraform workspace new dev

# Selectionner un workspace
terraform workspace select staging

# Afficher le workspace actuel
terraform workspace show

# Supprimer un workspace
terraform workspace delete dev
```

### Debug et introspection

```bash
# Console interactive pour tester les expressions
terraform console

# Generer un graphe de dependances
terraform graph | dot -Tpng > graph.png

# Afficher les outputs
terraform output
terraform output mon_output

# Afficher les outputs en JSON
terraform output -json

# Rafraichir le state depuis l'infrastructure reelle
terraform refresh

# Mode debug
TF_LOG=DEBUG terraform plan
TF_LOG=TRACE terraform apply 2>debug.log

# Afficher les providers utilises
terraform providers
```

---

## Template de module

### Structure de fichiers

```
modules/mon-module/
├── main.tf           # Ressources principales
├── variables.tf      # Variables d'entree
├── outputs.tf        # Valeurs de sortie
├── versions.tf       # Contraintes de versions
├── locals.tf         # Valeurs locales calculees
├── data.tf           # Data sources
└── README.md         # Documentation
```

### versions.tf

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
```

### variables.tf

```hcl
variable "project_name" {
  description = "Nom du projet"
  type        = string

  validation {
    condition     = length(var.project_name) > 0 && length(var.project_name) <= 32
    error_message = "Le nom du projet doit faire entre 1 et 32 caracteres."
  }
}

variable "environment" {
  description = "Environnement de deploiement"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "L'environnement doit etre dev, staging ou prod."
  }
}

variable "tags" {
  description = "Tags communs a appliquer aux ressources"
  type        = map(string)
  default     = {}
}
```

### outputs.tf

```hcl
output "resource_id" {
  description = "ID de la ressource creee"
  value       = aws_instance.main.id
}

output "resource_arn" {
  description = "ARN de la ressource creee"
  value       = aws_instance.main.arn
}

output "sensitive_value" {
  description = "Valeur sensible"
  value       = aws_db_instance.main.password
  sensitive   = true
}
```

### Appel du module

```hcl
module "mon_module" {
  source = "./modules/mon-module"

  project_name = "mon-projet"
  environment  = "dev"
  tags = {
    Team      = "devops"
    ManagedBy = "terraform"
  }
}

# Utiliser les outputs du module
output "instance_id" {
  value = module.mon_module.resource_id
}
```

---

## Configuration du backend

### Backend S3 avec verrouillage DynamoDB

```hcl
terraform {
  backend "s3" {
    bucket         = "mon-projet-terraform-state"
    key            = "envs/dev/terraform.tfstate"
    region         = "eu-west-3"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"

    # Optionnel : profil AWS
    # profile = "mon-profil"
  }
}
```

### Creation du backend (bootstrap)

```hcl
resource "aws_s3_bucket" "terraform_state" {
  bucket = "mon-projet-terraform-state"

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_dynamodb_table" "terraform_lock" {
  name         = "terraform-state-lock"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}
```

---

## Types de variables

### Types primitifs

```hcl
# String
variable "nom" {
  type    = string
  default = "mon-projet"
}

# Number
variable "port" {
  type    = number
  default = 8080
}

# Bool
variable "activer_monitoring" {
  type    = bool
  default = true
}
```

### Types complexes

```hcl
# Liste (tous les elements du meme type)
variable "availability_zones" {
  type    = list(string)
  default = ["eu-west-3a", "eu-west-3b", "eu-west-3c"]
}

# Set (liste sans doublons, non ordonnee)
variable "allowed_ips" {
  type    = set(string)
  default = ["10.0.0.1", "10.0.0.2"]
}

# Map (cle-valeur)
variable "instance_types" {
  type = map(string)
  default = {
    dev     = "t3.micro"
    staging = "t3.small"
    prod    = "t3.medium"
  }
}

# Object (structure avec types differents)
variable "database_config" {
  type = object({
    engine         = string
    engine_version = string
    instance_class = string
    allocated_storage = number
    multi_az       = bool
    backup_retention = number
  })
  default = {
    engine            = "postgres"
    engine_version    = "15.4"
    instance_class    = "db.t3.micro"
    allocated_storage = 20
    multi_az          = false
    backup_retention  = 7
  }
}

# Tuple (liste avec types differents par position)
variable "cidr_config" {
  type    = tuple([string, number])
  default = ["10.0.0.0", 16]
}

# Optional avec default (Terraform 1.3+)
variable "config" {
  type = object({
    name    = string
    enabled = optional(bool, true)
    tags    = optional(map(string), {})
  })
}
```

---

## Lifecycle des ressources

```hcl
resource "aws_instance" "serveur" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  lifecycle {
    # Empecher la destruction accidentelle
    prevent_destroy = true

    # Creer la nouvelle ressource avant de detruire l'ancienne
    create_before_destroy = true

    # Ignorer les changements sur certains attributs
    ignore_changes = [
      tags["LastModified"],
      ami,
    ]

    # Precondition (Terraform 1.2+)
    precondition {
      condition     = var.environment == "prod" ? var.instance_type != "t3.micro" : true
      error_message = "Les instances de production ne peuvent pas etre t3.micro."
    }

    # Postcondition (Terraform 1.2+)
    postcondition {
      condition     = self.public_ip != ""
      error_message = "L'instance doit avoir une IP publique."
    }

    # Remplacement force quand une valeur change
    replace_triggered_by = [
      aws_security_group.main.id,
    ]
  }
}
```

---

## Expressions courantes

### Conditionnelles

```hcl
# Ternaire
instance_type = var.environment == "prod" ? "t3.large" : "t3.micro"

# Count conditionnel (0 ou 1)
count = var.create_resource ? 1 : 0

# for_each conditionnel
for_each = var.enable_feature ? toset(["enabled"]) : toset([])
```

### Boucles

```hcl
# count
resource "aws_subnet" "public" {
  count             = length(var.availability_zones)
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index)
  availability_zone = var.availability_zones[count.index]
}

# for_each avec map
resource "aws_iam_user" "users" {
  for_each = toset(var.user_names)
  name     = each.value
}

# for_each avec map complexe
resource "aws_security_group_rule" "rules" {
  for_each = {
    http  = { port = 80, cidr = "0.0.0.0/0" }
    https = { port = 443, cidr = "0.0.0.0/0" }
    ssh   = { port = 22, cidr = "10.0.0.0/8" }
  }

  type              = "ingress"
  from_port         = each.value.port
  to_port           = each.value.port
  protocol          = "tcp"
  cidr_blocks       = [each.value.cidr]
  security_group_id = aws_security_group.main.id
}

# Expression for (transformation de liste)
output "upper_names" {
  value = [for name in var.names : upper(name)]
}

# Expression for (transformation en map)
output "name_map" {
  value = { for name in var.names : name => upper(name) }
}

# Expression for avec filtre
output "prod_instances" {
  value = [for i in aws_instance.servers : i.id if i.tags["Environment"] == "prod"]
}
```

### Operateur splat

```hcl
# Equivalent de [for o in aws_instance.servers : o.id]
output "instance_ids" {
  value = aws_instance.servers[*].id
}
```

### Blocs dynamiques

```hcl
resource "aws_security_group" "main" {
  name   = "dynamic-sg"
  vpc_id = aws_vpc.main.id

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
      description = ingress.value.description
    }
  }
}
```

---

## Fonctions utiles

```hcl
# Strings
upper("hello")                    # "HELLO"
lower("HELLO")                    # "hello"
replace("hello world", " ", "-")  # "hello-world"
format("Hello, %s!", "World")     # "Hello, World!"
trimspace("  hello  ")            # "hello"
join("-", ["a", "b", "c"])        # "a-b-c"
split(",", "a,b,c")              # ["a", "b", "c"]

# Listes
length(["a", "b", "c"])          # 3
element(["a", "b", "c"], 1)      # "b"
concat(["a"], ["b"], ["c"])      # ["a", "b", "c"]
flatten([["a", "b"], ["c"]])     # ["a", "b", "c"]
distinct(["a", "b", "a"])        # ["a", "b"]
sort(["c", "a", "b"])            # ["a", "b", "c"]
contains(["a", "b"], "a")        # true
slice(["a", "b", "c", "d"], 1, 3) # ["b", "c"]

# Maps
lookup({a = 1, b = 2}, "a", 0)  # 1
merge({a = 1}, {b = 2})         # {a = 1, b = 2}
keys({a = 1, b = 2})            # ["a", "b"]
values({a = 1, b = 2})          # [1, 2]
zipmap(["a", "b"], [1, 2])      # {a = 1, b = 2}

# Reseau
cidrsubnet("10.0.0.0/16", 8, 1)  # "10.0.1.0/24"
cidrhost("10.0.1.0/24", 5)       # "10.0.1.5"

# Fichiers
file("${path.module}/script.sh")         # Contenu du fichier
fileexists("${path.module}/script.sh")   # true/false
templatefile("${path.module}/tpl.tftpl", { name = "test" })
base64encode("hello")                    # Encode en base64
base64decode("aGVsbG8=")                # Decode du base64
jsonencode({a = 1})                      # "{\"a\":1}"
jsondecode("{\"a\":1}")                  # {a = 1}
yamlencode({a = 1})                      # Encode en YAML

# Types
tostring(42)       # "42"
tonumber("42")     # 42
tobool("true")     # true
tolist(toset(["a"])) # ["a"]
toset(["a", "a"]) # ["a"]
tomap({a = 1})     # {a = 1}

# Dates
timestamp()         # "2024-01-15T10:30:00Z"
formatdate("YYYY-MM-DD", timestamp()) # "2024-01-15"

# Hash/Crypto
md5("hello")       # Hash MD5
sha256("hello")    # Hash SHA256
uuid()             # UUID aleatoire
```

---

## Patterns courants

### Tags communs

```hcl
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Team        = var.team
    CostCenter  = var.cost_center
    CreatedAt   = timestamp()
  }
}

resource "aws_instance" "main" {
  # ...
  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-web"
    Role = "web-server"
  })
}
```

### Convention de nommage

```hcl
locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "aws_s3_bucket" "main" {
  bucket = "${local.name_prefix}-data-${data.aws_caller_identity.current.account_id}"
}
```

### Deploiement conditionnel

```hcl
variable "enable_monitoring" {
  type    = bool
  default = false
}

resource "aws_cloudwatch_metric_alarm" "cpu" {
  count = var.enable_monitoring ? 1 : 0

  alarm_name = "${local.name_prefix}-cpu-alarm"
  # ...
}

# Reference conditionnelle
output "alarm_arn" {
  value = var.enable_monitoring ? aws_cloudwatch_metric_alarm.cpu[0].arn : null
}
```

### Lecture de fichiers de configuration

```hcl
# Charger un fichier JSON
locals {
  config = jsondecode(file("${path.module}/config.json"))
}

# Charger un fichier YAML
locals {
  config = yamldecode(file("${path.module}/config.yaml"))
}

# Template avec variables
resource "aws_instance" "main" {
  user_data = templatefile("${path.module}/user-data.tftpl", {
    hostname    = "web-server-01"
    environment = var.environment
    packages    = ["nginx", "htop", "curl"]
  })
}
```

### Dependances explicites

```hcl
resource "aws_instance" "web" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  # Dependance explicite (quand Terraform ne peut pas la deduire)
  depends_on = [
    aws_iam_role_policy_attachment.web_policy,
    aws_security_group.web,
  ]
}
```

### Provisioners (utiliser en dernier recours)

```hcl
resource "aws_instance" "web" {
  ami           = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  # Executer une commande locale apres creation
  provisioner "local-exec" {
    command = "echo ${self.private_ip} >> inventory.txt"
  }

  # Executer une commande sur la ressource distante
  provisioner "remote-exec" {
    inline = [
      "sudo yum update -y",
      "sudo yum install -y nginx",
      "sudo systemctl start nginx",
    ]

    connection {
      type        = "ssh"
      user        = "ec2-user"
      private_key = file("~/.ssh/id_rsa")
      host        = self.public_ip
    }
  }

  # Executer lors de la destruction
  provisioner "local-exec" {
    when    = destroy
    command = "echo 'Instance ${self.id} detruite' >> destruction.log"
  }
}
```

---

## Astuces de debugging

```bash
# Tester une expression dans la console
$ terraform console
> cidrsubnet("10.0.0.0/16", 8, 1)
"10.0.1.0/24"
> length(["a", "b", "c"])
3
> var.environment == "prod" ? "t3.large" : "t3.micro"
"t3.micro"

# Voir le graphe de dependances
terraform graph | dot -Tsvg > graph.svg

# Verifier les providers
terraform providers lock -platform=linux_amd64 -platform=darwin_amd64

# Forcer le remplacement d'une ressource
terraform apply -replace=aws_instance.web

# Voir uniquement les changements sur une ressource
terraform plan -target=aws_instance.web
```
