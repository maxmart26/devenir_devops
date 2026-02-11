# 06 — Debug de conteneurs

## Théorie

### La boîte à outils de debug

```bash
# NIVEAU 1 — Les logs
docker logs <container>                  # tous les logs
docker logs -f <container>               # follow (temps réel)
docker logs --tail 50 <container>        # dernières 50 lignes
docker logs --since 5m <container>       # depuis 5 minutes
docker compose logs -f                   # tous les services
docker compose logs -f app postgres      # services spécifiques

# NIVEAU 2 — L'état du conteneur
docker ps                                # conteneurs running
docker ps -a                             # tous (y compris stoppés)
docker inspect <container>               # JSON complet du conteneur
docker inspect --format='{{.State.Status}}' <container>  # un champ précis
docker inspect --format='{{.State.ExitCode}}' <container>
docker inspect --format='{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' <container>

# NIVEAU 3 — Entrer dans le conteneur
docker exec -it <container> /bin/sh      # shell
docker exec -it <container> /bin/bash    # si bash est dispo
docker exec <container> env              # voir les variables d'env
docker exec <container> cat /etc/hosts   # résolution DNS
docker exec <container> wget -q -O- http://localhost:8080/health  # test interne

# NIVEAU 4 — Ressources
docker stats                             # CPU, RAM, réseau en temps réel
docker stats --no-stream                 # snapshot unique
docker top <container>                   # processus dans le conteneur
docker system df                         # espace disque Docker

# NIVEAU 5 — Réseau
docker network ls                        # lister les réseaux
docker network inspect <network>         # détails d'un réseau (conteneurs connectés)
docker exec <container> ping <autre-container>   # test connectivité
docker exec <container> nslookup <autre-container>  # test DNS
docker exec <container> wget -q --spider http://<service>:8080  # test HTTP

# NIVEAU 6 — Image et layers
docker history <image>                   # voir les layers
docker image inspect <image>             # détails de l'image
docker diff <container>                  # fichiers modifiés dans le conteneur
```

### Les exit codes courants

| Exit code | Signification | Cause probable |
|-----------|---------------|----------------|
| 0 | Succès | Le process s'est terminé normalement |
| 1 | Erreur générale | Bug dans l'app, dépendance manquante |
| 126 | Permission denied | Le binaire n'est pas exécutable |
| 127 | Command not found | Le binaire n'existe pas dans l'image |
| 137 | OOMKilled (SIGKILL) | Limite mémoire dépassée |
| 139 | Segfault (SIGSEGV) | Bug mémoire dans l'app |
| 143 | SIGTERM | Docker a arrêté le conteneur (graceful) |

### Les états d'un conteneur

```
Created → Running → (Paused) → Stopped → Removed
                ↓
          OOMKilled (exit 137)
          CrashLoopBackOff (restart en boucle)
```

### Debug d'un conteneur qui ne démarre pas

Le conteneur crash immédiatement → tu ne peux pas `exec` dedans.

```bash
# Solution 1 — Lire les logs
docker logs <container>

# Solution 2 — Overrider la commande pour garder le conteneur vivant
docker run -it --entrypoint /bin/sh <image>
# Maintenant tu es dans le conteneur, tu peux investiguer

# Solution 3 — Inspecter l'exit code
docker inspect --format='{{.State.ExitCode}}' <container>
docker inspect --format='{{.State.OOMKilled}}' <container>

# Solution 4 — Lancer avec plus de détails
docker run --rm -e DEBUG=true <image>
```

### Debug réseau entre conteneurs

```bash
# Le conteneur A ne peut pas joindre le conteneur B

# 1. Vérifier qu'ils sont sur le même réseau
docker inspect <containerA> --format='{{json .NetworkSettings.Networks}}' | jq
docker inspect <containerB> --format='{{json .NetworkSettings.Networks}}' | jq

# 2. Tester la résolution DNS
docker exec <containerA> nslookup <containerB>

# 3. Tester la connectivité
docker exec <containerA> ping -c 3 <containerB>

# 4. Tester le port
docker exec <containerA> wget -q --spider http://<containerB>:8080

# 5. Vérifier que le service écoute sur 0.0.0.0 (pas 127.0.0.1)
docker exec <containerB> netstat -tlnp
# Si le service écoute sur 127.0.0.1, il n'est accessible QUE depuis le conteneur lui-même
```

