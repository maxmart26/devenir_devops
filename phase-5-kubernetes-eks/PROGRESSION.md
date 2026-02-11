# Phase 5 - Kubernetes & EKS : Suivi de progression

## Instructions

Cochez chaque element au fur et a mesure de votre avancement.
Syntaxe : remplacez `[ ]` par `[x]` pour marquer comme complete.

---

## Module 01 - Kubernetes Fondamentaux (Semaines 18-19)

### Theorie - Architecture Kubernetes
- [ ] Comprendre le role du control plane (API Server, Scheduler, Controller Manager, etcd)
- [ ] Comprendre le role des worker nodes (kubelet, kube-proxy, container runtime)
- [ ] Connaitre les objets fondamentaux : Pod, ReplicaSet, Deployment
- [ ] Connaitre les objets de networking : Service, Ingress, Endpoints
- [ ] Connaitre les objets de configuration : ConfigMap, Secret, Namespace
- [ ] Comprendre le modele declaratif vs imperatif
- [ ] Maitriser le concept de labels et selectors
- [ ] Comprendre la boucle de reconciliation

### Exercice 1 - Pods et Deployments
- [ ] Installation de minikube ou kind
- [ ] Creation d'un Pod simple avec kubectl
- [ ] Ecriture d'un manifeste YAML de Pod
- [ ] Creation d'un Deployment avec replicas
- [ ] Execution d'un rolling update
- [ ] Execution d'un rollback
- [ ] Verification du rollout status et history
- [ ] Comprehension des strategies de deploiement (RollingUpdate, Recreate)

### Exercice 2 - Services et Networking
- [ ] Creation d'un Service ClusterIP
- [ ] Creation d'un Service NodePort
- [ ] Creation d'un Service LoadBalancer
- [ ] Test du service discovery DNS
- [ ] Comprehension du fonctionnement de kube-proxy
- [ ] Test de la resolution DNS intra-cluster
- [ ] Exposition d'un service avec port-forward

### Exercice 3 - ConfigMaps et Secrets
- [ ] Creation d'un ConfigMap depuis un literal
- [ ] Creation d'un ConfigMap depuis un fichier
- [ ] Injection de ConfigMap en variable d'environnement
- [ ] Montage de ConfigMap en volume
- [ ] Creation d'un Secret
- [ ] Injection de Secret en variable d'environnement
- [ ] Montage de Secret en volume
- [ ] Comprehension du chiffrement des Secrets dans etcd

---

## Module 02 - Cluster EKS (Semaine 20)

### Theorie - Architecture EKS
- [ ] Comprendre l'architecture EKS (control plane manage par AWS)
- [ ] Connaitre les types de node groups (managed, self-managed, Fargate)
- [ ] Comprendre IRSA (IAM Roles for Service Accounts)
- [ ] Comprendre le VPC CNI plugin
- [ ] Connaitre les EKS add-ons disponibles
- [ ] Comprendre l'OIDC provider et son role

### Exercice 1 - EKS avec Terraform
- [ ] Ecriture du module Terraform VPC pour EKS
- [ ] Ecriture du module Terraform EKS cluster
- [ ] Configuration des managed node groups
- [ ] Configuration de l'OIDC provider
- [ ] Configuration des roles IAM pour les nodes
- [ ] Deploiement du cluster avec terraform apply
- [ ] Configuration de kubectl pour se connecter au cluster
- [ ] Verification de la sante du cluster

### Exercice 2 - Add-ons et configuration
- [ ] Installation du AWS Load Balancer Controller via Helm
- [ ] Configuration IRSA pour le LB Controller
- [ ] Installation du EBS CSI Driver
- [ ] Installation de Karpenter (ou Cluster Autoscaler)
- [ ] Verification du fonctionnement des add-ons
- [ ] Test de creation d'un ALB via Ingress
- [ ] Test de provisionnement de volume EBS

---

## Module 03 - Deploiements avances (Semaines 21-22)

