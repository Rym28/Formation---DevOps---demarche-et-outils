#!/bin/bash
# Le socle du poste de développement : les mêmes outils pour toute l'équipe
set -e
# 1. Met à jour la liste des logiciels disponibles
apt-get update
# 2. Installe Git et le client PostgreSQL (psql)
apt-get install -y git postgresql-client
# 3. Affiche les versions installées, pour vérifier
echo "Socle prêt"
git --version
psql --version
