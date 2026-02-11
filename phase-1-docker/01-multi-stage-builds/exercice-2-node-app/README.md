# Exercice 2 — Multi-stage build Node.js

## Objectif

Créer une API REST Express.js, la containeriser avec un multi-stage build.
**Image finale < 200MB.**

## Instructions

### Étape 1 — Initialiser le projet

```bash
cd exercice-2-node-app
npm init -y
npm install express
npm install --save-dev jest
```

Crée `server.js` :

```javascript
const express = require('express');
const app = express();
const port = process.env.PORT || 8080;

app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    timestamp: new Date().toISOString(),
    version: '1.0.0',
    uptime: process.uptime()
  });
});

app.get('/', (req, res) => {
  res.json({
    message: 'Hello from Node.js multi-stage build!'
  });
});

app.get('/users', (req, res) => {
  res.json([
    { id: 1, name: 'Alice' },
    { id: 2, name: 'Bob' },
    { id: 3, name: 'Charlie' }
  ]);
});

const server = app.listen(port, () => {
  console.log(`Server running on port ${port}`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM received, shutting down gracefully...');
  server.close(() => {
    console.log('Server closed');
    process.exit(0);
  });
});

module.exports = app;
```

Crée `server.test.js` :

```javascript
const app = require('./server');

// Simple smoke test
test('health endpoint returns ok', async () => {
  // On vérifie juste que le module se charge correctement
  expect(app).toBeDefined();
});
```

### Étape 2 — Dockerfile SANS multi-stage

Crée `Dockerfile.bad` :

```dockerfile
FROM node:20
WORKDIR /app
COPY . .
RUN npm install
EXPOSE 8080
CMD ["node", "server.js"]
```

```bash
docker build -f Dockerfile.bad -t node-api:bad .
docker images node-api:bad
# Résultat : ~1GB+
```

### Étape 3 — Dockerfile multi-stage (à toi de jouer)

Contraintes :

**Stage 1 — `deps`** : installer les dépendances
- Base : `node:20-alpine`
- Copier `package.json` et `package-lock.json` UNIQUEMENT
- `npm ci --only=production` (install propre, prod uniquement)

**Stage 2 — `test`** (optionnel mais recommandé) :
- Base : `node:20-alpine`
- Copier tout le code + `node_modules` du stage deps
- Installer aussi les devDependencies
- Lancer les tests

**Stage 3 — `runtime`** : image finale
- Base : `node:20-alpine`
- Créer un user non-root avec `addgroup` + `adduser`
- Copier `node_modules` depuis le stage `deps`
- Copier le code source (seulement les fichiers nécessaires)
- Définir `NODE_ENV=production`
- `USER` non-root
- `HEALTHCHECK`
- `CMD`

### Étape 4 — .dockerignore

```
node_modules
npm-debug.log
.git
*.md
Dockerfile*
docker-compose.yml
.env
.nyc_output
coverage
.vscode
```

**Important** : le `node_modules` dans le `.dockerignore` est crucial. Sans ça, Docker envoie ton `node_modules` local (potentiellement différent de Linux) au daemon.

### Étape 5 — Build et vérification

```bash
docker build -t node-api:v1 .
docker images node-api
docker run -d --name node-api -p 8081:8080 node-api:v1
curl http://localhost:8081/
curl http://localhost:8081/health
curl http://localhost:8081/users

# Vérifier le user
docker exec node-api whoami

# Vérifier que NODE_ENV est production
docker exec node-api env | grep NODE_ENV

docker stop node-api && docker rm node-api
```

## Critères de réussite

- [ ] Image finale < 200MB
- [ ] `node_modules` ne contient PAS les devDependencies
- [ ] `NODE_ENV=production` est défini
- [ ] Process non-root
- [ ] Healthcheck configuré
- [ ] `.dockerignore` exclut `node_modules`
- [ ] Le rebuild après un changement de code est rapide (cache des deps)

## Points d'attention Node.js

### npm install vs npm ci

```bash
npm install    # Résout les dépendances, peut modifier package-lock.json
npm ci         # Install EXACTEMENT ce qui est dans package-lock.json, plus rapide, reproductible
```

**Toujours `npm ci` en Docker.** C'est reproductible et plus rapide.

### Graceful shutdown

Le `SIGTERM` handling dans le code est important. Sans ça, Docker envoie un SIGTERM, attend 10s, puis SIGKILL. Si ton app ne gère pas SIGTERM, les connexions en cours sont coupées brutalement.

### Signal PID 1

Si tu utilises `CMD ["node", "server.js"]`, node est PID 1 et reçoit les signaux directement. Si tu utilises `CMD node server.js` (forme shell), c'est `/bin/sh` qui est PID 1 et les signaux ne sont pas transmis. **Toujours utiliser la forme exec (avec les crochets).**

## Bonus

- [ ] Ajouter un stage de test qui bloque le build si les tests échouent
- [ ] Utiliser `dumb-init` ou `tini` comme init process (gestion propre des signaux)
- [ ] Comparer la taille avec `node:20-slim` vs `node:20-alpine`
