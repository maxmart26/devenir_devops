#!/bin/bash
# Vérifie l'isolation réseau entre les conteneurs
set -uo pipefail

PASS=0
FAIL=0

check() {
    local description=$1
    local expected=$2  # "success" ou "fail"
    local result

    shift 2
    if "$@" > /dev/null 2>&1; then
        result="success"
    else
        result="fail"
    fi

    if [ "$result" = "$expected" ]; then
        echo "  PASS: $description"
        PASS=$((PASS + 1))
    else
        echo "  FAIL: $description (expected $expected, got $result)"
        FAIL=$((FAIL + 1))
    fi
}

echo "=== Tests d'isolation réseau ==="
echo ""

echo "--- Depuis app ---"
check "app → nginx (même réseau frontend)" "success" \
    docker exec app ping -c 1 -W 2 nginx

check "app → db (même réseau backend)" "success" \
    docker exec app ping -c 1 -W 2 db

echo ""
echo "--- Depuis nginx ---"
check "nginx → app (même réseau frontend)" "success" \
    docker exec nginx ping -c 1 -W 2 app

check "nginx → db (réseaux DIFFÉRENTS, doit échouer)" "fail" \
    docker exec nginx ping -c 1 -W 2 db

echo ""
echo "--- Depuis db ---"
check "db → app (même réseau backend)" "success" \
    docker exec db ping -c 1 -W 2 app

check "db → nginx (réseaux DIFFÉRENTS, doit échouer)" "fail" \
    docker exec db ping -c 1 -W 2 nginx

echo ""
echo "=== Résultats : $PASS passed, $FAIL failed ==="

if [ "$FAIL" -eq 0 ]; then
    echo "Tous les tests passent. L'isolation fonctionne correctement."
else
    echo "Des tests ont échoué. Vérifie la configuration réseau."
    exit 1
fi
