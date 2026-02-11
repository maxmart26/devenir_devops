#!/bin/bash
# Exercice 1 — Bridge custom et isolation réseau
# Ce script crée l'architecture réseau et lance les conteneurs
set -euo pipefail

echo "=== Nettoyage préventif ==="
docker rm -f nginx app db 2>/dev/null || true
docker network rm frontend-net backend-net 2>/dev/null || true

echo "=== Création des réseaux ==="
docker network create frontend-net
docker network create backend-net
echo "Réseaux créés."

echo "=== Lancement des conteneurs ==="
# Nginx sur frontend-net
docker run -d --name nginx --network frontend-net -p 8080:80 nginx:alpine
echo "nginx lancé sur frontend-net"

# App sur frontend-net (sera aussi connecté à backend-net)
docker run -d --name app --network frontend-net alpine sleep 3600
docker network connect backend-net app
echo "app lancé sur frontend-net + backend-net"

# DB sur backend-net uniquement
docker run -d --name db --network backend-net alpine sleep 3600
echo "db lancé sur backend-net"

echo ""
echo "=== Architecture ==="
echo "frontend-net : nginx, app"
echo "backend-net  : app, db"
echo ""
echo "Lance ./verify.sh pour vérifier l'isolation."
