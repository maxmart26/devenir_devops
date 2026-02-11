# 05 — Volumes & Persistance

## Théorie

### Le problème

Par défaut, tout ce qu'un conteneur écrit dans son filesystem est perdu quand le conteneur est supprimé. C'est un problème pour :
- Les bases de données (données perdues)
- Les fichiers uploadés par les utilisateurs
- Les logs
- Les fichiers de cache

### Les 3 types de stockage Docker

```
┌─────────────────────────────────────────────────────────┐
│                    CONTENEUR                             │
│                                                          │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │
│  │ Bind Mount  │  │Named Volume │  │   tmpfs      │     │
│  │             │  │             │  │              │     │
│  │ ./data:/data│  │ pgdata:/var │  │ tmpfs:/tmp   │     │
│  │             │  │   /lib/pg   │  │              │     │
│  └──────┬──────┘  └──────┬──────┘  └──────────────┘     │
│         │                │          (en mémoire,         │
│         │                │           pas sur disque)     │
└─────────┼────────────────┼──────────────────────────────┘
          │                │
          ▼                ▼
    ┌───────────┐   ┌───────────────┐
    │ Dossier   │   │ Docker volume │
    │ sur le    │   │ /var/lib/     │
    │ host      │   │ docker/       │
    │ (tu le    │   │ volumes/      │
    │ contrôles)│   │ (Docker le    │
    │           │   │  gère)        │
    └───────────┘   └───────────────┘
```

| Type | Usage | Persistance | Performance |
|------|-------|-------------|-------------|
| **Bind mount** | Dev (hot reload du code) | Oui (dossier host) | Variable |
| **Named volume** | Prod (BDD, données) | Oui (géré par Docker) | Optimale |
| **tmpfs** | Cache temporaire, secrets runtime | Non (en RAM) | Très rapide |

### Bind mounts vs Named volumes

```yaml
# BIND MOUNT — le dossier host est monté directement
# Utilisé en dev pour le hot reload
volumes:
  - ./src:/app/src              # chemin relatif host : chemin conteneur
  - /home/user/data:/data       # chemin absolu aussi possible
  - ./config.yml:/app/config.yml:ro  # :ro = read-only

# NAMED VOLUME — géré par Docker
# Utilisé en prod pour les données persistantes
volumes:
  - pgdata:/var/lib/postgresql/data
  - redis-data:/data

# Déclaration des volumes nommés
volumes:
  pgdata:
    driver: local
  redis-data:
    driver: local
```

**Quand utiliser quoi** :
- **Bind mount** : code source en dev (hot reload), fichiers de config
- **Named volume** : données de BDD, fichiers uploadés, tout ce qui doit persister
- **tmpfs** : fichiers temporaires, cache, secrets temporaires

### Permissions des volumes

Le problème le plus fréquent :
```
Error: EACCES: permission denied, open '/data/file.txt'
```

Le conteneur tourne avec un user (ex: UID 1001) mais le volume appartient à un autre user (ex: UID 0 = root).

**Solutions** :

```dockerfile
# Solution 1 — S'assurer que le user a les droits
RUN mkdir -p /data && chown -R appuser:appgroup /data
VOLUME /data
USER appuser

# Solution 2 — Utiliser le même UID que l'host (dev)
# docker run -u $(id -u):$(id -g) -v ./data:/data app
```

```yaml
# Solution dans Compose — init container pattern
services:
  init-permissions:
    image: alpine
    command: chown -R 1001:1001 /data
    volumes:
      - app-data:/data
    # Ce service fait son job et s'arrête

  app:
    image: mon-app
    user: "1001:1001"
    volumes:
      - app-data:/data
    depends_on:
      init-permissions:
        condition: service_completed_successfully
```

### Backup de volumes

```bash
# Backup d'un volume dans un tar
docker run --rm \
  -v pgdata:/source:ro \
  -v $(pwd)/backups:/backup \
  alpine tar czf /backup/pgdata-$(date +%Y%m%d).tar.gz -C /source .

# Restore d'un tar dans un volume
docker run --rm \
  -v pgdata:/target \
  -v $(pwd)/backups:/backup \
  alpine sh -c "cd /target && tar xzf /backup/pgdata-20240101.tar.gz"
```

---

## Exercices

### Exercice 1 — PostgreSQL avec données persistantes

Dossier : `exercice-1-postgres-persistent/`

#### Objectif

Prouver que les données survivent à la destruction du conteneur.

#### Instructions

1. Crée un `docker-compose.yml` avec PostgreSQL :
```yaml
services:
  postgres:
    image: postgres:16-alpine
    environment:
      POSTGRES_USER: myuser
      POSTGRES_PASSWORD: mypassword
      POSTGRES_DB: mydb
    volumes:
      - pgdata:/var/lib/postgresql/data
      - ./init.sql:/docker-entrypoint-initdb.d/init.sql  # script d'init
    ports:
      - "5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U myuser -d mydb"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  pgdata:
```

2. Crée un `init.sql` :
```sql
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users (name, email) VALUES
    ('Alice', 'alice@example.com'),
    ('Bob', 'bob@example.com');
```

