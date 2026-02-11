# Phase 5 - Kubernetes & Amazon EKS

## Vue d'ensemble

Cette phase couvre l'orchestration de conteneurs avec **Kubernetes** et son implementation managee sur AWS avec **Amazon EKS**. Vous apprendrez a deployer, gerer et monitorer des applications conteneurisees en production, en utilisant les meilleures pratiques GitOps.

**Duree** : 9 semaines (Semaines 18 a 26)
**Effort estime** : 15-20 heures par semaine

---

## Objectifs pedagogiques

A l'issue de cette phase, vous serez capable de :

1. Comprendre l'architecture Kubernetes et ses composants fondamentaux
2. Deployer et gerer un cluster EKS en production avec Terraform
3. Configurer le scaling automatique (HPA, Karpenter)
4. Creer et gerer des Helm charts pour vos applications
5. Implementer une strategie GitOps avec ArgoCD
6. Debugger efficacement les problemes Kubernetes
7. Concevoir une architecture microservices sur EKS

---

## Pre-requis

### Competences requises (phases precedentes)

| Phase | Competence | Validation |
|-------|-----------|------------|
| Phase 1 | Linux, Docker, conteneurisation | Dockerfile multi-stage fonctionnel |
| Phase 2 | CI/CD avec GitHub Actions | Pipeline deploiement automatise |
| Phase 3 | Terraform (HCL, modules, state) | Infrastructure AWS en IaC |
| Phase 4 | AWS (VPC, IAM, ECS, RDS) | Architecture HA deployee |

### Outils a installer

```bash
# kubectl - CLI Kubernetes
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/darwin/arm64/kubectl"
chmod +x kubectl && sudo mv kubectl /usr/local/bin/

# Helm - gestionnaire de packages Kubernetes
brew install helm

# eksctl - CLI pour EKS
brew tap weaveworks/tap
brew install weaveworks/tap/eksctl

# ArgoCD CLI
brew install argocd

# k9s - TUI pour Kubernetes (recommande)
brew install k9s

# kubectx + kubens - changement rapide de contexte/namespace
brew install kubectx

# Verifier les installations
kubectl version --client
helm version
eksctl version
argocd version --client
```

### Comptes et acces

- Compte AWS avec droits suffisants (EKS, EC2, IAM, VPC)
- Compte GitHub pour les depots GitOps
- `aws configure` correctement configure

---

## Structure des modules

```
phase-5-kubernetes-eks/
|
|-- 01-kubernetes-fondamentaux/       # Semaines 18-19
|   |-- README.md                     # Theorie : architecture K8s
|   |-- exercice-1-pods-deployments/  # Pods, Deployments, rolling updates
|   |-- exercice-2-services-networking/ # Services, DNS, networking
|   |-- exercice-3-configmaps-secrets/  # Configuration et secrets
|
|-- 02-eks-cluster/                   # Semaine 20
|   |-- README.md                     # Theorie : EKS, IRSA, VPC CNI
|   |-- exercice-1-eks-terraform/     # Deployer EKS avec Terraform
|   |-- exercice-2-addons-configuration/ # Add-ons (LB Controller, EBS CSI)
|
|-- 03-deploiements-avances/          # Semaines 21-22
|   |-- README.md                     # Theorie : scaling, quotas, policies
|   |-- exercice-1-hpa-scaling/       # HPA CPU/memoire + load test
|   |-- exercice-2-pdb-resource-quotas/ # PDB, ResourceQuota, LimitRange
|   |-- exercice-3-network-policies/  # Isolation reseau
|
|-- 04-helm/                          # Semaine 23
|   |-- README.md                     # Theorie : charts, templates, hooks
|   |-- exercice-1-premier-chart/     # Premier Helm chart complet
|   |-- exercice-2-chart-avance/      # Chart avance multi-environnement
|
|-- 05-gitops-argocd/                 # Semaine 24
|   |-- README.md                     # Theorie : GitOps, ArgoCD
|   |-- exercice-1-installation-argocd/ # Installation et configuration
|   |-- exercice-2-application-sync/  # Application CRD, auto-sync
|
|-- 06-debug-kubernetes/              # Semaine 25
|   |-- README.md                     # Theorie : methodologie de debug
|   |-- exercice-1-scenarios-debug/   # 6 scenarios de debug
|
|-- mini-projet-migration-eks/        # Semaine 25 (suite)
|   |-- README.md                     # Migration ECS -> EKS
|
|-- projet-microservices-eks/         # Semaine 26
|   |-- README.md                     # Projet final microservices
|
|-- PROGRESSION.md                    # Suivi de progression
|-- CHEATSHEET.md                     # Aide-memoire kubectl/Helm
|-- .gitignore
```

---

## Planification semaine par semaine

### Semaine 18-19 : Fondamentaux Kubernetes
- **Objectif** : Maitriser les concepts de base de Kubernetes
- **Livrables** : Pods, Deployments, Services fonctionnels sur un cluster local (minikube/kind)
- **Temps** : 15h par semaine

### Semaine 20 : Amazon EKS
- **Objectif** : Deployer un cluster EKS de production avec Terraform
- **Livrables** : Cluster EKS + node groups + add-ons essentiels
- **Temps** : 18h

### Semaine 21-22 : Deploiements avances
- **Objectif** : Configurer le scaling, les quotas et l'isolation reseau
- **Livrables** : HPA, PDB, Network Policies operationnels
- **Temps** : 15h par semaine

