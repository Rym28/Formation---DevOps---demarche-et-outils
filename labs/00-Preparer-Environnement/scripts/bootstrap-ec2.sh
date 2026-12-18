#!/bin/bash
# ==============================================================================
# Poste de travail « bootstrap » de la formation MG708 (EC2, Ubuntu 24.04)
#
# Installe : Docker, AWS CLI, Ansible, Terraform, Vagrant, Node.js (Hubot), Trivy, jq, micro,
# clone le dépôt de la formation et crée les commandes serveurs, trafic et arret.
#
# Identifiants AWS : aucun à copier. L'instance porte le rôle IAM « LabInstanceProfile »
# du Learner Lab ; l'AWS CLI l'utilise automatiquement.
#
# Lancement : automatique au premier démarrage (launch-bootstrap.sh, Atelier 00).
# Relançable à la main, chaque outil déjà présent est sauté :
#   sudo bash ~/formation/labs/00-Preparer-Environnement/scripts/bootstrap-ec2.sh
# ==============================================================================
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "À lancer avec sudo." >&2; exit 1; }

USER_NAME="ubuntu"
USER_HOME="/home/${USER_NAME}"
REPO_URL="${REPO_URL:-https://github.com/Rym28/Formation---DevOps---demarche-et-outils.git}"
REPO_DIR="${USER_HOME}/formation"
LAB_DIR="${REPO_DIR}/labs/00-Preparer-Environnement"
TRIVY_VERSION="0.76.2"
NODE_MAJOR="22"
LOG="/var/log/bootstrap-ec2.log"

exec > >(tee -a "$LOG") 2>&1
export DEBIAN_FRONTEND=noninteractive
APT="apt-get -o DPkg::Lock::Timeout=300"
step() { printf '\n==> [%s/6] %s\n' "$1" "$2"; }
[ "$(uname -m)" = x86_64 ] || { echo "Architecture non prise en charge : $(uname -m)" >&2; exit 1; }

# ------------------------------------------------------------------------------
step 1 "Paquets Ubuntu : Ansible, jq, git, micro"
# ------------------------------------------------------------------------------
hostnamectl set-hostname bootstrap
$APT update -q
$APT install -y -q ca-certificates curl gnupg lsb-release unzip jq git openssh-client ansible micro xz-utils apache2-utils
install -m 0755 -d /etc/apt/keyrings
CODENAME="$(lsb_release -cs)"

# ------------------------------------------------------------------------------
step 2 "Docker, Vagrant et Terraform"
# ------------------------------------------------------------------------------
curl -fsSL --retry 3 https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu ${CODENAME} stable" >/etc/apt/sources.list.d/docker.list
curl -fsSL --retry 3 https://apt.releases.hashicorp.com/gpg | gpg --dearmor --yes -o /etc/apt/keyrings/hashicorp.gpg
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com ${CODENAME} main" >/etc/apt/sources.list.d/hashicorp.list
$APT update -q
$APT install -y -q docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin vagrant terraform
systemctl enable --now docker
usermod -aG docker "$USER_NAME"
# Le registre GitLab de l'usine refuse les attestations ajoutées par défaut par Docker récent
grep -q '^BUILDX_NO_DEFAULT_ATTESTATIONS=' /etc/environment || echo 'BUILDX_NO_DEFAULT_ATTESTATIONS=1' >>/etc/environment

# ------------------------------------------------------------------------------
step 3 "AWS CLI, Node.js ${NODE_MAJOR} et Trivy ${TRIVY_VERSION}"
# ------------------------------------------------------------------------------
TMP="$(mktemp -d)"
if ! command -v aws >/dev/null; then
  curl -fsSL --retry 3 https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip -o "$TMP/aws.zip"
  unzip -q "$TMP/aws.zip" -d "$TMP" && "$TMP/aws/install" --update
fi
if ! command -v node >/dev/null; then
  NODE="$(curl -fsSL --retry 3 "https://nodejs.org/dist/latest-v${NODE_MAJOR}.x/SHASUMS256.txt" | grep -o 'node-v[0-9.]*-linux-x64\.tar\.xz' | head -1)"
  curl -fsSL --retry 3 "https://nodejs.org/dist/latest-v${NODE_MAJOR}.x/${NODE}" | tar -xJ -C /usr/local --strip-components=1 --no-same-owner
fi
if ! command -v trivy >/dev/null; then
  curl -fsSL --retry 3 "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_Linux-64bit.deb" -o "$TMP/trivy.deb"
  dpkg -i "$TMP/trivy.deb" >/dev/null
fi
rm -rf "$TMP"

# ------------------------------------------------------------------------------
step 4 "Dépôt de la formation et commandes serveurs, trafic, arret"
# ------------------------------------------------------------------------------
[ -d "${REPO_DIR}/.git" ] || git clone -q --depth 1 "$REPO_URL" "$REPO_DIR"
ln -sfn "${REPO_DIR}/labs" "${USER_HOME}/labs"
for c in serveurs trafic arret; do
  printf '#!/bin/bash\nexec bash %s "$@"\n' "${LAB_DIR}/scripts/$c" >"/usr/local/bin/$c"
  chmod 0755 "/usr/local/bin/$c"
done

# ------------------------------------------------------------------------------
step 5 "Réglages de l'utilisateur ${USER_NAME}"
# ------------------------------------------------------------------------------
mkdir -p "${USER_HOME}/.aws" "${USER_HOME}/.config/micro"
printf '[default]\nregion = us-east-1\noutput = table\n' >"${USER_HOME}/.aws/config"
# micro : un texte collé garde son indentation, Tab insère 2 espaces (YAML refuse les tabulations)
printf '{\n  "autoindent": false,\n  "autoclose": false,\n  "tabsize": 2,\n  "tabstospaces": true\n}\n' >"${USER_HOME}/.config/micro/settings.json"
grep -q "usine.env" "${USER_HOME}/.bashrc" || echo "[ -f ${LAB_DIR}/usine.env ] && . ${LAB_DIR}/usine.env" >>"${USER_HOME}/.bashrc"
chown -R "${USER_NAME}:${USER_NAME}" "$REPO_DIR" "${USER_HOME}/.aws" "${USER_HOME}/.config" "${USER_HOME}/.bashrc"
chown -h "${USER_NAME}:${USER_NAME}" "${USER_HOME}/labs"

# ------------------------------------------------------------------------------
step 6 "Vérification des outils"
# ------------------------------------------------------------------------------
docker --version; docker compose version; aws --version
ansible --version | sed -n 1p
su - "$USER_NAME" -c "vagrant --version"
terraform version | sed -n 1p
echo "node $(node --version)"; trivy --version | sed -n 1p

echo ""
echo "==> Environnement prêt. Journal complet : ${LOG}"
