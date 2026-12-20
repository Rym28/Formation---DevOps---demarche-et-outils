# ==============================================================================
# MG708 : commande « atelier » (chargée par usine.env, donc par ~/.bashrc)
#
#   atelier 04      prépare l'Atelier 04, quel que soit le point de départ
#
# Ateliers 01-4, 02, 03, 04 : le dépôt ~/padel365, sur la branche de départ de l'atelier.
# Ateliers 01-1 à 01-3, 05, 06, 07 : un dossier de travail (~/atelier-05), avec les fichiers de départ.
# La commande crée aussi ce que l'atelier suppose déjà là : serveurs EC2, socle, Padel365 déployée.
# Relancée, elle met de côté l'essai précédent et repart de zéro.
# C'est une fonction (et non un script) : elle change de dossier et définit des variables.
# ==============================================================================

atelier() {
  local n="${1:-}" labs=~/formation/labs d
  case "$n" in
    1|01|1-1|01-1) n=01-1 ;; 1-2|01-2) n=01-2 ;; 1-3|01-3) n=01-3 ;; 1-4|01-4) n=01-4 ;; 2|02) n=02 ;; 2bis|02bis|02-bis) n=02-bis ;; 3|03) n=03 ;;
    4|04) n=04 ;; 5|05) n=05 ;; 6|06) n=06 ;; 7|07) n=07 ;;
    *) echo "Usage : atelier <numéro>   (01-1, 01-2, 01-3, 01-4, 02, 02-bis, 03, 04, 05, 06, 07)"; return 1 ;;
  esac
  git -C ~/formation pull -q --ff-only 2>/dev/null && . "$labs/00-Preparer-Environnement/scripts/atelier.bash"
  echo "==> Atelier $n : préparation"

  # Ces ateliers travaillent dans ~/padel365, sur une branche de départ
  case "$n" in
    01-4) _atelier_padel365 pratique-3.1-depart || return 1 ;;
    02)   _atelier_padel365 main || return 1
          cp "$labs"/02-Usine-*/depart/gitlab-ci.yml .gitlab-ci.yml && echo "    Pipeline à compléter : .gitlab-ci.yml" ;;
    02-bis) _atelier_git; return ;;
    03)   _atelier_padel365 pratique-iac-depart || return 1; _atelier_terraform || return 1; _atelier_personnel terraform
          _atelier_simplifier; cd terraform || return 1 ;;
    04)   # Machines de l'Atelier 03 présentes et dépôt encore sur sa branche : on garde tout tel quel
          if _atelier_machines_existent && case "$(git -C ~/padel365 branch --show-current)" in pratique-iac-depart|pratique-ansible-depart) true ;; *) false ;; esac; then
            cd ~/padel365 || return 1; echo "    Machines de l'Atelier 03 trouvées : dépôt laissé tel quel."
          else _atelier_padel365 pratique-ansible-depart || return 1; fi
          _atelier_machines || return 1; cd ansible || return 1 ;;
  esac
  case "$n" in 01-4|02|03|04) echo "==> Prêt pour l'Atelier $n (dossier : $(pwd))"; return 0 ;; esac

  # Ateliers propres à MG708 : un dossier de travail neuf, l'essai précédent est gardé
  d=~/atelier-$n
  if [ -e "$d" ]; then
    local vieux; vieux="$d-essai-$(date +%d-%Hh%Mm%S)"
    if [ "$n" = 01-1 ]; then (cd "$d" 2>/dev/null && vagrant destroy -f >/dev/null 2>&1); fi
    if [ "$n" = 06 ]; then docker compose -p elk down -v --remove-orphans >/dev/null 2>&1; fi
    cd ~ && mv "$d" "$vieux" && echo "    Essai précédent mis de côté : $vieux"
  fi
  mkdir -p "$d" && cd "$d" || return 1
  case "$n" in
    01-1) cp -r "$labs"/01-*/1-Vagrant/depart/vagrant/. .
          # La machine de base, une fois pour toutes : elle remplace la « box » que Vagrant téléchargerait
          docker build -q -t padel365/poste .base >/dev/null || { echo "Machine de base impossible à préparer : relancez la commande."; return 1; } ;;
    01-2) _atelier_port_8080; _atelier_liberer; cp -r "$labs"/01-*/2-Premiere-Image/depart/. . ; _atelier_adresse ;;
    01-3) _atelier_port_8080; _atelier_liberer; cp -r "$labs"/01-*/3-Docker-Compose/depart/. . ; _atelier_compose; _atelier_adresse ;;
    05) _atelier_ansible; cp -r "$labs"/05-*/depart/. . ; rm -f secrets.yml ~/.secrets-padel365.yml
        _atelier_serveurs || return 1; _atelier_socle || return 1; _atelier_vider ;;
    06) _atelier_port_8080; _atelier_ansible; cp -r "$labs"/06-*/depart/. .
        _atelier_serveurs || return 1; _atelier_socle || return 1; _atelier_deployee || return 1; _atelier_kibana
        (docker compose pull --quiet >/dev/null 2>&1 &); echo "    Images d'ELK : téléchargement lancé en arrière-plan." ;;
    07) _atelier_ansible; cp -r "$labs"/07-*/depart/. . ; chmod +x robot
        _atelier_serveurs || return 1; _atelier_socle || return 1; _atelier_deployee || return 1
        npm install --silent --no-fund --no-audit >/dev/null 2>&1 || { echo "Installation du robot impossible : relancez la commande."; return 1; }
        echo "    Robot installé." ;;
  esac
  echo "==> Prêt pour l'Atelier $n (dossier : $(pwd))"
}