---

## Exercices

Chaque exercice simule un problème réel. Tu dois identifier la cause et la corriger.

### Exercice 1 — OOMKilled

Dossier : `exercice-1-oomkilled/`

#### Scénario

Un conteneur redémarre en boucle. Les devs disent "ça marche sur ma machine".

#### Instructions

1. Crée `stress-app.py` :
```python
# Cette app simule une fuite mémoire
import time

data = []

print("App starting...")

while True:
    # Alloue 10MB toutes les secondes
    data.append("X" * 10_000_000)
    print(f"Memory usage: ~{len(data) * 10}MB")
    time.sleep(1)
```

2. Crée un `Dockerfile` :
```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY stress-app.py .
CMD ["python", "-u", "stress-app.py"]
```

3. Crée un `docker-compose.yml` avec une limite mémoire :
```yaml
services:
  leaky-app:
    build: .
    deploy:
      resources:
        limits:
          memory: 64M
    restart: on-failure:3
```

4. Lance et observe :
```bash
docker compose up
# Observe les logs — l'app va crasher avec OOMKilled

# Dans un autre terminal :
docker compose ps
# Le service va restart en boucle puis s'arrêter (max 3 restarts)

docker inspect $(docker compose ps -q leaky-app) --format='{{.State.OOMKilled}}'
# true
```

5. **Diagnostic** — Réponds dans `DIAGNOSTIC.md` :
   - Quel est l'exit code ?
   - Comment tu identifies un OOMKill ?
   - Quelles sont les solutions possibles ? (liste au moins 3)
   - Quelle est la bonne solution dans ce cas ?

