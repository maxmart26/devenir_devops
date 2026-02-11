# 02 — Docker Networking

## Théorie

### Les types de réseaux Docker

```
┌─────────────────────────────────────────────────────────────┐
│                        HOST                                  │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              docker0 (bridge par défaut)             │    │
│  │         172.17.0.0/16 — NE PAS UTILISER             │    │
│  └─────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌──────────────────────┐  ┌──────────────────────────┐    │
│  │  bridge custom       │  │  bridge custom            │    │
│  │  "frontend-net"      │  │  "backend-net"            │    │
│  │  172.18.0.0/16       │  │  172.19.0.0/16            │    │
│  │                      │  │                            │    │
│  │  ┌─────┐  ┌─────┐  │  │  ┌─────┐  ┌─────┐        │    │
│  │  │nginx│  │ app │  │  │  │ app │  │ db  │        │    │
│  │  └─────┘  └──┬──┘  │  │  └──┬──┘  └─────┘        │    │
│  │              │      │  │     │                      │    │
│  └──────────────┼──────┘  └─────┼──────────────────────┘    │
│                 │               │                            │
│                 └───────────────┘                            │
│              le conteneur "app" est sur                      │
│              les DEUX réseaux                                │
└─────────────────────────────────────────────────────────────┘
```

| Type | Usage | DNS interne | Isolation |
|------|-------|-------------|-----------|
| `bridge` (défaut) | Conteneurs isolés sur une même machine | NON (seulement par IP) | Basique |
| `bridge` (custom) | **Production** — conteneurs qui communiquent | OUI (par nom) | Bonne |
| `host` | Performance réseau maximale (pas de NAT) | N/A | Aucune |
| `none` | Conteneur sans réseau | N/A | Totale |
| `overlay` | Communication entre conteneurs sur plusieurs machines (Swarm) | OUI | Bonne |

### Bridge par défaut vs Bridge custom

**Bridge par défaut (`docker0`)** :
- Créé automatiquement
- Pas de résolution DNS par nom de conteneur
- Tous les conteneurs sont dessus par défaut
- **Ne jamais l'utiliser en production**

**Bridge custom** :
- Résolution DNS automatique (conteneur accessible par son nom)
- Isolation : seuls les conteneurs sur le même réseau se voient
- Un conteneur peut être sur plusieurs réseaux

```bash
# Créer un réseau custom
docker network create mon-reseau

# Lancer un conteneur sur ce réseau
docker run -d --name app --network mon-reseau nginx

# Lancer un autre conteneur et pinguer par nom
docker run --rm --network mon-reseau alpine ping -c 3 app
# Fonctionne ! "app" est résolu en IP automatiquement

# Sur le bridge par défaut ça ne fonctionne PAS :
docker run -d --name app2 nginx
docker run --rm alpine ping -c 3 app2
# ERREUR : bad address 'app2'
```

### Port mapping

```bash
# -p HOST:CONTENEUR
docker run -p 8080:80 nginx       # localhost:8080 → conteneur:80
docker run -p 127.0.0.1:8080:80   # seulement accessible en local
docker run -p 8080-8090:80-90     # range de ports
docker run -P nginx               # ports aléatoires (voir avec docker ps)
```

### Communication inter-conteneurs

```
Même réseau → par nom DNS (recommandé)
Réseaux différents → impossible (isolation)
Réseaux différents + conteneur sur les deux → possible via le conteneur passerelle
```

---

## Exercices

### Exercice 1 — Bridge custom et isolation

Dossier : `exercice-1-bridge-custom/`

#### Objectif

Prouver que les réseaux custom isolent les conteneurs et fournissent la résolution DNS.

#### Instructions

1. Crée deux réseaux : `frontend-net` et `backend-net`

2. Lance 3 conteneurs :
   - `nginx` sur `frontend-net` (port 8080:80)
   - `app` sur `frontend-net` ET `backend-net` (utilise `alpine` avec `sleep 3600`)
   - `db` sur `backend-net` uniquement (utilise `alpine` avec `sleep 3600`)

3. Vérifie :
   - Depuis `app` → peut ping `nginx` (même réseau frontend)
   - Depuis `app` → peut ping `db` (même réseau backend)
   - Depuis `nginx` → ne peut PAS ping `db` (réseaux différents)
   - Depuis `db` → ne peut PAS ping `nginx` (réseaux différents)

4. Crée un script `setup.sh` qui fait tout le setup

5. Crée un script `verify.sh` qui vérifie toutes les conditions

6. Crée un script `cleanup.sh` qui nettoie tout

#### Critères de réussite

- [ ] L'isolation est prouvée (nginx ne peut pas ping db)
- [ ] La résolution DNS fonctionne (ping par nom)
- [ ] Les scripts sont fonctionnels et documentés

### Exercice 2 — Multi-network avec Compose

Dossier : `exercice-2-multi-network-isolation/`

#### Objectif

Reproduire l'architecture réseau de l'exercice 1 mais avec Docker Compose.

#### Instructions

Crée un `docker-compose.yml` avec :

```yaml
# Structure attendue :
#
# Services :
#   nginx    → réseau frontend uniquement
#   app      → réseau frontend ET backend
#   db       → réseau backend uniquement
#
# Réseaux :
#   frontend:
#     driver: bridge
#   backend:
#     driver: bridge
#     internal: true    ← pas d'accès internet !
```

Points importants :
- Le réseau `backend` doit être `internal: true` (pas d'accès internet pour la BDD)
- Le service `app` doit être sur les deux réseaux
- Nginx doit exposer le port 8080

Vérifie :
```bash
docker compose up -d
docker compose exec nginx ping -c 1 app     # doit fonctionner
docker compose exec nginx ping -c 1 db      # doit échouer
docker compose exec db ping -c 1 google.com # doit échouer (internal network)
```

#### Critères de réussite

- [ ] Le Compose est fonctionnel
- [ ] L'isolation est correcte
- [ ] Le réseau backend n'a pas accès à internet
- [ ] La résolution DNS fonctionne entre services du même réseau
