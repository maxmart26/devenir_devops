# Phase 4 - AWS Production - Cheatsheet

Aide-memoire complet des commandes AWS CLI, patterns d'architecture et templates
de configuration utilises dans cette phase.

---

## Table des matieres

1. [AWS CLI - Configuration](#aws-cli---configuration)
2. [VPC et Networking](#vpc-et-networking)
3. [IAM](#iam)
4. [ECS Fargate](#ecs-fargate)
5. [RDS](#rds)
6. [ElastiCache](#elasticache)
7. [Route53](#route53)
8. [CloudWatch](#cloudwatch)
9. [S3](#s3)
10. [Couts et facturation](#couts-et-facturation)
11. [Patterns d'architecture](#patterns-darchitecture)
12. [Templates Terraform](#templates-terraform)

---

## AWS CLI - Configuration

### Profils et credentials

```bash
# Configurer un profil nomme
aws configure --profile prod
# AWS Access Key ID: AKIA...
# AWS Secret Access Key: ...
# Default region name: eu-west-1
# Default output format: json

# Utiliser un profil
export AWS_PROFILE=prod

# Verifier l'identite courante
aws sts get-caller-identity

# Assumer un role cross-account
aws sts assume-role \
  --role-arn arn:aws:iam::TARGET_ACCOUNT:role/MonRole \
  --role-session-name ma-session \
  --duration-seconds 3600

# Configuration du profil avec assume-role (~/.aws/config)
# [profile target-account]
# role_arn = arn:aws:iam::TARGET_ACCOUNT:role/MonRole
# source_profile = prod
# region = eu-west-1
```

### Options globales utiles

```bash
# Format de sortie
--output table    # Tableau lisible
--output json     # JSON (defaut)
--output text     # Texte brut (pour scripts)
--output yaml     # YAML

# Filtrage avec --query (JMESPath)
--query 'Reservations[*].Instances[*].[InstanceId,State.Name]'

# Filtrage avec --filter
--filters "Name=tag:Environment,Values=production"

# Pagination
--max-items 100
--page-size 50

# Region specifique
--region eu-west-1
```

---

## VPC et Networking

### Operations VPC

```bash
# Creer un VPC
aws ec2 create-vpc --cidr-block 10.0.0.0/16 \
  --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=prod-vpc}]'

# Activer le DNS hostname
aws ec2 modify-vpc-attribute --vpc-id vpc-xxx --enable-dns-hostnames

# Lister les VPC
aws ec2 describe-vpcs \
  --query 'Vpcs[*].[VpcId,CidrBlock,Tags[?Key==`Name`].Value|[0]]' \
  --output table

# Supprimer un VPC (attention : supprimer d'abord toutes les dependances)
aws ec2 delete-vpc --vpc-id vpc-xxx
```

### Subnets

```bash
# Creer un subnet
aws ec2 create-subnet \
  --vpc-id vpc-xxx \
  --cidr-block 10.0.1.0/24 \
  --availability-zone eu-west-1a \
  --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=public-1a}]'

# Lister les subnets d'un VPC
aws ec2 describe-subnets \
  --filters "Name=vpc-id,Values=vpc-xxx" \
  --query 'Subnets[*].[SubnetId,CidrBlock,AvailabilityZone,MapPublicIpOnLaunch]' \
  --output table

# Activer l'attribution automatique d'IP publiques
aws ec2 modify-subnet-attribute \
  --subnet-id subnet-xxx \
  --map-public-ip-on-launch
```

### Internet Gateway et NAT Gateway

```bash
# Internet Gateway
aws ec2 create-internet-gateway \
  --tag-specifications 'ResourceType=internet-gateway,Tags=[{Key=Name,Value=prod-igw}]'
aws ec2 attach-internet-gateway --internet-gateway-id igw-xxx --vpc-id vpc-xxx

# NAT Gateway (necessite une Elastic IP)
aws ec2 allocate-address --domain vpc
aws ec2 create-nat-gateway \
  --subnet-id subnet-xxx \
  --allocation-id eipalloc-xxx \
  --tag-specifications 'ResourceType=natgateway,Tags=[{Key=Name,Value=prod-nat-1a}]'
```

### Route Tables

```bash
# Creer une route table
aws ec2 create-route-table --vpc-id vpc-xxx

# Ajouter une route vers Internet (via IGW)
aws ec2 create-route \
  --route-table-id rtb-xxx \
  --destination-cidr-block 0.0.0.0/0 \
  --gateway-id igw-xxx

# Ajouter une route vers Internet (via NAT GW)
aws ec2 create-route \
  --route-table-id rtb-xxx \
  --destination-cidr-block 0.0.0.0/0 \
  --nat-gateway-id nat-xxx

# Associer une route table a un subnet
aws ec2 associate-route-table \
  --route-table-id rtb-xxx \
  --subnet-id subnet-xxx
```

### Security Groups

```bash
# Creer un security group
aws ec2 create-security-group \
  --group-name prod-alb-sg \
  --description "Security group pour ALB production" \
  --vpc-id vpc-xxx

# Ajouter une regle ingress
aws ec2 authorize-security-group-ingress \
  --group-id sg-xxx \
  --protocol tcp \
  --port 443 \
  --cidr 0.0.0.0/0

# Ajouter une regle egress
aws ec2 authorize-security-group-egress \
  --group-id sg-xxx \
  --protocol tcp \
  --port 5432 \
  --source-group sg-yyy

# Lister les regles
aws ec2 describe-security-groups \
  --group-ids sg-xxx \
  --query 'SecurityGroups[*].IpPermissions'
```

### VPC Endpoints

```bash
# Lister les services disponibles
aws ec2 describe-vpc-endpoint-services \
  --query 'ServiceNames[*]' --output table

# Creer un Gateway Endpoint (S3)
aws ec2 create-vpc-endpoint \
  --vpc-id vpc-xxx \
  --service-name com.amazonaws.eu-west-1.s3 \
  --route-table-ids rtb-xxx rtb-yyy

# Creer un Interface Endpoint (ECR)
aws ec2 create-vpc-endpoint \
  --vpc-id vpc-xxx \
  --vpc-endpoint-type Interface \
  --service-name com.amazonaws.eu-west-1.ecr.dkr \
  --subnet-ids subnet-xxx subnet-yyy \
  --security-group-ids sg-xxx \
  --private-dns-enabled
```

### VPC Flow Logs

```bash
# Activer les Flow Logs vers CloudWatch
aws ec2 create-flow-logs \
  --resource-type VPC \
  --resource-ids vpc-xxx \
  --traffic-type ALL \
  --log-destination-type cloud-watch-logs \
  --log-group-name /vpc/flow-logs/prod \
  --deliver-logs-permission-arn arn:aws:iam::123456789012:role/VPCFlowLogsRole

# Consulter les Flow Logs
aws logs filter-log-events \
  --log-group-name /vpc/flow-logs/prod \
  --filter-pattern "REJECT" \
  --start-time $(date -v-1H +%s000)
```

---

## IAM

### Roles

```bash
# Creer un role
aws iam create-role \
  --role-name ECSTaskRole \
  --assume-role-policy-document file://trust-policy.json

# Attacher une policy managed
aws iam attach-role-policy \
  --role-name ECSTaskRole \
  --policy-arn arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess

# Attacher une policy inline
aws iam put-role-policy \
  --role-name ECSTaskRole \
  --policy-name CustomS3Access \
  --policy-document file://custom-policy.json

# Lister les policies attachees a un role
aws iam list-attached-role-policies --role-name ECSTaskRole
aws iam list-role-policies --role-name ECSTaskRole
```

### Policies

```bash
# Creer une policy
aws iam create-policy \
  --policy-name CustomECSPolicy \
  --policy-document file://policy.json

# Simuler l'evaluation d'une policy
aws iam simulate-principal-policy \
  --policy-source-arn arn:aws:iam::123456789012:role/MonRole \
  --action-names s3:GetObject s3:PutObject \
  --resource-arns "arn:aws:s3:::mon-bucket/*"

# Generer un rapport d'acces
aws iam generate-service-last-accessed-details \
  --arn arn:aws:iam::123456789012:role/MonRole
```

### Permission Boundaries

```bash
# Appliquer une permission boundary a un role
aws iam put-role-permissions-boundary \
  --role-name DevRole \
  --permissions-boundary arn:aws:iam::123456789012:policy/DevBoundary

# Verifier la boundary d'un role
aws iam get-role --role-name DevRole \
  --query 'Role.PermissionsBoundary'
```

### Access Analyzer

```bash
# Creer un analyzer
aws accessanalyzer create-analyzer \
  --analyzer-name mon-analyzer \
  --type ACCOUNT

# Lister les findings
aws accessanalyzer list-findings \
  --analyzer-arn arn:aws:access-analyzer:eu-west-1:123456789012:analyzer/mon-analyzer

# Valider une policy
aws accessanalyzer validate-policy \
  --policy-document file://policy.json \
  --policy-type IDENTITY_POLICY
```

---

## ECS Fargate

### Cluster

```bash
# Creer un cluster
aws ecs create-cluster --cluster-name prod-cluster \
  --capacity-providers FARGATE FARGATE_SPOT

# Lister les clusters
aws ecs list-clusters

# Decrire un cluster
aws ecs describe-clusters --clusters prod-cluster \
  --include STATISTICS
```

### Task Definitions

```bash
# Enregistrer une task definition
aws ecs register-task-definition \
  --cli-input-json file://task-definition.json

# Lister les task definitions
aws ecs list-task-definitions --family-prefix mon-app

# Decrire la derniere revision
aws ecs describe-task-definition --task-definition mon-app
```

### Services

```bash
# Creer un service
aws ecs create-service \
  --cluster prod-cluster \
  --service-name mon-service \
  --task-definition mon-app:1 \
  --desired-count 3 \
  --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[subnet-xxx,subnet-yyy],securityGroups=[sg-xxx],assignPublicIp=DISABLED}" \
  --load-balancers "targetGroupArn=arn:aws:elasticloadbalancing:...,containerName=app,containerPort=8080"

# Mettre a jour un service
aws ecs update-service \
  --cluster prod-cluster \
  --service mon-service \
  --task-definition mon-app:2 \
  --desired-count 5

# Forcer un nouveau deploiement
aws ecs update-service \
  --cluster prod-cluster \
  --service mon-service \
  --force-new-deployment

# Lister les tasks d'un service
aws ecs list-tasks \
  --cluster prod-cluster \
  --service-name mon-service

# Decrire une task en cours
aws ecs describe-tasks \
  --cluster prod-cluster \
  --tasks arn:aws:ecs:...

# Executer une commande dans un container (ECS Exec)
aws ecs execute-command \
  --cluster prod-cluster \
  --task arn:aws:ecs:... \
  --container app \
  --interactive \
  --command "/bin/sh"
```

### ALB (Application Load Balancer)

```bash
# Creer un ALB
aws elbv2 create-load-balancer \
  --name prod-alb \
  --subnets subnet-xxx subnet-yyy subnet-zzz \
  --security-groups sg-xxx \
  --scheme internet-facing \
  --type application

# Creer un target group
aws elbv2 create-target-group \
  --name prod-tg \
  --protocol HTTP \
  --port 8080 \
  --vpc-id vpc-xxx \
  --target-type ip \
  --health-check-path /health \
  --health-check-interval-seconds 30

# Creer un listener
aws elbv2 create-listener \
  --load-balancer-arn arn:aws:elasticloadbalancing:... \
  --protocol HTTPS \
  --port 443 \
  --certificates CertificateArn=arn:aws:acm:... \
  --default-actions Type=forward,TargetGroupArn=arn:aws:elasticloadbalancing:...
```

---

## RDS

### Instances

```bash
# Creer une instance RDS
aws rds create-db-instance \
  --db-instance-identifier prod-postgres \
  --db-instance-class db.r6g.large \
  --engine postgres \
  --engine-version 15.4 \
  --master-username admin \
  --master-user-password "MonMotDePasse!" \
  --allocated-storage 100 \
  --storage-type gp3 \
  --multi-az \
  --vpc-security-group-ids sg-xxx \
  --db-subnet-group-name prod-db-subnet-group \
  --backup-retention-period 7 \
  --storage-encrypted \
  --kms-key-id alias/rds-key

# Lister les instances
aws rds describe-db-instances \
  --query 'DBInstances[*].[DBInstanceIdentifier,Engine,DBInstanceStatus,MultiAZ,AvailabilityZone]' \
  --output table

# Modifier une instance
aws rds modify-db-instance \
  --db-instance-identifier prod-postgres \
  --db-instance-class db.r6g.xlarge \
  --apply-immediately

# Forcer un failover Multi-AZ
aws rds reboot-db-instance \
  --db-instance-identifier prod-postgres \
  --force-failover
```

### Snapshots et backups

```bash
# Creer un snapshot manuel
aws rds create-db-snapshot \
  --db-instance-identifier prod-postgres \
  --db-snapshot-identifier prod-snapshot-$(date +%Y%m%d)

# Copier un snapshot cross-region
aws rds copy-db-snapshot \
  --source-db-snapshot-identifier arn:aws:rds:eu-west-1:123456789012:snapshot:prod-snapshot \
  --target-db-snapshot-identifier prod-snapshot-dr \
  --region eu-central-1 \
  --kms-key-id alias/rds-key-dr

# Restaurer depuis un snapshot
aws rds restore-db-instance-from-db-snapshot \
  --db-instance-identifier prod-postgres-restored \
  --db-snapshot-identifier prod-snapshot-20240101

# Restaurer a un point dans le temps (PITR)
aws rds restore-db-instance-to-point-in-time \
  --source-db-instance-identifier prod-postgres \
  --target-db-instance-identifier prod-postgres-pitr \
  --restore-time 2024-01-15T10:00:00Z
```

### Parameter Groups

```bash
# Creer un parameter group
aws rds create-db-parameter-group \
  --db-parameter-group-name prod-postgres15 \
  --db-parameter-group-family postgres15 \
  --description "Parametres production PostgreSQL 15"

# Modifier des parametres
aws rds modify-db-parameter-group \
  --db-parameter-group-name prod-postgres15 \
  --parameters "ParameterName=shared_buffers,ParameterValue={DBInstanceClassMemory/4},ApplyMethod=pending-reboot" \
               "ParameterName=max_connections,ParameterValue=200,ApplyMethod=pending-reboot"
```

---

## ElastiCache

```bash
# Creer un replication group Redis
aws elasticache create-replication-group \
  --replication-group-id prod-redis \
  --replication-group-description "Redis production" \
  --engine redis \
  --engine-version 7.0 \
  --cache-node-type cache.r6g.large \
  --num-cache-clusters 3 \
  --automatic-failover-enabled \
  --multi-az-enabled \
  --cache-subnet-group-name prod-cache-subnet-group \
  --security-group-ids sg-xxx \
  --at-rest-encryption-enabled \
  --transit-encryption-enabled \
  --auth-token "MonTokenAuth!"

# Decrire le replication group
aws elasticache describe-replication-groups \
  --replication-group-id prod-redis

# Tester la connexion Redis
redis-cli -h prod-redis.xxx.euw1.cache.amazonaws.com \
  -p 6379 \
  --tls \
  -a "MonTokenAuth!" \
  ping
```

---

## Route53

```bash
# Creer une hosted zone
aws route53 create-hosted-zone \
  --name example.com \
  --caller-reference $(date +%s)

# Creer un enregistrement A (alias vers ALB)
aws route53 change-resource-record-sets \
  --hosted-zone-id Z1234567890 \
  --change-batch '{
    "Changes": [{
      "Action": "UPSERT",
      "ResourceRecordSet": {
        "Name": "api.example.com",
        "Type": "A",
        "AliasTarget": {
          "HostedZoneId": "ZALB_HOSTED_ZONE",
          "DNSName": "prod-alb-xxx.eu-west-1.elb.amazonaws.com",
          "EvaluateTargetHealth": true
        }
      }
    }]
  }'

# Creer une health check
aws route53 create-health-check \
  --caller-reference $(date +%s) \
  --health-check-config '{
    "IPAddress": "1.2.3.4",
    "Port": 443,
    "Type": "HTTPS",
    "ResourcePath": "/health",
    "RequestInterval": 30,
    "FailureThreshold": 3
  }'

# Configurer un failover DNS
# (creer un record PRIMARY et un record SECONDARY avec failover routing)
```

---

## CloudWatch

### Metriques et alarmes

```bash
# Lister les metriques disponibles
aws cloudwatch list-metrics --namespace AWS/ECS

# Obtenir des statistiques
aws cloudwatch get-metric-statistics \
  --namespace AWS/ECS \
  --metric-name CPUUtilization \
  --dimensions Name=ClusterName,Value=prod-cluster Name=ServiceName,Value=mon-service \
  --start-time $(date -v-1H -u +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Average

# Creer une alarme
aws cloudwatch put-metric-alarm \
  --alarm-name "ECS-CPU-High" \
  --metric-name CPUUtilization \
  --namespace AWS/ECS \
  --dimensions Name=ClusterName,Value=prod-cluster Name=ServiceName,Value=mon-service \
  --statistic Average \
  --period 300 \
  --evaluation-periods 3 \
  --threshold 80 \
  --comparison-operator GreaterThanThreshold \
  --alarm-actions arn:aws:sns:eu-west-1:123456789012:alerts
```

### Logs

```bash
# Creer un log group
aws logs create-log-group \
  --log-group-name /ecs/mon-service \
  --retention-in-days 30

# Consulter les derniers logs
aws logs get-log-events \
  --log-group-name /ecs/mon-service \
  --log-stream-name ecs/app/xxx \
  --limit 50

# Rechercher dans les logs
aws logs filter-log-events \
  --log-group-name /ecs/mon-service \
  --filter-pattern "ERROR" \
  --start-time $(date -v-1H +%s000)

# Creer un filtre de metriques
aws logs put-metric-filter \
  --log-group-name /ecs/mon-service \
  --filter-name ErrorCount \
  --filter-pattern "ERROR" \
  --metric-transformations \
    metricName=ErrorCount,metricNamespace=Custom/App,metricValue=1
```

### Dashboards

```bash
# Creer un dashboard
aws cloudwatch put-dashboard \
  --dashboard-name prod-overview \
  --dashboard-body file://dashboard.json
```

---

## S3

```bash
# Creer un bucket avec chiffrement
aws s3api create-bucket \
  --bucket mon-bucket-prod \
  --region eu-west-1 \
  --create-bucket-configuration LocationConstraint=eu-west-1

aws s3api put-bucket-encryption \
  --bucket mon-bucket-prod \
  --server-side-encryption-configuration '{
    "Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "aws:kms"}}]
  }'

# Bloquer l'acces public
aws s3api put-public-access-block \
  --bucket mon-bucket-prod \
  --public-access-block-configuration \
    BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

# Activer le versioning
aws s3api put-bucket-versioning \
  --bucket mon-bucket-prod \
  --versioning-configuration Status=Enabled

# Configurer la replication cross-region
aws s3api put-bucket-replication \
  --bucket mon-bucket-prod \
  --replication-configuration file://replication-config.json

# Synchroniser des fichiers
aws s3 sync ./build s3://mon-bucket-prod/static/ --delete
```

---

## Couts et facturation

```bash
# Cout du mois en cours
aws ce get-cost-and-usage \
  --time-period Start=$(date +%Y-%m-01),End=$(date +%Y-%m-%d) \
  --granularity MONTHLY \
  --metrics BlendedCost UnblendedCost \
  --output table

# Cout par service
aws ce get-cost-and-usage \
  --time-period Start=$(date +%Y-%m-01),End=$(date +%Y-%m-%d) \
  --granularity MONTHLY \
  --metrics BlendedCost \
  --group-by Type=DIMENSION,Key=SERVICE \
  --output table

# Cout par tag
aws ce get-cost-and-usage \
  --time-period Start=$(date +%Y-%m-01),End=$(date +%Y-%m-%d) \
  --granularity MONTHLY \
  --metrics BlendedCost \
  --group-by Type=TAG,Key=Environment \
  --output table

# Creer un budget
aws budgets create-budget \
  --account-id 123456789012 \
  --budget file://budget.json \
  --notifications-with-subscribers file://notifications.json

# Recommandations de right-sizing
aws ce get-rightsizing-recommendation \
  --service AmazonEC2 \
  --configuration '{
    "RecommendationTarget": "SAME_INSTANCE_FAMILY",
    "BenefitsConsidered": true
  }'
```

---

## Patterns d'architecture

### Architecture 3-tier standard

```
                    Internet
                       |
                  [Route53]
                       |
                  [CloudFront]
                       |
                   [WAF/ACL]
                       |
              +--------+--------+
              |     ALB (public)|
              +--------+--------+
              |    |    |    |
         +----+  +-+  +-+  +----+
         |AZ-a|  |AZ-b|  |AZ-c |   <-- Subnets publics
         +----+  +----+  +----+
              |    |    |
         +----+  +-+  +-+  +----+
         |ECS |  |ECS |  |ECS  |   <-- Subnets prives
         +----+  +----+  +----+
              |    |    |
         +----+  +-+  +-+  +----+
         |RDS |  |Redis|  |RDS  |   <-- Subnets isoles
         |prim|  |     |  |stby |
         +----+  +----+  +----+
```

### Patron de securite (defense en profondeur)

```
Internet --> WAF --> ALB (SG: 443 only)
                      |
                      v
               ECS Tasks (SG: 8080 from ALB only)
                      |
                      v
               RDS (SG: 5432 from ECS only)
               Redis (SG: 6379 from ECS only)
```

### Patron de deploiement Blue/Green ECS

```
ALB Listener (port 443)
    |
    +-- Regle par defaut --> Target Group BLUE (actif)
    |
    +-- Regle test (port 8443) --> Target Group GREEN (nouveau)

Etapes :
1. Deployer nouvelle version dans TG GREEN
2. Tester via port 8443
3. Basculer le listener vers TG GREEN
4. TG BLUE devient l'ancien
```

### Patron DR Multi-Region

```
Region primaire (eu-west-1)          Region DR (eu-central-1)
+-------------------------+         +-------------------------+
|  ALB --> ECS --> RDS    |  --->   |  ALB --> ECS --> RDS    |
|  (actif)       (primary)|  sync   |  (standby)    (replica)|
+-------------------------+         +-------------------------+
         |                                    |
         +---- Route53 Failover ----+
         |      (health check)      |
         +--------------------------+
```

---

## Templates Terraform

### Provider AWS standard

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "mon-tfstate-bucket"
    key            = "phase-4/terraform.tfstate"
    region         = "eu-west-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "phase-4-aws-production"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}
```

### Variables communes

```hcl
variable "aws_region" {
  description = "Region AWS"
  type        = string
  default     = "eu-west-1"
}

variable "environment" {
  description = "Environnement (dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "L'environnement doit etre dev, staging ou prod."
  }
}

variable "project_name" {
  description = "Nom du projet"
  type        = string
  default     = "phase4"
}
```

### Tags communs

```hcl
locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Owner       = "devops-team"
    CostCenter  = "training"
  }

  name_prefix = "${var.project_name}-${var.environment}"
}
```