# Padel365 clonée depuis GitLab, placée sur la branche de départ de l'atelier
_atelier_padel365() {
  local branche="$1"
  [ -n "${GITLAB_URL:-}" ] || { echo "GITLAB_URL est vide : fermez puis rouvrez le terminal bootstrap."; return 1; }
  # Le jeton est demandé une fois, puis gardé en mémoire 10 heures (jamais sur le disque)
  git config --global credential.helper 'cache --timeout=36000'
  if [ ! -d ~/padel365/.git ]; then
    echo "    Git demande votre identifiant GitLab, puis votre jeton (rien ne s'affiche)."
    git clone -q "$GITLAB_URL/padel365/padel365.git" ~/padel365 || { echo "Clonage impossible : vérifiez votre identifiant et votre jeton."; return 1; }
  fi
  cd ~/padel365 || return 1
  git fetch -q origin --prune || { echo "git fetch impossible : vérifiez votre jeton."; return 1; }
  # Modifications en cours rangées, jamais perdues (git stash list). Jamais les fichiers locaux de
  # Terraform : sans l'état (*.tfstate), Terraform perd la trace des machines de l'Atelier 03.
  local garder=(':(exclude,glob)**/*.tfstate' ':(exclude,glob)**/*.tfstate.*' ':(exclude,glob)**/*.tfplan' \
                ':(exclude,glob)**/.terraform/**' ':(exclude,glob)**/.terraform.lock.hcl')
  if [ -n "$(git status --porcelain -- . "${garder[@]}")" ]; then
    git stash push -q -u -m "avant atelier" -- . "${garder[@]}" && echo "    Vos modifications en cours sont rangées : git stash list"
  fi
  git switch -q "$branche" 2>/dev/null || git switch -q -c "$branche" "origin/$branche" || return 1
  git merge -q --ff-only "origin/$branche" 2>/dev/null || echo "    La branche $branche contient vos propres commits : elle n'est pas réalignée."
  echo "    Branche : $branche"
}

# Kibana (Atelier 06) et Padel365 (Atelier 01) utilisent tous deux le port 8080 de bootstrap
_atelier_port_8080() {
  docker compose -p elk stop >/dev/null 2>&1
  docker compose -p padel365 stop >/dev/null 2>&1
  return 0
}