6. **Correction** — Corrige le problème (dans ce cas, la "fuite mémoire" est volontaire, donc augmenter la limite ou fixer l'app)

#### Critères de réussite

- [ ] Tu sais identifier un OOMKill
- [ ] Tu sais lire l'exit code 137
- [ ] Le diagnostic est documenté
- [ ] Tu connais la commande `docker stats` pour monitorer la RAM

---

### Exercice 2 — DNS Failure

Dossier : `exercice-2-dns-failure/`

#### Scénario

L'app ne peut pas se connecter à la base de données. Erreur : "could not resolve hostname".

#### Instructions

1. Crée un `docker-compose.yml` avec un bug volontaire :
```yaml
services:
  app:
    image: alpine
    command: sh -c "while true; do wget -q -O- http://database:5432 && echo 'OK' || echo 'FAIL'; sleep 5; done"
    # Bug : pas de réseau spécifié, ou mauvais nom de service

  postgres:
    image: postgres:16-alpine
    environment:
      POSTGRES_PASSWORD: secret
    # Le service s'appelle "postgres", mais l'app cherche "database"
```

2. Lance et observe l'erreur

3. **Diagnostic** — Utilise tes outils de debug pour identifier le problème :
```bash
docker compose exec app nslookup database    # que se passe-t-il ?
docker compose exec app nslookup postgres    # et là ?
docker network inspect <network_name>        # quels conteneurs sont dessus ?
```

4. **Correction** — Corrige le problème de 2 manières différentes :
   - Solution A : changer le nom du service dans le Compose
   - Solution B : utiliser un alias réseau (`network aliases`)

5. Documente dans `DIAGNOSTIC.md`

#### Critères de réussite

- [ ] Tu sais utiliser `nslookup` dans un conteneur
- [ ] Tu comprends que le nom DNS = le nom du service dans Compose
- [ ] Tu connais les network aliases

---

### Exercice 3 — Problème de permissions

Dossier : `exercice-3-permissions/`

#### Scénario

L'app crash avec "Permission denied" quand elle essaie d'écrire dans un volume.

#### Instructions

1. Crée une app qui écrit dans un fichier :
```python
# writer.py
import time
import os

DATA_DIR = "/data"
os.makedirs(DATA_DIR, exist_ok=True)

counter = 0
while True:
    filepath = f"{DATA_DIR}/output.txt"
    try:
        with open(filepath, "a") as f:
            f.write(f"Line {counter}\n")
        print(f"Wrote line {counter} to {filepath}")
    except PermissionError as e:
        print(f"PERMISSION ERROR: {e}")
        print(f"Current user: uid={os.getuid()}, gid={os.getgid()}")
        print(f"Directory owner: {os.stat(DATA_DIR).st_uid}:{os.stat(DATA_DIR).st_gid}")
        print(f"Directory permissions: {oct(os.stat(DATA_DIR).st_mode)}")
    counter += 1
    time.sleep(2)
```

2. Crée un Dockerfile avec un user non-root :
```dockerfile
FROM python:3.12-slim
RUN adduser --disabled-password --uid 1001 appuser
WORKDIR /app
COPY writer.py .
USER appuser
CMD ["python", "-u", "writer.py"]
```

3. Crée un Compose avec un volume :
```yaml
services:
  writer:
    build: .
    volumes:
      - app-data:/data
volumes:
  app-data:
```

4. Lance et observe l'erreur de permission

5. **Diagnostic** :
```bash
docker compose logs writer
# Permission denied

docker compose exec writer id
# uid=1001 mais le volume appartient à root

docker compose exec writer ls -la /data
# drwxr-xr-x root root /data → l'user 1001 ne peut pas écrire
```

6. **Correction** — Propose et implémente 3 solutions différentes :
   - Solution A : `chown` dans le Dockerfile (avant `USER`)
   - Solution B : init container qui fixe les permissions
   - Solution C : monter le volume avec les bonnes permissions

7. Documente quelle solution est la meilleure et pourquoi dans `DIAGNOSTIC.md`

---

### Exercice 4 — Build lent (optimisation)

Dossier : `exercice-4-build-lent/`

#### Scénario

Le build Docker prend 3+ minutes à chaque changement de code. L'équipe se plaint.

#### Instructions

1. Crée un projet Node.js avec un Dockerfile non optimisé :
```dockerfile
FROM node:20
WORKDIR /app
COPY . .
RUN npm install
RUN npm run build
EXPOSE 3000
CMD ["node", "dist/server.js"]
```

Crée `package.json` :
```json
{
  "name": "slow-build",
  "version": "1.0.0",
  "scripts": {
    "build": "echo 'building...' && sleep 2",
    "start": "node server.js"
  },
  "dependencies": {
    "express": "^4.18.0",
    "lodash": "^4.17.21",
    "axios": "^1.6.0",
    "moment": "^2.30.0"
  }
}
```

Crée `server.js` :
```javascript
const express = require('express');
const app = express();
app.get('/', (req, res) => res.json({ status: 'ok' }));
app.listen(3000, () => console.log('Server running'));
```

2. Mesure le temps de build initial :
```bash
time docker build -t app:slow .
```

3. Change une ligne dans `server.js` et rebuild :
```bash
time docker build -t app:slow .
# Note : npm install se relance ENTIÈREMENT même si les dépendances n'ont pas changé
```

4. **Optimise** le Dockerfile en appliquant :
   - `.dockerignore` (exclure `node_modules`)
   - Layer caching (copier `package*.json` avant le code)
   - Multi-stage build
   - Image alpine
   - `npm ci` au lieu de `npm install`

5. Mesure le nouveau temps de build :
```bash
# Premier build (cache vide)
time docker build --no-cache -t app:fast .

# Rebuild après changement de code uniquement
# (modifier server.js)
time docker build -t app:fast .
# Le npm install doit être CACHÉ → build en quelques secondes
```

6. Documente dans `OPTIMIZATION.md` :
   - Temps avant optimisation
   - Temps après optimisation
   - Chaque optimisation appliquée et son impact

#### Critères de réussite

- [ ] Build initial < 30 secondes
- [ ] Rebuild après changement de code < 10 secondes (cache deps)
- [ ] Image finale < 200MB (vs ~1GB avant)
- [ ] Les optimisations sont documentées
