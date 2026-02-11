# Phase 7 - Job Ready : De Technicien a Professionnel DevOps

## Vue d'ensemble

```
╔══════════════════════════════════════════════════════════════════════╗
║                    PHASE 7 - JOB READY                              ║
║                                                                      ║
║  Duree    : 9 semaines (Semaines 28-36)                             ║
║  Objectif : Transformer les competences techniques en               ║
║             competences professionnelles operationnelles             ║
║  Resultat : Pret pour un poste DevOps Junior/Mid-Level              ║
╚══════════════════════════════════════════════════════════════════════╝
```

## Pourquoi cette phase ?

Les phases 1 a 6 vous ont donne les competences techniques. Mais dans le monde
professionnel, **savoir faire** ne suffit pas. Il faut aussi :

- **Savoir communiquer** vos decisions techniques (ADR, documentation)
- **Savoir gerer** les incidents sous pression (post-mortems, runbooks)
- **Savoir se vendre** en entretien (system design, questions techniques)
- **Savoir montrer** votre travail (portfolio, CV, LinkedIn)
- **Savoir valider** vos competences (certifications AWS)

Cette phase transforme un pratiquant DevOps en **professionnel DevOps**.

## Architecture de la phase

```
phase-7-job-ready/
│
├── README.md                          # Ce fichier
├── PROGRESSION.md                     # Suivi de progression avec checkboxes
├── CHEATSHEET.md                      # Reference rapide templates et entretiens
├── .gitignore                         # Fichiers a ignorer
│
├── 01-architecture-design/            # Semaines 28-29
│   ├── README.md                      # Theorie : patterns, ADR, Well-Architected
│   ├── exercice-1-architecture-review/
│   │   └── README.md                  # Migration monolithe vers production
│   └── exercice-2-adr-documentation/
│       └── README.md                  # Redaction de 5 ADR
│
├── 02-incident-management/            # Semaines 30-31
│   ├── README.md                      # Theorie : lifecycle, severite, communication
│   ├── exercice-1-post-mortem/
│   │   └── README.md                  # Redaction post-mortem complet
│   └── exercice-2-runbooks/
│       └── README.md                  # Creation de 5 runbooks operationnels
│
├── 03-preparation-entretiens/         # Semaines 32-33
│   ├── README.md                      # Theorie : formats, methode STAR, erreurs
│   ├── exercice-1-questions-techniques/
│   │   └── README.md                  # 60 questions/reponses par domaine
│   └── exercice-2-system-design/
│       └── README.md                  # 3 exercices de system design complets
│
├── 04-portfolio-projets/              # Semaines 33-35
│   ├── README.md                      # Theorie : portfolio, GitHub, presentation
│   ├── projet-1-cloud-platform/
│   │   └── README.md                  # Internal Developer Platform (capstone)
│   ├── projet-2-deployment-pipeline/
│   │   └── README.md                  # Zero-Downtime Deployment Platform
│   └── projet-3-ops-platform/
│       └── README.md                  # Full Observability Stack
│
├── 05-cv-linkedin-strategie/          # Semaine 35
│   ├── README.md                      # Theorie : CV, LinkedIn, marche FR/EU
│   └── exercice-1-cv-devops/
│       └── README.md                  # Creation CV DevOps optimise
│
└── 06-certification-aws/              # Semaines 35-36
    ├── README.md                      # Theorie : strategie certifications
    ├── exercice-1-saa-c03/
    │   └── README.md                  # Plan d'etude SAA-C03 (6 semaines)
    └── exercice-2-dop-c02/
        └── README.md                  # Plan d'etude DOP-C02 (8 semaines)
```

## Planning semaine par semaine

```
Semaine 28  ┃ Architecture Design - Patterns & Well-Architected
            ┃ -> Etudier les patterns, faire l'exercice 1
            ┃
Semaine 29  ┃ Architecture Design - ADR & Documentation
            ┃ -> Rediger 5 ADR, documenter les decisions
            ┃
Semaine 30  ┃ Incident Management - Post-Mortem
            ┃ -> Apprendre le lifecycle, rediger un post-mortem
            ┃
Semaine 31  ┃ Incident Management - Runbooks
            ┃ -> Creer 5 runbooks operationnels
            ┃
Semaine 32  ┃ Preparation Entretiens - Questions Techniques
            ┃ -> Reviser 60 Q&A, s'entrainer a voix haute
            ┃
Semaine 33  ┃ Preparation Entretiens - System Design
            ┃ -> Pratiquer 3 exercices de design
            ┃ -> Commencer le portfolio (projet 1)
            ┃
Semaine 34  ┃ Portfolio - Projets 1 & 2
            ┃ -> Developper la Cloud Platform et le Pipeline
            ┃
Semaine 35  ┃ Portfolio - Projet 3 + CV/LinkedIn
            ┃ -> Terminer l'Observability Stack
            ┃ -> Optimiser CV et profil LinkedIn
            ┃ -> Commencer revision certification
            ┃
Semaine 36  ┃ Certification + Finalisation
            ┃ -> Continuer la preparation certification
            ┃ -> Revue finale de tout le portfolio
            ┃ -> Mock interviews avec pairs
```

