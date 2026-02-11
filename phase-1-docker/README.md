# Phase 1 — Docker & Conteneurisation avancée

**Durée estimée** : 6 semaines (semaines 1-6)
**Prérequis** : Linux, Git, Bash
**Objectif** : Maîtriser Docker à un niveau production

---

## Progression

```
Semaine 1-2 : Multi-stage builds + optimisation images
Semaine 2-3 : Networking + Compose avancé
Semaine 3-4 : Sécurité + volumes + debug
Semaine 4-5 : Mini-projet microservices
Semaine 5-6 : Projet réel URL Shortener
```

## Structure du dossier

```
phase-1-docker/
├── 01-multi-stage-builds/     ← Optimiser tes images (< 30MB)
├── 02-docker-networking/      ← Comprendre les réseaux Docker
├── 03-docker-compose-avance/  ← Stacks multi-services production
├── 04-securite-images/        ← Images sécurisées, scan Trivy
├── 05-volumes-persistance/    ← Données persistantes, backups
├── 06-debug-conteneurs/       ← Résoudre les problèmes courants
├── 07-docker-registry-ecr/    ← Push vers un registry (ECR)
├── mini-projet-microservices/ ← Mini-projet d'intégration
└── projet-url-shortener/      ← Projet portfolio réel
```

## Comment utiliser ce dossier

1. **Lis le README.md** de chaque sous-dossier — il contient la théorie
2. **Fais les exercices** dans l'ordre — chaque dossier `exercice-*` a ses instructions
3. **Ne passe pas au suivant** tant que l'exercice n'est pas terminé et fonctionnel
4. **Commite ton travail** à chaque exercice terminé — ton historique Git est ton journal de bord

## Critères de validation Phase 1

À la fin de cette phase tu dois pouvoir :

- [ ] Écrire un multi-stage build qui produit une image < 30MB
- [ ] Configurer un Docker Compose avec 5+ services, healthchecks, réseaux isolés
- [ ] Lancer `docker compose up` et que tout fonctionne sans intervention
- [ ] Scanner une image avec Trivy et obtenir 0 vulnérabilité CRITICAL
- [ ] Debugger un conteneur en CrashLoopBackOff en < 5 minutes
- [ ] Expliquer la différence entre CMD et ENTRYPOINT
- [ ] Expliquer le layer caching et l'optimiser
- [ ] Gérer des volumes persistants avec backup/restore

## Commandes Docker à connaître par coeur

```bash
# Build
docker build -t app:v1 .
docker build -t app:v1 --no-cache .
docker build -t app:v1 --target builder .     # build un stage spécifique

# Run
docker run -d --name app -p 8080:8080 app:v1
docker run -it --rm app:v1 /bin/sh            # shell interactif
docker run --memory=256m --cpus=0.5 app:v1    # limiter les ressources

# Debug
docker logs app
docker logs -f app                             # follow
docker logs --tail 100 app                     # dernières 100 lignes
docker exec -it app /bin/sh                    # entrer dans le conteneur
docker inspect app                             # détails complets
docker stats                                   # CPU/RAM en temps réel
docker top app                                 # processus dans le conteneur

# Images
docker images
docker image prune -a                          # supprimer les images non utilisées
docker history app:v1                          # voir les layers

# Réseau
docker network ls
docker network create mon-reseau
docker network inspect mon-reseau

# Volumes
docker volume ls
docker volume create mon-volume
docker volume inspect mon-volume

# Compose
docker compose up -d
docker compose down
docker compose down -v                         # supprime aussi les volumes
docker compose logs -f service-name
docker compose ps
docker compose exec service-name /bin/sh
docker compose build --no-cache
```