### Theorie - Scaling et politiques
- [ ] Comprendre HPA (Horizontal Pod Autoscaler)
- [ ] Comprendre VPA (Vertical Pod Autoscaler)
- [ ] Connaitre les classes QoS (Guaranteed, Burstable, BestEffort)
- [ ] Comprendre les Resource Requests et Limits
- [ ] Comprendre les PodDisruptionBudgets
- [ ] Connaitre les ResourceQuotas et LimitRanges
- [ ] Comprendre les Network Policies
- [ ] Comprendre les Pod Security Standards

### Exercice 1 - HPA et scaling
- [ ] Configuration des resource requests et limits sur un Deployment
- [ ] Installation de metrics-server
- [ ] Creation d'un HPA avec cible CPU
- [ ] Creation d'un HPA avec cible memoire
- [ ] Execution d'un test de charge
- [ ] Observation du scale-up automatique
- [ ] Observation du scale-down automatique
- [ ] Ajustement des seuils HPA

### Exercice 2 - PDB et Resource Quotas
- [ ] Creation d'un PDB avec minAvailable
- [ ] Creation d'un PDB avec maxUnavailable
- [ ] Test du PDB lors d'un drain de node
- [ ] Creation d'un ResourceQuota par namespace
- [ ] Creation d'un LimitRange par namespace
- [ ] Test des limites de ressources
- [ ] Verification du blocage de deploiement sans requests

### Exercice 3 - Network Policies
- [ ] Installation d'un CNI supportant les Network Policies (Calico)
- [ ] Creation d'une politique default-deny-all
- [ ] Creation d'une politique autorisant le trafic specifique
- [ ] Isolation entre namespaces
- [ ] Test de la connectivite autorisee
- [ ] Test de la connectivite bloquee
- [ ] Politique pour autoriser le trafic DNS

---

## Module 04 - Helm (Semaine 23)

### Theorie - Concepts Helm
- [ ] Comprendre les concepts : chart, release, repository
- [ ] Connaitre la structure d'un chart Helm
- [ ] Maitriser le fichier values.yaml
- [ ] Comprendre le systeme de templates Go
- [ ] Connaitre les fonctions built-in (include, tpl, toYaml)
- [ ] Comprendre les flow control (if, range, with)
- [ ] Connaitre les named templates (_helpers.tpl)
- [ ] Comprendre les hooks et les tests Helm

### Exercice 1 - Premier chart Helm
- [ ] Creation d'un chart avec helm create
- [ ] Personnalisation du Deployment template
- [ ] Ajout d'un Service template
- [ ] Ajout d'un Ingress template conditionnel
- [ ] Ajout d'un ConfigMap template
- [ ] Configuration du values.yaml
- [ ] Installation du chart avec helm install
- [ ] Test du chart avec helm test
- [ ] Mise a jour avec helm upgrade

### Exercice 2 - Chart avance
- [ ] Creation de helpers dans _helpers.tpl
- [ ] Ajout de tests Helm
- [ ] Creation de fichiers values par environnement
- [ ] Ajout conditionnel de HPA
- [ ] Ajout conditionnel de PDB
- [ ] Utilisation de sous-charts (dependencies)
- [ ] Packaging du chart
- [ ] Publication dans un Helm repository

---

## Module 05 - GitOps avec ArgoCD (Semaine 24)

### Theorie - Principes GitOps
- [ ] Comprendre les 4 principes GitOps
- [ ] Comprendre l'architecture ArgoCD
- [ ] Connaitre les concepts : Application, Project, Repository
- [ ] Comprendre les strategies de sync (manual, auto, self-heal)
- [ ] Comprendre les health checks ArgoCD
- [ ] Connaitre les sync waves et hooks

### Exercice 1 - Installation ArgoCD
- [ ] Installation d'ArgoCD via Helm sur EKS
- [ ] Configuration de l'acces a l'interface web
- [ ] Recuperation du mot de passe admin initial
- [ ] Connexion via l'interface web
- [ ] Connexion via la CLI argocd
- [ ] Configuration de l'acces au depot Git
- [ ] Creation d'un AppProject

