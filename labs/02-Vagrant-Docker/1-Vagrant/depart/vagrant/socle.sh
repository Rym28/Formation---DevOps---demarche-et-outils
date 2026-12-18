#!/bin/bash
# Le socle du poste de développement : les mêmes outils, dans les mêmes versions, pour toute l'équipe
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -q >/dev/null
apt-get install -y -q git postgresql-client >/dev/null 2>&1
echo "Socle prêt : $(git --version), $(psql --version)"