### Semaine 23 : Helm
- **Objectif** : Creer des Helm charts reutilisables
- **Livrables** : Charts pour l'application avec support multi-environnement
- **Temps** : 15h

### Semaine 24 : GitOps avec ArgoCD
- **Objectif** : Implementer le deploiement continu GitOps
- **Livrables** : ArgoCD installe, applications synchronisees depuis Git
- **Temps** : 15h

### Semaine 25 : Debug + Mini-projet migration
- **Objectif** : Debugger et migrer une application ECS vers EKS
- **Livrables** : 6 scenarios resolus + application migree
- **Temps** : 18h

### Semaine 26 : Projet final microservices
- **Objectif** : Deployer une architecture microservices complete sur EKS
- **Livrables** : 4+ microservices, GitOps, monitoring, auto-scaling
- **Temps** : 20h

---

## Commandes kubectl essentielles

```bash
# ---- Configuration et contexte ----
kubectl config get-contexts              # Lister les contextes
kubectl config use-context <ctx>         # Changer de contexte
kubectl config set-context --current --namespace=<ns>  # Changer de namespace

# ---- Lecture d'informations ----
kubectl get pods                         # Lister les pods
kubectl get pods -o wide                 # Avec plus de details
kubectl get all                          # Tous les objets du namespace
kubectl get all -A                       # Tous les namespaces
kubectl describe pod <name>              # Details complets d'un pod
kubectl logs <pod>                       # Logs d'un pod
kubectl logs <pod> -c <container>        # Logs d'un conteneur specifique
kubectl logs <pod> -f                    # Suivre les logs en temps reel
kubectl logs <pod> --previous            # Logs du conteneur precedent

# ---- Creation et modification ----
kubectl apply -f manifest.yaml           # Appliquer un manifeste
kubectl delete -f manifest.yaml          # Supprimer via manifeste
kubectl create namespace <name>          # Creer un namespace
kubectl edit deployment <name>           # Editer en direct

# ---- Scaling et rollout ----
kubectl scale deployment <name> --replicas=3
kubectl rollout status deployment <name>
kubectl rollout history deployment <name>
kubectl rollout undo deployment <name>

# ---- Debug ----
kubectl exec -it <pod> -- /bin/sh        # Shell dans un pod
kubectl port-forward <pod> 8080:80       # Redirection de port
kubectl top pods                         # Utilisation CPU/memoire
kubectl top nodes                        # Ressources des noeuds
kubectl get events --sort-by='.lastTimestamp'  # Evenements recents

# ---- Commandes avancees ----
kubectl get pods -l app=myapp            # Filtrer par label
kubectl get pods --field-selector status.phase=Running
kubectl diff -f manifest.yaml            # Diff avant apply
kubectl api-resources                    # Lister les types de ressources
kubectl explain deployment.spec.strategy # Documentation d'un champ
```

---

## Criteres de validation de la phase

### Validation technique

| Critere | Description | Requis |
|---------|-------------|--------|
| Cluster EKS | Cluster fonctionnel deploye via Terraform | Oui |
| Deployments | Applications deployees avec rolling updates | Oui |
| Services | Exposition via ALB Ingress Controller | Oui |
| Scaling | HPA fonctionnel avec metriques CPU/memoire | Oui |
| Helm | Charts reutilisables multi-environnement | Oui |
| GitOps | ArgoCD synchronisant depuis Git | Oui |
| Network Policies | Isolation reseau entre namespaces | Oui |
| Debug | Capacite a diagnostiquer les 6 scenarios | Oui |
| Projet final | Architecture microservices complete | Oui |

### Validation des competences

- [ ] Je sais expliquer l'architecture Kubernetes (control plane + worker nodes)
- [ ] Je sais deployer un cluster EKS avec Terraform
- [ ] Je sais configurer IRSA pour les pods
- [ ] Je sais creer un Helm chart complet
- [ ] Je sais configurer HPA et PDB
- [ ] Je sais implementer des Network Policies
- [ ] Je sais installer et configurer ArgoCD
- [ ] Je sais debugger un pod en CrashLoopBackOff
- [ ] Je sais migrer une application ECS vers EKS

---

## Ressources complementaires

### Documentation officielle
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Amazon EKS User Guide](https://docs.aws.amazon.com/eks/latest/userguide/)
- [Helm Documentation](https://helm.sh/docs/)
- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)

### Certifications associees
- **CKA** - Certified Kubernetes Administrator
- **CKAD** - Certified Kubernetes Application Developer
- **AWS Certified DevOps Engineer - Professional**

### Outils recommandes
- **k9s** : Interface TUI pour naviguer dans Kubernetes
- **Lens** : IDE Kubernetes avec interface graphique
- **Popeye** : Audit de cluster Kubernetes
- **kubecost** : Optimisation des couts Kubernetes

---

## Avertissements

> **Cout AWS** : Un cluster EKS coute environ 0.10$/h pour le control plane + les couts des instances EC2 des node groups. Pensez a detruire les ressources apres chaque session de travail avec `terraform destroy`.

> **Securite** : Ne commitez JAMAIS de fichiers kubeconfig, tokens ou secrets en clair dans Git. Utilisez AWS Secrets Manager ou External Secrets Operator.

> **Cluster local** : Pour les exercices du module 01 (fondamentaux), utilisez **minikube** ou **kind** pour eviter les couts AWS :
> ```bash
> # Installation de minikube
> brew install minikube
> minikube start --driver=docker --cpus=4 --memory=8192
>
> # Ou kind (Kubernetes in Docker)
> brew install kind
> kind create cluster --name k8s-lab
> ```