## Prerequis

Avant de commencer cette phase, vous devez avoir complete :

| Phase | Sujet | Competences acquises |
|-------|-------|---------------------|
| Phase 1 | Fondamentaux | Linux, Docker, Git, scripting |
| Phase 2 | CI/CD | GitHub Actions, pipelines, deploiement |
| Phase 3 | Terraform | IaC, modules, multi-environnement |
| Phase 4 | AWS Production | VPC, IAM, ECS, RDS, HA |
| Phase 5 | Kubernetes/EKS | K8s, Helm, ArgoCD, GitOps |
| Phase 6 | Observabilite | Prometheus, Grafana, alerting, SLO |

## Criteres de validation de la phase

### Niveau minimum (Job Ready - Junior)

- [ ] **Architecture** : Capable de produire un plan de migration documente
- [ ] **ADR** : 5 ADR rediges avec justifications claires
- [ ] **Post-mortem** : Un post-mortem complet avec 5 Whys
- [ ] **Runbooks** : 5 runbooks operationnels prets a l'emploi
- [ ] **Questions** : Repondre a 80% des questions techniques sans aide
- [ ] **System Design** : Dessiner une architecture en 45 minutes
- [ ] **Portfolio** : Au moins 2 projets complets sur GitHub
- [ ] **CV** : CV optimise et profil LinkedIn a jour
- [ ] **Certification** : Plan d'etude en cours pour SAA-C03

### Niveau avance (Job Ready - Mid-Level)

- [ ] Tous les criteres Junior valides
- [ ] **Architecture** : Inclure estimations de couts detaillees
- [ ] **Runbooks** : Ajouter des scripts d'automatisation
- [ ] **System Design** : Inclure trade-offs detailles et alternatives
- [ ] **Portfolio** : 3 projets complets avec documentation professionnelle
- [ ] **Certification** : SAA-C03 passe ou en cours de passage
- [ ] **Entretiens** : 2+ mock interviews realises avec feedback

### Niveau expert (Job Ready - Senior)

- [ ] Tous les criteres Mid-Level valides
- [ ] **Architecture** : Revue par un pair avec feedback integre
- [ ] **Incident** : Processus d'incident complet simule en equipe
- [ ] **Portfolio** : Projets avec des contributions open-source
- [ ] **Certification** : DOP-C02 en preparation
- [ ] **Mentorat** : Aider d'autres apprenants dans les phases 1-6

## Methodologie de travail

### Pour chaque module

1. **Lire la theorie** dans le README.md du module
2. **Faire les exercices** dans l'ordre
3. **Comparer** avec les templates et exemples fournis
4. **Iterer** en ameliorant vos productions
5. **Faire relire** par un pair si possible

### Bonnes pratiques

```
+----------------------------------+------------------------------------------+
| Faire                            | Ne pas faire                             |
+----------------------------------+------------------------------------------+
| Personnaliser les templates      | Copier-coller sans adapter               |
| Pratiquer a voix haute           | Seulement lire les reponses              |
| Faire relire par des pairs       | Travailler en isolation                  |
| Iterer sur les documents         | Considerer la 1ere version comme finale  |
| Utiliser des vrais projets       | Inventer de l'experience fictive         |
| Quantifier les resultats         | Rester vague ("ameliore les perfs")      |
+----------------------------------+------------------------------------------+
```

## Ressources transversales

### Livres recommandes

- **"The Phoenix Project"** - Gene Kim (comprendre DevOps en contexte)
- **"Site Reliability Engineering"** - Google (reference SRE)
- **"System Design Interview"** - Alex Xu (preparation system design)
- **"Designing Data-Intensive Applications"** - Martin Kleppmann (fondamentaux)
- **"The DevOps Handbook"** - Gene Kim et al. (methodologie)

### Communautes

- **DevOps France** - Meetups et conferences
- **AWS User Group France** - Communaute AWS francophone
- **KCD France** - Kubernetes Community Days
- **Devoxx France** - Conference developpeurs (track DevOps)

### Plateformes de pratique

- **A Cloud Guru / Pluralsight** - Labs AWS pratiques
- **KodeKloud** - Labs Kubernetes
- **Tutorials Dojo** - Practice exams AWS
- **Pramp** - Mock interviews gratuits

## Metriques de succes

A la fin de cette phase, vous devez pouvoir repondre "oui" a toutes ces questions :

```
[ ] Puis-je expliquer l'architecture d'un systeme distribue en 5 minutes ?
[ ] Puis-je rediger un ADR clair en 30 minutes ?
[ ] Puis-je gerer un incident P1 en suivant un processus structure ?
[ ] Puis-je repondre a des questions techniques Docker/K8s/Terraform/AWS ?
[ ] Puis-je dessiner un system design en 45 minutes au tableau ?
[ ] Puis-je presenter mon portfolio en 10 minutes de facon convaincante ?
[ ] Puis-je expliquer chaque ligne de mon CV avec des exemples concrets ?
[ ] Puis-je negocier un salaire en connaissant le marche ?
```

---

**Courage, c'est la derniere ligne droite ! Chaque exercice de cette phase vous
rapproche directement de votre premier poste DevOps.**