3. Lance et vérifie :
```bash
docker compose up -d

# Attends que postgres soit healthy
docker compose ps

# Insère des données supplémentaires
docker compose exec postgres psql -U myuser -d mydb -c \
    "INSERT INTO users (name, email) VALUES ('Charlie', 'charlie@example.com');"

# Vérifie
docker compose exec postgres psql -U myuser -d mydb -c "SELECT * FROM users;"
# Doit afficher 3 users (Alice, Bob, Charlie)
```

4. Détruis et recrée :
```bash
# Arrête et supprime les conteneurs (MAIS PAS les volumes)
docker compose down

# Recrée
docker compose up -d

# Vérifie que les données sont toujours là
docker compose exec postgres psql -U myuser -d mydb -c "SELECT * FROM users;"
# Doit TOUJOURS afficher 3 users (y compris Charlie ajouté manuellement)
```

5. Teste la perte de données :
```bash
# Supprime AVEC les volumes
docker compose down -v

# Recrée
docker compose up -d

# Vérifie
docker compose exec postgres psql -U myuser -d mydb -c "SELECT * FROM users;"
# Seulement 2 users (Alice et Bob du init.sql) — Charlie est perdu !
```

#### Critères de réussite

- [ ] Les données persistent après `docker compose down`
- [ ] Les données sont perdues après `docker compose down -v`
- [ ] Le `init.sql` s'exécute au premier lancement
- [ ] Le `init.sql` ne se ré-exécute PAS si le volume existe déjà

---

### Exercice 2 — Backup et Restore automatisé

Dossier : `exercice-2-backup-restore/`

#### Objectif

Créer un système de backup/restore pour PostgreSQL conteneurisé.

#### Instructions

1. Reprends le Compose de l'exercice 1

2. Crée un script `backup.sh` :
```bash
#!/bin/bash
# Backup PostgreSQL dans un conteneur Docker Compose
set -euo pipefail

BACKUP_DIR="./backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="backup_${TIMESTAMP}.sql.gz"

mkdir -p "$BACKUP_DIR"

echo "Starting backup..."
docker compose exec -T postgres pg_dump -U myuser -d mydb | gzip > "${BACKUP_DIR}/${BACKUP_FILE}"

echo "Backup completed: ${BACKUP_DIR}/${BACKUP_FILE}"
echo "Size: $(du -h "${BACKUP_DIR}/${BACKUP_FILE}" | cut -f1)"

# Garder seulement les 7 derniers backups
ls -t "${BACKUP_DIR}"/backup_*.sql.gz | tail -n +8 | xargs -r rm
echo "Old backups cleaned up. Keeping last 7."
```

3. Crée un script `restore.sh` :
```bash
#!/bin/bash
# Restore PostgreSQL depuis un backup
set -euo pipefail

BACKUP_FILE=$1

if [ -z "$BACKUP_FILE" ]; then
    echo "Usage: ./restore.sh <backup_file>"
    echo "Available backups:"
    ls -la ./backups/
    exit 1
fi

if [ ! -f "$BACKUP_FILE" ]; then
    echo "Error: File $BACKUP_FILE not found"
    exit 1
fi

echo "WARNING: This will overwrite the current database!"
read -p "Continue? (y/N) " confirm
if [ "$confirm" != "y" ]; then
    echo "Aborted."
    exit 0
fi

echo "Restoring from $BACKUP_FILE..."
gunzip -c "$BACKUP_FILE" | docker compose exec -T postgres psql -U myuser -d mydb

echo "Restore completed."
```

4. Teste le cycle complet :
```bash
# Setup
docker compose up -d

# Ajoute des données
docker compose exec postgres psql -U myuser -d mydb -c \
    "INSERT INTO users (name, email) VALUES ('Test', 'test@example.com');"

# Backup
chmod +x backup.sh restore.sh
./backup.sh

# Supprime les données
docker compose exec postgres psql -U myuser -d mydb -c "DELETE FROM users WHERE name='Test';"

# Vérifie la suppression
docker compose exec postgres psql -U myuser -d mydb -c "SELECT * FROM users;"

# Restore
./restore.sh ./backups/backup_XXXXXXXX_XXXXXX.sql.gz

# Vérifie la restauration
docker compose exec postgres psql -U myuser -d mydb -c "SELECT * FROM users;"
# "Test" doit être revenu
```

5. Ajoute le backup dans le Compose (optionnel, avec cron) :
```yaml
  backup:
    image: postgres:16-alpine
    volumes:
      - ./backups:/backups
    environment:
      PGHOST: postgres
      PGUSER: myuser
      PGPASSWORD: mypassword
      PGDATABASE: mydb
    entrypoint: /bin/sh
    command: -c 'while true; do pg_dump | gzip > /backups/backup_$$(date +%Y%m%d_%H%M%S).sql.gz; echo "Backup done"; sleep 3600; done'
    depends_on:
      postgres:
        condition: service_healthy
    profiles: ["backup"]
```

#### Critères de réussite

- [ ] `backup.sh` crée un fichier compressé dans `./backups/`
- [ ] `restore.sh` restaure correctement les données
- [ ] La rotation des backups fonctionne (garde les 7 derniers)
- [ ] Le cycle backup → destroy → restore fonctionne de bout en bout
