# Phase 6 - Monitoring & SecOps

## Vue d'ensemble

Cette phase couvre la mise en place d'une observabilite complete et d'une posture de securite
robuste pour votre plateforme cloud. Vous apprendrez a instrumenter, surveiller, alerter et
securiser une infrastructure de production en utilisant les meilleures pratiques SRE et DevSecOps.

**Duree** : 7 semaines (semaines 24 a 30)

**Prerequis obligatoires** :
- Phase 4 validee : AWS Production (VPC, IAM, ECS, RDS)
- Phase 5 validee : Kubernetes & EKS (deploiements, Helm, ArgoCD)
- Cluster EKS fonctionnel avec applications deployees
- AWS CLI v2 installe et configure
- kubectl et Helm installes
- Terraform >= 1.5 installe
- Connaissances de base en reseaux (TCP/IP, DNS, HTTP/HTTPS)
- Compte GitHub avec GitHub Actions actif

**Objectif principal** : Maitriser l'observabilite (metriques, logs, alerting), definir des SLO/SLI,
integrer la securite dans le pipeline CI/CD (DevSecOps), durcir l'infrastructure AWS et etre
capable de repondre efficacement aux incidents.

---

## Structure du dossier

```
phase-6-monitoring-secops/
|
|-- README.md                              # Ce fichier
|-- PROGRESSION.md                         # Suivi de progression avec checkboxes
|-- CHEATSHEET.md                          # Aide-memoire PromQL, Grafana, securite
|
|-- 01-prometheus-grafana/                 # Semaines 24-25
|   |-- README.md                          # Theorie Prometheus + Grafana
|   |-- exercice-1-installation-stack/     # Deploiement kube-prometheus-stack
|   |-- exercice-2-dashboards-custom/      # Dashboards RED method
|   |-- exercice-3-alerting-rules/         # AlertManager + PrometheusRule
|
|-- 02-logging-centralise/                 # Semaine 26
|   |-- README.md                          # Theorie logging structure
|   |-- exercice-1-fluentbit-cloudwatch/   # Fluent Bit DaemonSet -> CloudWatch
|   |-- exercice-2-logs-insights/          # CloudWatch Logs Insights
|
|-- 03-slo-sli-alerting/                   # Semaine 27
|   |-- README.md                          # Theorie SLI/SLO/SLA/Error budget
|   |-- exercice-1-definir-slo/            # Definir SLI et SLO pour une app
|   |-- exercice-2-burn-rate-alerting/     # Burn rate multi-window alerting
|
|-- 04-devsecops-pipeline/                 # Semaine 28
|   |-- README.md                          # Theorie shift-left security
|   |-- exercice-1-sast-semgrep/           # Analyse statique avec Semgrep
|   |-- exercice-2-dependency-scanning/    # Trivy, npm audit, pip-audit
|   |-- exercice-3-secret-detection/       # Gitleaks pre-commit + CI
|
|-- 05-securite-aws/                       # Semaine 29
|   |-- README.md                          # Theorie services securite AWS
|   |-- exercice-1-guardduty-securityhub/  # GuardDuty + Security Hub + Config
|   |-- exercice-2-waf-configuration/      # WAF sur ALB (rate limiting, SQLi, XSS)
|   |-- exercice-3-secrets-rotation/       # Secrets Manager + External Secrets
|
|-- 06-incident-response/                  # Semaine 29-30
|   |-- README.md                          # Theorie incident management
|   |-- exercice-1-incident-drill/         # 4 scenarios d'incident a simuler
|
|-- mini-projet-observability/             # Semaine 30
|   |-- README.md                          # Observabilite complete Phase 5
|
|-- projet-plateforme-securisee/           # Semaine 30+
    |-- README.md                          # Projet final securise et observable
```

---

## Timeline de progression

### Semaines 24-25 : Prometheus et Grafana

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J2 | Theorie Prometheus, TSDB, PromQL | 4h |
| J3-J4 | Exercice 1 : Installation kube-prometheus-stack | 6h |
| J5-J6 | Theorie Grafana, panels, variables | 3h |
| J7-J8 | Exercice 2 : Dashboards custom RED method | 6h |
| J9-J10 | Exercice 3 : AlertManager + PrometheusRule | 5h |