# Les fichiers Ansible communs, l'inventaire et le coffre
_atelier_ansible() {
  cp -r ~/formation/labs/commun/ansible/. .
  # Mot de passe du coffre : tiré au hasard, propre à ce poste
  [ -f ~/.vault-pass ] || (umask 077; openssl rand -hex 16 > ~/.vault-pass)
  cp ~/.vault-pass .vault-pass && chmod 600 .vault-pass
  # Le coffre de l'Atelier 05 s'il est rempli et chiffré, sinon celui d'un atelier précédent
  if head -1 ~/atelier-05/secrets.yml 2>/dev/null | grep -q '^$ANSIBLE_VAULT'; then cp ~/atelier-05/secrets.yml secrets.yml
  elif [ -f ~/.secrets-padel365.yml ]; then cp ~/.secrets-padel365.yml secrets.yml; fi
  return 0
}

# Les deux serveurs EC2 (recette et production), créés s'ils manquent
_atelier_serveurs() {
  echo "    Serveurs EC2 : vérification (2 minutes s'il faut les créer)."
  serveurs creer || return 1
  serveurs inventaire > inventaire
}

# Le socle (Atelier 04), appliqué s'il manque
_atelier_socle() {
  if ansible serveurs -m ansible.builtin.command -a "docker compose version" -b >/dev/null 2>&1; then
    echo "    Socle déjà en place."
  else
    echo "    Socle absent : application (2 à 3 minutes)."
    ansible-playbook ~/formation/labs/commun/ansible/socle.yml >/tmp/socle.log 2>&1 || { tail -20 /tmp/socle.log; echo "    Socle en échec : relancez la commande."; return 1; }
  fi
}

# Atelier 05 : serveurs sans application (la base d'un essai précédent garderait son ancien mot de passe)
_atelier_vider() {
  ansible serveurs -b -m ansible.builtin.shell \
    -a "if [ -f /opt/padel365/compose.yaml ]; then cd /opt/padel365 && docker compose --profile outils down -v --remove-orphans; rm -rf /opt/padel365; fi" >/dev/null 2>&1
  echo "    Serveurs prêts, sans application."
}

# Le coffre secrets.yml : repris de l'Atelier 05, sinon demandé
_atelier_secrets() {
  [ -f secrets.yml ] && return 0
  local u j
  read -rp  "    Votre identifiant GitLab : " u
  read -rsp "    Votre jeton GitLab (rien ne s'affiche) : " j; echo
  (umask 077; printf 'registre_utilisateur: "%s"\nregistre_jeton: "%s"\ndb_mot_de_passe: "%s"\n' "$u" "$j" "$(openssl rand -hex 12)" > secrets.yml)
  ansible-vault encrypt secrets.yml >/dev/null && cp secrets.yml ~/.secrets-padel365.yml
}

# Padel365 déployée en recette et en production (Atelier 05)
_atelier_deployee() {
  local e v
  _atelier_secrets || return 1
  for e in recette production; do
    v=1.4.1; [ "$e" = production ] && v=1.4.0
    if [ "$(_version "$e")" = "$v" ]; then echo "    Padel365 $v tourne déjà en $e."; continue; fi
    echo "    Déploiement de Padel365 $v en $e (1 à 2 minutes)."
    ansible-playbook deployer.yml -e cible=$e -e version=$v >/tmp/deployer.log 2>&1 \
      || { grep -A6 -m1 'fatal' /tmp/deployer.log; rm -f ~/.secrets-padel365.yml; echo "    Déploiement en échec (jeton GitLab incorrect ?) : relancez la commande."; return 1; }
  done
}

# Version en service dans un environnement, lue par /api/version
_version() { curl -s -m 3 "http://$(adresse "$1")/api/version" | jq -r '.commit // empty' 2>/dev/null; }

# adresse recette : l'IP privée du serveur, lue dans l'inventaire du dossier courant
adresse() { awk -v n="padel365-$1" '$1 == n { sub("ansible_host=", "", $2); print $2 }' inventaire; }

