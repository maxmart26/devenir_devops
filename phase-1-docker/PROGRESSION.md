# Suivi de progression — Phase 1

Coche chaque item quand il est complété. Sois honnête avec toi-même.

## Module 01 — Multi-stage builds

- [ ] README lu et compris
- [ ] Exercice 1 — Go multi-stage (image < 15MB)
- [ ] Exercice 2 — Node.js multi-stage (image < 200MB)
- [ ] Exercice 3 — Python multi-stage (image < 100MB)
- [ ] Je sais expliquer le layer caching
- [ ] Je sais expliquer CMD vs ENTRYPOINT
- [ ] Je sais expliquer COPY vs ADD

## Module 02 — Docker Networking

- [ ] README lu et compris
- [ ] Exercice 1 — Bridge custom (scripts setup/verify/cleanup)
- [ ] Exercice 2 — Multi-network Compose
- [ ] Je sais expliquer bridge default vs custom
- [ ] Je sais que la résolution DNS = nom du service dans Compose

## Module 03 — Docker Compose avancé

- [ ] README lu et compris
- [ ] Exercice 1 — Stack complète 5 services
- [ ] Exercice 2 — Profiles dev/prod
- [ ] Exercice 3 — Healthchecks et résilience
- [ ] Je sais utiliser depends_on avec condition: service_healthy
- [ ] Je sais utiliser les profiles
- [ ] Je sais utiliser les override files

## Module 04 — Sécurité des images

- [ ] README lu et compris
- [ ] Exercice 1 — User non-root
- [ ] Exercice 2 — Scan Trivy
- [ ] Exercice 3 — Image Distroless
- [ ] Je ne commite JAMAIS de secrets dans une image
- [ ] Je peux obtenir 0 CRITICAL sur un scan Trivy

## Module 05 — Volumes & Persistance

- [ ] README lu et compris
- [ ] Exercice 1 — PostgreSQL persistant
- [ ] Exercice 2 — Backup et restore
- [ ] Je connais la différence entre bind mount et named volume
- [ ] Je sais résoudre les problèmes de permissions

## Module 06 — Debug de conteneurs

- [ ] README lu et compris
- [ ] Exercice 1 — OOMKilled diagnostiqué et documenté
- [ ] Exercice 2 — DNS failure résolu
- [ ] Exercice 3 — Permissions corrigées
- [ ] Exercice 4 — Build optimisé (< 10s rebuild)
- [ ] Je connais les exit codes importants (0, 1, 137, 143)
- [ ] Je sais utiliser docker logs, inspect, exec, stats

## Module 07 — Docker Registry & ECR

- [ ] README lu et compris
- [ ] Exercice 1 — Registry local fonctionnel
- [ ] Exercice 2 — Scripts ECR documentés
- [ ] Je sais push/pull vers un registry
- [ ] Je connais les lifecycle policies

## Mini-projet — Microservices

- [ ] Architecture 5 services fonctionnelle
- [ ] Makefile complet
- [ ] Tests d'intégration passent
- [ ] Images optimisées (< 200MB)
- [ ] Aucun conteneur root
- [ ] Documentation README

## Projet final — URL Shortener

- [ ] App fonctionnelle end-to-end
- [ ] Redis cache opérationnel
- [ ] Nginx rate limiting
- [ ] Multi-stage builds
- [ ] Sécurité (non-root, scan, .dockerignore)
- [ ] Données persistantes
- [ ] Backup fonctionnel
- [ ] README professionnel
- [ ] Poussé sur GitHub
- [ ] `git clone` + `make up` → ça marche

---

## Quand passer à la Phase 2 ?

Tu es prêt quand :
- Tous les items ci-dessus sont cochés
- Tu peux écrire un Dockerfile multi-stage de mémoire
- Tu peux configurer un Docker Compose sans regarder la doc
- Tu peux debugger un conteneur en < 5 minutes
- Le projet URL Shortener est sur GitHub

**Date de début Phase 1** : ____/____/________
**Date de fin Phase 1**   : ____/____/________