### Semaine 26 : Logging centralise

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J2 | Theorie logging structure, Fluent Bit | 3h |
| J3-J4 | Exercice 1 : Fluent Bit -> CloudWatch | 5h |
| J5-J6 | Exercice 2 : CloudWatch Logs Insights | 4h |

### Semaine 27 : SLO / SLI / Alerting

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J2 | Theorie SLI/SLO/SLA, error budget, burn rate | 4h |
| J3-J4 | Exercice 1 : Definir SLO pour une application | 4h |
| J5-J6 | Exercice 2 : Burn rate alerting multi-window | 5h |

### Semaine 28 : DevSecOps Pipeline

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J2 | Theorie shift-left, SAST, SCA, DAST | 3h |
| J3-J4 | Exercice 1 : Semgrep dans GitHub Actions | 4h |
| J5-J6 | Exercice 2 : Dependency scanning (Trivy, npm audit) | 4h |
| J7 | Exercice 3 : Gitleaks pre-commit + CI | 3h |

### Semaine 29 : Securite AWS

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J2 | Theorie services securite AWS | 3h |
| J3-J4 | Exercice 1 : GuardDuty + Security Hub + Config | 5h |
| J5-J6 | Exercice 2 : WAF sur ALB | 4h |
| J7-J8 | Exercice 3 : Secrets rotation + External Secrets | 5h |

### Semaines 29-30 : Incident Response

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J2 | Theorie incident management, post-mortem | 3h |
| J3-J6 | Exercice 1 : 4 scenarios d'incident | 8h |

### Semaine 30+ : Projets

| Jour | Activite | Duree |
|------|----------|-------|
| J1-J3 | Mini-projet : Observabilite complete | 8h |
| J4-J8 | Projet final : Plateforme securisee | 16h |

---

## Criteres de validation

### Module 1 - Prometheus et Grafana

- [ ] kube-prometheus-stack deploye et fonctionnel sur EKS
- [ ] Prometheus scrape toutes les cibles (nodes, pods, services)
- [ ] Grafana accessible avec dashboards operationnels
- [ ] Dashboard RED method fonctionnel (Rate, Errors, Duration)
- [ ] AlertManager configure avec au moins 2 receivers (Slack, email)
- [ ] PrometheusRule custom deployees et fonctionnelles
- [ ] Alertes testees et notifications recues

### Module 2 - Logging centralise

- [ ] Fluent Bit deploye en DaemonSet sur tous les noeuds
- [ ] Logs des pods envoyes vers CloudWatch Logs
- [ ] Filtres et parsers Fluent Bit configures
- [ ] Requetes CloudWatch Logs Insights fonctionnelles
- [ ] Capacite a debugger un probleme via les logs

### Module 3 - SLO / SLI / Alerting

- [ ] SLI definis pour l'application (disponibilite, latence, erreurs)
- [ ] SLO documentes avec objectifs chiffres
- [ ] Error budget calcule et compris
- [ ] Burn rate alerting implemente (multi-window)
- [ ] Dashboard SLO dans Grafana avec indicateurs visuels

### Module 4 - DevSecOps Pipeline

- [ ] Semgrep integre dans GitHub Actions avec regles custom
- [ ] Scan de dependances (Trivy, npm audit) bloquant sur CRITICAL/HIGH
- [ ] Gitleaks configure en pre-commit hook et en CI
- [ ] Pipeline complet avec toutes les etapes de securite
- [ ] Capacite a interpreter et corriger les findings

### Module 5 - Securite AWS

- [ ] GuardDuty active et findings revus
- [ ] Security Hub active avec score de securite
- [ ] AWS Config rules deployees via Terraform
- [ ] WAF configure sur ALB (rate limiting, SQLi, XSS)
- [ ] Secrets Manager avec rotation automatique
- [ ] External Secrets Operator fonctionnel dans K8s

### Module 6 - Incident Response

- [ ] 4 scenarios d'incident simules et resolus
- [ ] Post-mortem redige pour chaque scenario
- [ ] Runbooks documentes pour les incidents courants
- [ ] Temps de detection et resolution mesures
- [ ] Comprehension du processus blameless

---

## Commandes essentielles

### Prometheus et Grafana

