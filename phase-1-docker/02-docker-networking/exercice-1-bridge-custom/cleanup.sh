#!/bin/bash
# Nettoie les conteneurs et réseaux créés par setup.sh
set -uo pipefail

echo "=== Arrêt et suppression des conteneurs ==="
docker rm -f nginx app db 2>/dev/null || true

echo "=== Suppression des réseaux ==="
docker network rm frontend-net backend-net 2>/dev/null || true

echo "=== Nettoyage terminé ==="
