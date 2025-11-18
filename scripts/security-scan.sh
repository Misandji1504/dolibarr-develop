#!/bin/bash
echo "=== Scan de sécurité avec Trivy ==="

# Scanner l'image Docker
docker-compose build
trivy image dolibarr-devsecops-app:latest

# Scanner les dépendances PHP
if [ -f "composer.lock" ]; then
    trivy fs --security-checks vuln .
fi