# Atelier 06 : identifiant et mot de passe de Kibana
_atelier_kibana() {
  local mdp; mdp="$(openssl rand -hex 5)"
  htpasswd -nbB padel "$mdp" > elk/acces/mots-de-passe
  local ip; ip="$(curl -s -m 5 https://checkip.amazonaws.com)"
  printf 'Kibana       : http://%s:8080\nIdentifiant  : padel\nMot de passe : %s\n' "$ip" "$mdp" > kibana.txt
  sed 's/^/    /' kibana.txt
  echo "    (à relire avec : cat ~/atelier-06/kibana.txt)"
}

# Ateliers 01-2 et 01-3 : un essai précédent est effacé, pour libérer le port 8080
_atelier_liberer() {
  DB_PASSWORD=x docker compose -p padel365 down -v --remove-orphans >/dev/null 2>&1
  docker rm -f accueil >/dev/null 2>&1
}
_atelier_adresse() { # le port 8080 de bootstrap est ouvert dès sa création, par launch-bootstrap.sh
  echo "    Adresse pour votre navigateur : http://$(curl -s -m 5 https://checkip.amazonaws.com):8080"
}
_atelier_compose() {
  # Le registre et un mot de passe tiré au hasard, lus par compose.yaml
  printf 'REGISTRE=%s\nDB_PASSWORD=%s\n' "$REGISTRE" "$(openssl rand -hex 8)" > .env
}

# Atelier 03 : les trous les plus techniques sont remplis d'avance, il en reste six
_atelier_simplifier() {
  sed -i 's/= ???  # un nombre/= number/; s/= ???  # un texte/= string/; s/= "???" # la taille t3.small/= "t3.small"/' terraform/variables.tf
  sed -i -E 's/^(  ami +=) \?\?\? +/\1 data.aws_ami.ubuntu.id /; s/^(  key_name +=) \?\?\? +/\1 aws_key_pair.formation.key_name /' terraform/main.tf
  sed -i 's/\[\*\]\.???/[*].public_ip/' terraform/outputs.tf
}

# Ateliers 03 et 04 : la clé SSH des machines et les deux valeurs personnelles de Terraform, lues
# automatiquement dans personnel.auto.tfvars. Ce fichier reste sur bootstrap (exclu de Git).
_atelier_personnel() {
  local dossier="$1" exclus=~/padel365/.git/info/exclude
  [ -f ~/.ssh/padel365 ] || ssh-keygen -q -t ed25519 -f ~/.ssh/padel365 -N "" -C "padel365"
  grep -qx personnel.auto.tfvars "$exclus" 2>/dev/null || echo personnel.auto.tfvars >> "$exclus"
  printf 'cle_ssh_publique = "%s"\ncidr_admin       = "%s/32"\n' "$(cat ~/.ssh/padel365.pub)" "$(curl -s -m 5 https://checkip.amazonaws.com)" > "$dossier/personnel.auto.tfvars"
}

# Ateliers 03 et 04 : une paire de clés « padel365-dev » laissée chez AWS par un essai dont l'état
# Terraform est perdu bloquerait la création (InvalidKeyPair.Duplicate). On la retire seulement si
# Terraform ne la connaît pas et qu'aucune machine ne l'utilise.
_atelier_cle_orpheline() {
  local cle=padel365-dev
  aws ec2 describe-key-pairs --region us-east-1 --key-names "$cle" >/dev/null 2>&1 || return 0
  terraform -chdir=$HOME/padel365/terraform state list 2>/dev/null | grep -q '^aws_key_pair\.' && return 0
  [ -z "$(aws ec2 describe-instances --region us-east-1 --filters "Name=key-name,Values=$cle" \
      "Name=instance-state-name,Values=pending,running,stopping,stopped" --query 'Reservations[].Instances[].InstanceId' --output text)" ] || return 0
  aws ec2 delete-key-pair --region us-east-1 --key-name "$cle" >/dev/null && echo "    Paire de clés $cle d'un essai précédent retirée d'AWS."
}