```bash
# Installer kube-prometheus-stack via Helm
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install monitoring prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace \
  -f values-monitoring.yaml

# Port-forward Prometheus
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-prometheus 9090:9090

# Port-forward Grafana
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80

# Port-forward AlertManager
kubectl port-forward -n monitoring svc/monitoring-kube-prometheus-alertmanager 9093:9093

# Verifier les cibles Prometheus
curl -s http://localhost:9090/api/v1/targets | jq '.data.activeTargets | length'

# Verifier les alertes actives
curl -s http://localhost:9090/api/v1/alerts | jq '.data.alerts[] | .labels.alertname'

# Lister les PrometheusRule
kubectl get prometheusrule -n monitoring
```

### Logging

```bash
# Deployer Fluent Bit via Helm
helm repo add fluent https://fluent.github.io/helm-charts
helm install fluent-bit fluent/fluent-bit \
  --namespace logging --create-namespace \
  -f values-fluentbit.yaml

# Verifier les DaemonSet Fluent Bit
kubectl get daemonset -n logging
kubectl logs -n logging -l app.kubernetes.io/name=fluent-bit --tail=50

# Consulter les logs dans CloudWatch
aws logs describe-log-groups --log-group-name-prefix /eks/
aws logs filter-log-events \
  --log-group-name /eks/mon-cluster/application \
  --filter-pattern "ERROR" \
  --start-time $(date -d '1 hour ago' +%s000)

# CloudWatch Logs Insights (via CLI)
aws logs start-query \
  --log-group-name /eks/mon-cluster/application \
  --start-time $(date -d '1 hour ago' +%s) \
  --end-time $(date +%s) \
  --query-string 'fields @timestamp, @message | filter @message like /ERROR/ | sort @timestamp desc | limit 50'
```

### Securite

```bash
# Scanner une image avec Trivy
trivy image mon-registry/mon-app:latest
trivy fs --severity HIGH,CRITICAL .

# Lancer Semgrep
semgrep --config=auto .
semgrep --config=p/owasp-top-ten .

# Lancer Gitleaks
gitleaks detect --source=. --report-format=json --report-path=gitleaks-report.json

# Verifier GuardDuty
aws guardduty list-detectors
aws guardduty list-findings --detector-id <detector-id>

# Verifier Security Hub
aws securityhub get-findings --filters '{"SeverityLabel":[{"Value":"CRITICAL","Comparison":"EQUALS"}]}'

# Verifier WAF
aws wafv2 list-web-acls --scope REGIONAL
aws wafv2 get-web-acl --name mon-waf --scope REGIONAL --id <id>
```

---

## Conventions du projet

### Nommage des ressources

```
{projet}-{environnement}-{service}-{composant}
Exemple : observability-prod-prometheus-alertrule
```

### Tags obligatoires

```hcl
locals {
  common_tags = {
    Project     = "phase-6-monitoring-secops"
    Environment = var.environment
    ManagedBy   = "terraform"
    Owner       = "devops-team"
    CostCenter  = "training"
  }
}
```

### Structure type par exercice

```
exercice-X/
|-- README.md            # Instructions de l'exercice
|-- main.tf              # Ressources principales (si Terraform)
|-- variables.tf         # Variables d'entree
|-- outputs.tf           # Valeurs de sortie
|-- providers.tf         # Configuration des providers
|-- values.yaml          # Values Helm (si Helm)
|-- manifests/           # Manifestes Kubernetes
|-- .github/workflows/   # Workflows GitHub Actions (si CI/CD)
```

---

## Ressources complementaires

- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Documentation](https://grafana.com/docs/)
- [Fluent Bit Documentation](https://docs.fluentbit.io/)
- [Google SRE Book - SLO](https://sre.google/sre-book/service-level-objectives/)
- [Semgrep Documentation](https://semgrep.dev/docs/)
- [Trivy Documentation](https://aquasecurity.github.io/trivy/)
- [AWS Security Hub](https://docs.aws.amazon.com/securityhub/)
- [AWS GuardDuty](https://docs.aws.amazon.com/guardduty/)
- [AWS WAF](https://docs.aws.amazon.com/waf/)
- [Incident Management - PagerDuty](https://response.pagerduty.com/)