### Exercice 2 - Application Sync
- [ ] Creation d'une Application CRD
- [ ] Configuration de l'auto-sync
- [ ] Configuration du self-healing
- [ ] Configuration du pruning automatique
- [ ] Deploiement multi-environnement avec Kustomize overlays
- [ ] Deploiement multi-environnement avec Helm values
- [ ] Test de la synchronisation automatique apres un commit
- [ ] Observation du rollback via Git revert

---

## Module 06 - Debug Kubernetes (Semaine 25)

### Theorie - Methodologie de debug
- [ ] Connaitre les etats problematiques des pods
- [ ] Maitriser la commande kubectl describe
- [ ] Maitriser l'analyse des logs
- [ ] Connaitre les outils de debug (exec, port-forward, top)
- [ ] Comprendre les evenements Kubernetes
- [ ] Savoir diagnostiquer les problemes de noeuds

### Exercice 1 - Scenarios de debug
- [ ] Scenario 1 : CrashLoopBackOff - diagnostic et resolution
- [ ] Scenario 2 : Pod Pending (ressources insuffisantes)
- [ ] Scenario 3 : Service ne routant pas le trafic
- [ ] Scenario 4 : Ingress retournant 404
- [ ] Scenario 5 : HPA ne scalant pas
- [ ] Scenario 6 : Node NotReady
- [ ] Documentation de chaque resolution

---

## Mini-projet : Migration ECS vers EKS (Semaine 25)

- [ ] Analyse de l'application ECS existante (Phase 4)
- [ ] Planification de la migration
- [ ] Creation des manifestes Kubernetes equivalents
- [ ] Creation du Helm chart pour l'application
- [ ] Deploiement sur EKS
- [ ] Configuration du scaling (HPA)
- [ ] Configuration du networking (Ingress)
- [ ] Tests de validation
- [ ] Comparaison ECS vs EKS documentee
- [ ] Document de trade-offs redige

---

## Projet final : Architecture microservices sur EKS (Semaine 26)

### Infrastructure
- [ ] Cluster EKS deploye avec Terraform (100% IaC)
- [ ] Node groups ou Karpenter configure
- [ ] VPC et networking configures
- [ ] IRSA configure pour chaque service

### Applications
- [ ] Au moins 4 microservices deployes
- [ ] Helm charts pour chaque microservice
- [ ] Communication inter-services fonctionnelle
- [ ] Base de donnees (RDS) connectee

### GitOps
- [ ] ArgoCD installe et configure
- [ ] Tous les services geres par ArgoCD
- [ ] Auto-sync active
- [ ] Multi-environnement (staging/production)

### Networking et securite
- [ ] Ingress avec TLS (cert-manager)
- [ ] Network Policies implementees
- [ ] External Secrets Operator configure
- [ ] RBAC configure

### Observabilite
- [ ] Fluent Bit pour les logs
- [ ] Metriques CPU/memoire fonctionnelles
- [ ] HPA configure sur les services critiques
- [ ] PDB sur tous les services

### Resilience
- [ ] HPA + Karpenter fonctionnels
- [ ] PDB configures
- [ ] Readiness et Liveness probes
- [ ] Test de montee en charge valide

### Documentation
- [ ] Architecture documentee avec diagramme
- [ ] Procedures de deploiement
- [ ] Procedures de rollback
- [ ] Runbook de debug

---

## Recapitulatif de progression

| Module | Exercices | Statut |
|--------|-----------|--------|
| 01 - Fondamentaux K8s | 3 exercices | Non commence |
| 02 - Cluster EKS | 2 exercices | Non commence |
| 03 - Deploiements avances | 3 exercices | Non commence |
| 04 - Helm | 2 exercices | Non commence |
| 05 - GitOps ArgoCD | 2 exercices | Non commence |
| 06 - Debug K8s | 1 exercice (6 scenarios) | Non commence |
| Mini-projet migration | 1 projet | Non commence |
| Projet final | 1 projet | Non commence |

**Progression globale** : 0% (0/14 exercices completes)

---

## Notes personnelles

_Utilisez cet espace pour noter vos observations, difficultes rencontrees et points a revoir._

### Points forts
-

### Points a ameliorer
-

### Questions en suspens
-