# Atelier 03 : un essai précédent a laissé des machines ? On propose de les supprimer pour repartir de zéro
# (sinon le plan de l'exercice 3 afficherait « No changes » au lieu de « 9 to add »).
_atelier_terraform() {
  _atelier_machines_existent || { _atelier_cle_orpheline; return 0; }
  local r
  read -rp "    Des machines d'un essai précédent existent. Les supprimer pour repartir de zéro ? (o/N) " r
  case "$r" in o|O|oui) ;; *) echo "    Machines gardées."; return 0 ;; esac
  # Vos fichiers viennent d'être rangés (git stash) : on détruit avec le code complet de la solution
  # (branche pratique-ansible-depart) et votre état Terraform, sans toucher à vos fichiers.
  local w; w=$(mktemp -d)
  git archive origin/pratique-ansible-depart terraform | tar -x -C "$w" || return 1
  _atelier_personnel "$w/terraform"
  cp terraform/.terraform.lock.hcl "$w/terraform/" 2>/dev/null
  echo "    Suppression des machines (2 minutes)."
  if TF_DATA_DIR="$HOME/padel365/terraform/.terraform" terraform -chdir="$w/terraform" destroy -auto-approve -input=false \
       -var-file=formation.tfvars -state="$HOME/padel365/terraform/terraform.tfstate" >/dev/null; then
    echo "    Machines supprimées."; rm -rf "$w"
  else
    echo "    Suppression impossible : demandez au formateur (dossier gardé : $w)."; return 1
  fi
}

# Atelier 04 : les machines de l'Atelier 03 existent-elles (état Terraform avec des adresses) ?
_atelier_machines_existent() {
  [ -f ~/padel365/terraform/terraform.tfstate ] && terraform -chdir=$HOME/padel365/terraform output ips 2>/dev/null | grep -q '[0-9]\.'
}

# Atelier 04 : valeurs personnelles de Terraform, puis machines créées si besoin
_atelier_machines() {
  _atelier_personnel terraform
  if _atelier_machines_existent; then
    # Après une nuit d'arrêt, AWS a donné de nouvelles adresses publiques : l'état est mis à jour
    terraform -chdir=terraform apply -refresh-only -auto-approve -input=false -var-file=formation.tfvars >/dev/null 2>&1 \
      || echo "    Adresses non actualisées : si une machine ne répond pas, voyez l'indice UNREACHABLE."
    _atelier_adresses; return 0
  fi
  echo "    Atelier 03 non fait : création des deux machines avec la solution Terraform (2 minutes)."
  terraform -chdir=terraform init -input=false >/dev/null || return 1
  _atelier_cle_orpheline
  terraform -chdir=terraform apply -auto-approve -input=false -var-file=formation.tfvars >/dev/null || return 1
  _atelier_adresses
}
_atelier_adresses() {
  echo "    Adresses de vos machines :"
  terraform -chdir=terraform output -json ips | jq -r '.[]' | sed 's/^/      /'
}

# Atelier 02 bis : repartir de zéro. L'ancien dossier ~/padel365 est mis de côté (rien n'est perdu)
# et vos deux branches de l'essai précédent sont supprimées de GitLab.
_atelier_git() {
  local p d w
  read -rp "    Votre prénom, comme dans vos branches (integration-<prenom>) : " p
  [ -n "$p" ] || { echo "    Prénom vide : rien n'est fait."; return 1; }
  w=$(mktemp -d); git -C "$w" init -q
  for b in "integration-$p" "feature/version-$p"; do
    git -C "$w" push -q "$GITLAB_URL/padel365/padel365.git" --delete "$b" 2>/dev/null && echo "    Branche $b supprimée de GitLab."
  done
  rm -rf "$w"
  if [ -d ~/padel365 ]; then
    d=~/padel365-essai-$(date +%Hh%M); mv ~/padel365 "$d" && echo "    Ancien dossier mis de côté : $d"
  fi
  cd ~ || return 1
  echo "==> Prêt pour l'Atelier 02 bis : reprenez à l'étape 2 (le clone)."
}
