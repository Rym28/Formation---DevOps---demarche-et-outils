# Atelier 04 : Préparer les serveurs avec Ansible

### Objectifs Pédagogiques :
* **Écrire** l'inventaire : la liste des serveurs à configurer.
* **Mesurer** le coût d'une installation à la main, avant de la confier à Ansible.
* **Réutiliser** le même playbook sur une nouvelle machine, sans rien réécrire.
* **Compléter** un playbook Ansible, l'**appliquer** et **prouver l'idempotence** : une seconde exécution ne change rien.
* **Détruire** l'environnement sans rien oublier.

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 4 · connaître les outils de gestion de configuration (chapitre 5, l'automatisation du provisioning).
* **[Atelier 03](../03-Cloud-Terraform/README.md) :** pas obligatoire. Vos deux machines `padel365-dev-1` et `padel365-dev-2` sont celles de l'Atelier 03 ; si elles n'existent pas, `atelier 04` les crée (étape 0).
* **Branche :** celle de l'Atelier 03 (`pratique-iac-depart`), ou `pratique-ansible-depart` si vous commencez ici. Le dossier `ansible/` est à compléter ici.
* **Coût :** l'exercice 4 ajoute une troisième machine ; le dernier exercice détruit toutes les machines : ne le sautez pas.
* Le libellé en gras au-dessus de chaque bloc indique le terminal et le **dossier** où vous placer.

</div>

<div class="admonition tip" markdown>
<p class="admonition-title"><strong>Avant de commencer</strong></p>

* Remplacez partout `<prenom>` par votre prénom, en minuscules et sans accent (exemple : `lea`).
* Dans CloudShell, collez avec `Ctrl+Maj+V` ; dans `micro`, `Ctrl+S` enregistre, `Ctrl+Q` quitte.

</div>

<div class="admonition info" markdown>
<p class="admonition-title"><strong>Un playbook Ansible en deux minutes</strong></p>

Un playbook est un fichier YAML (l'indentation compte : deux espaces par niveau). Il dit **sur quelles machines** agir et **quel état obtenir**, tâche par tâche :

```yaml
- name: Socle des machines         # un « play »
  hosts: nodes                     # sur quelles machines : un groupe de l'inventaire
  become: true                     # avec les droits administrateur (sudo)
  vars:
    admin: lea                     # une variable, réutilisée plus bas par {{ admin }}
  tasks:
    - name: Paquets de base        # une tâche = un module + l'état voulu
      ansible.builtin.apt:         # le module : gérer des paquets
        name: [curl, chrony]
        state: present             # l'état voulu : les paquets sont installés
```

`state` décrit l'**état voulu**, pas une action. Pour un paquet, `present` veut dire « il doit être installé » : s'il manque, Ansible l'installe (`changed`) ; s'il est déjà là, il ne fait rien (`ok`). Les autres valeurs : `absent` (il ne doit pas être là : Ansible le désinstalle) et `latest` (il doit être à la dernière version : Ansible le met à jour).

À chaque tâche, Ansible compare l'état voulu à la machine : `ok` (déjà conforme, rien à faire) ou `changed` (il a corrigé). C'est pourquoi relancer un playbook ne change rien.

</div>

---

## Étape 0 : Préparer le terminal `bootstrap`

**À faire :** ouvrez `bootstrap`, puis préparez l'atelier. Si vos machines de l'Atelier 03 existent, elles sont conservées ; sinon, la commande les crée pour vous.

**AWS CloudShell, dossier `~`**

```bash
# Ouvre un terminal sur la machine bootstrap (sortie : exit)
ssh bootstrap
```

**Terminal `bootstrap`, dossier `~`**

```bash
# Prépare l'atelier et se place dans le dossier ~/padel365/ansible
atelier 04
```

Résultat attendu : les adresses IP de vos deux machines, puis `Prêt pour l'Atelier 04`. **Notez les deux adresses.**

<details class="info" markdown>
<summary><strong>Que fait la commande <code>atelier 04</code> ?</strong></summary>

Elle rend l'atelier **indépendant des précédents** : vous pouvez le commencer même si vous n'avez pas fait les autres.

1. Elle met à jour le dépôt de la formation et clone Padel365 dans `~/padel365` s'il n'y est pas encore (Git demande alors votre identifiant GitLab, puis votre **jeton** comme mot de passe).
2. Elle range vos modifications en cours sans les perdre (`git stash list` pour les retrouver).
3. Si vos machines de l'Atelier 03 existent et que le dépôt est encore sur sa branche, elle ne touche à rien. Sinon, elle place le dépôt sur la branche `pratique-ansible-depart` : Terraform déjà complet, `ansible/` à compléter.
4. Si les machines n'existent pas, elle les crée avec Terraform. Puis elle affiche leurs adresses.

</details>

---

## Exercice 1 : L'inventaire, la liste des serveurs

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Terraform **crée**, Ansible **configure** : Ansible a seulement besoin des adresses des machines.
* L'**inventaire** est la liste des machines sur lesquelles Ansible agit, rangées en **groupes**.

</div>

**À faire :** créez le fichier `inventaire` à partir de l'exemple, remplacez les deux adresses par les vôtres, puis testez la connexion.

**Terminal `bootstrap`, dossier `~/padel365/ansible`**

```bash
# Part de l'exemple
cp inventaire.example inventaire
# Remplacez les deux adresses d'exemple par les vôtres, une par ligne (Ctrl+S, Ctrl+Q)
micro inventaire
# Teste la connexion à toutes les machines du groupe « nodes »
ansible nodes -m ping
```

Résultat attendu : `SUCCESS` et `ping: pong` pour chacune des deux machines.

![Sortie de ansible nodes -m ping : SUCCESS et ping: pong pour les deux machines](img/atelier02-ansible-ping.png)

<details class="tip" markdown>
<summary><strong>Indice : UNREACHABLE</strong></summary>

* Les machines finissent de démarrer : attendez une minute, puis recommencez.
* Une adresse est mal recopiée. Relancez `atelier 04` pour les afficher de nouveau ; elle ne change rien à vos fichiers.

</details>

---

## Exercice 2 : D'abord à la main

**Le but :** jouer l'administrateur d'avant Ansible, le temps de trois paquets. Cinq minutes, pas plus.

### Étape 1 : Installer trois paquets, à la main

**À faire :** connectez-vous à votre **première** machine, installez trois paquets, puis revenez sur `bootstrap`.

**Terminal `bootstrap`, dossier `~/padel365/ansible`**

```bash
# Vous voilà sur la machine (remplacez <ip1> ; à la question « Are you sure… », répondez yes)
ssh -i ~/.ssh/padel365 ubuntu@<ip1>
```

**Terminal `padel365-dev-1`** (l'invite affiche `ubuntu@ip-…`)

```bash
# Télécharge la liste à jour des paquets Ubuntu
sudo apt-get update
# Installe trois paquets : un client web, l'horloge exacte, un blocage des attaques par mot de passe
sudo apt-get install -y curl chrony fail2ban
# Retour sur bootstrap
exit
```

<details class="tip" markdown>
<summary><strong>Indice : « Could not get lock »</strong></summary>

La machine vient de démarrer et installe ses mises à jour : attendez une minute, puis relancez la même commande.

</details>

### Étape 2 : Et pour finir le socle ?

Vous avez fait la première ligne. Voici ce qu'il resterait à taper, **sur chaque machine**, pour l'administratrice `lea` de l'exemple. **Lisez-les seulement, ne les tapez pas.**

| À faire à la main | Commandes à taper | Nombre |
| :--- | :--- | ---: |
| Paquets de base : **fait** | `sudo apt-get update`<br>`sudo apt-get install -y curl chrony fail2ban` | 2 |
| Compte administrateur, avec les droits `sudo` | `sudo useradd -m -s /bin/bash lea`<br>`sudo usermod -aG sudo lea` | 2 |
| Sa clé SSH : le dossier, la clé collée à la main, le propriétaire, les droits | `sudo mkdir /home/lea/.ssh`<br>`sudo nano /home/lea/.ssh/authorized_keys`<br>`sudo chown -R lea: /home/lea/.ssh`<br>`sudo chmod 700 /home/lea/.ssh` | 4 |
| SSH sans mot de passe : modifier, vérifier, redémarrer | `sudo nano /etc/ssh/sshd_config`<br>`sudo sshd -t`<br>`sudo systemctl restart ssh` | 3 |
| Docker, et le compte dans son groupe | `sudo apt-get install -y docker.io`<br>`sudo usermod -aG docker lea` | 2 |
| **Total, pour une machine** | | **13** |

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Combien de commandes pour le socle sur **2** machines ? Sur **30** ?
2. Dans six mois, une machine se comporte différemment des autres. Comment savoir ce qui a été tapé dessus ?

</div>

---

## Exercice 3 : Compléter et appliquer le socle

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un playbook décrit un état voulu : relancé, il ne change rien (`changed=0`).
* Un **gestionnaire** (*handler*) ne s'exécute que si une tâche qui le prévient a réellement changé quelque chose.

</div>

### Étape 1 : Votre clé et votre compte

**À faire :** déposez votre clé **publique** là où le playbook la cherchera, à votre prénom.

**Terminal `bootstrap`, dossier `~/padel365/ansible`**

```bash
# Votre clé publique, nommée d'après votre prénom (jamais de clé privée ici)
cp ~/.ssh/padel365.pub cles/<prenom>.pub
```

**À faire :** ouvrez `socle.yml` (`micro socle.yml`) et complétez les cinq `???`. Le reste est écrit : lisez-le. La ligne `notify` **prévient** le gestionnaire (*handler*) qui porte ce nom, en bas du fichier, mais seulement si la tâche a changé quelque chose.

```yaml
- name: Socle des machines Padel365
  hosts: ???                       # le groupe de l'inventaire
  become: true                     # avec les droits administrateur (sudo)
  vars:
    admin: ???                     # votre prénom, en minuscules et sans accent

  tasks:
    - name: Paquets de base
      ansible.builtin.apt:
        name: [curl, chrony, fail2ban]
        state: ???                 # présents
        update_cache: true         # met à jour la liste des paquets…
        cache_valid_time: 3600     # … si elle a plus d'une heure
        lock_timeout: 300          # attend 5 min si apt est déjà occupé

    - name: Compte administrateur
      ansible.builtin.user:
        name: "{{ admin }}"
        groups: ???                # le groupe des administrateurs Ubuntu
        append: true               # sans perdre ses autres groupes
        shell: /bin/bash

    - name: Clé SSH de l'administrateur
      ansible.posix.authorized_key:
        user: "{{ admin }}"
        key: "{{ lookup('file', 'cles/' + admin + '.pub') }}"   # lit cles/<prenom>.pub

    - name: SSH sans mot de passe
      ansible.builtin.lineinfile:
        path: /etc/ssh/sshd_config
        regexp: '^#?PasswordAuthentication'
        line: PasswordAuthentication no
        validate: sshd -t -f %s    # refuse une configuration invalide
      notify: ???                  # prévient le handler, seulement si la ligne a changé

    # … Docker et groupe docker : déjà écrits

  handlers:
    - name: Redémarrer SSH
      ansible.builtin.service:
        name: ssh
        state: restarted
```

| `???` | Indice |
| :--- | :--- |
| `hosts` | le nom écrit entre crochets dans votre fichier `inventaire` (`cat inventaire`) |
| `admin` | votre prénom, le même que le nom de votre fichier `cles/<prenom>.pub` |
| `state` (paquets) | l'état voulu : les paquets doivent être **présents**, c'est-à-dire installés. Le mot anglais, et son explication, sont dans l'encadré « Un playbook Ansible en deux minutes », en haut de l'énoncé |
| `groups` (compte) | le groupe qui donne les droits administrateur sous Ubuntu |
| `notify` | le `name:` du gestionnaire, en bas du fichier, recopié **mot pour mot** (accent compris) |

<details class="tip" markdown>
<summary><strong>Réponse : les cinq <code>???</code></strong></summary>

* `hosts: nodes`
* `admin: <prenom>` (exemple : `admin: lea`)
* `state: present`
* `groups: sudo` : sous Ubuntu, les membres du groupe `sudo` peuvent lancer des commandes en administrateur.
* `notify: Redémarrer SSH` : le nom exact du gestionnaire, en bas du fichier.

</details>

### Étape 2 : Appliquer, deux fois

**À faire :** vérifiez le playbook, puis appliquez-le **deux fois** de suite.

**Terminal `bootstrap`, dossier `~/padel365/ansible`**

```bash
# Vérifie que le playbook est bien écrit, sans se connecter aux machines
ansible-playbook socle.yml --syntax-check
# Applique le playbook sur les deux machines
ansible-playbook socle.yml
# Recommence, sans rien changer
ansible-playbook socle.yml
```

<details class="tip" markdown>
<summary><strong>Indice : une erreur de verrou apt</strong></summary>

Au premier démarrage, Ubuntu installe ses mises à jour en tâche de fond. Le playbook attend le verrou jusqu'à 5 minutes (`lock_timeout: 300`) ; s'il échoue malgré tout, relancez simplement la commande : c'est l'intérêt de l'idempotence.

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Que valent `ok`, `changed` et `failed` dans le récapitulatif (`PLAY RECAP`) de la **première** exécution ? Et de la **seconde** ?
2. Le gestionnaire « Redémarrer SSH » s'est-il exécuté la seconde fois ? Pourquoi ?
3. Connectez-vous avec **votre** compte : `ssh -i ~/.ssh/padel365 <prenom>@<ip1>`, puis tapez `docker --version` et `exit`. Qui a créé ce compte et installé Docker ?

</div>

<details class="example" markdown>
<summary><strong>Résultat attendu</strong></summary>

Première application : plusieurs tâches `changed` (en jaune). Seconde : tout est `ok` (en vert) et `changed=0`.

</details>

---

## Exercice 4 : Une nouvelle machine arrive

**Le but :** voir le vrai gain d'Ansible : une machine de plus, et rien à réécrire.

### Étape 1 : Ajouter une troisième machine (Terraform)

**À faire :** demandez 3 machines au lieu de 2, puis appliquez.

**Terminal `bootstrap`, dossier `~/padel365/ansible`**

```bash
# Se place dans le dossier Terraform
cd ~/padel365/terraform
# Remplacez nb_nodes = 2 par nb_nodes = 3 (Ctrl+S, Ctrl+Q)
micro formation.tfvars
# Crée la machine manquante, et elle seule (répondez yes)
terraform apply -var-file=formation.tfvars
```

Résultat attendu : `Resources: 1 added, 0 changed, 0 destroyed.`, puis les trois adresses. **Notez la troisième.**

<details class="tip" markdown>
<summary><strong>Indice : <code>UnauthorizedOperation</code> ou <code>InvalidInstanceID.NotFound</code> juste après la création</strong></summary>

AWS n'a pas encore fini d'enregistrer la machine. Attendez une minute, puis relancez la même commande `terraform apply`.

</details>

### Étape 2 : Le même playbook, sans rien changer

**À faire :** ajoutez la nouvelle adresse à l'inventaire, puis relancez **exactement** le même playbook.

**Terminal `bootstrap`, dossier `~/padel365/terraform`**

```bash
# Revient dans le dossier Ansible
cd ~/padel365/ansible
# Ajoutez la troisième adresse en dernière ligne (Ctrl+S, Ctrl+Q)
micro inventaire
# Le même playbook, sans rien modifier
ansible-playbook socle.yml
```

<details class="tip" markdown>
<summary><strong>Indice : la nouvelle machine est <code>UNREACHABLE</code></strong></summary>

Elle finit de démarrer : attendez une minute, puis relancez le playbook.

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Dans le récapitulatif, que vaut `changed` pour les deux anciennes machines ? Et pour la nouvelle ?
2. Qu'avez-vous dû modifier dans `socle.yml` pour configurer cette nouvelle machine ?
3. Sans Ansible, qu'auriez-vous dû refaire sur `padel365-dev-3` ?

</div>

<details class="example" markdown>
<summary><strong>Résultat attendu</strong></summary>

Les deux anciennes machines : `changed=0`. La nouvelle : plusieurs tâches `changed` (paquets, compte, clé, SSH, Docker), `failed=0`. Vous n'avez pas touché à `socle.yml`.

</details>

---

## Exercice 5 : Détruire l'environnement

**À faire :** supprimez toutes les machines et leur réseau, en une commande.

**Terminal `bootstrap`, dossier `~/padel365/ansible`**

```bash
# Revient dans le dossier Terraform
cd ~/padel365/terraform
# Supprime tout ce que Terraform a créé (répondez yes)
terraform destroy -var-file=formation.tfvars
```

Résultat attendu : `Destroy complete! Resources: 10 destroyed.` : les 9 ressources de départ, plus la troisième machine.

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Comment Terraform sait-il quoi détruire, sans toucher à `bootstrap` qui est dans le même compte AWS ?

</div>

---

<div class="admonition example" markdown>
<p class="admonition-title"><strong>Côté décision : automatiser la configuration des serveurs ?</strong></p>

| | Serveurs configurés à la main | Serveurs configurés par Ansible |
| :--- | :--- | :--- |
| **Délai** | recommencé pour chaque serveur | le même temps pour deux serveurs ou pour vingt |
| **Coût** | rien à écrire, tout à refaire | quelques jours d'écriture ; aucun agent à installer sur les serveurs |
| **Risque** | serveurs tous un peu différents, correctifs oubliés | un socle commun vérifiable à tout moment ; une erreur dans le playbook touche tous les serveurs : on essaie en recette d'abord |

**La question à poser à votre équipe :** « Combien de nos serveurs ont reçu le dernier correctif de sécurité, et comment le sait-on ? »

</div>

---

## À retenir

* Terraform **crée** (Atelier 03), Ansible **configure** : les adresses de l'un deviennent l'inventaire de l'autre.
* Ansible, c'est l'installation **écrite une fois** : la même commande configure 2, 3 ou 100 machines à l'identique, et ne refait que ce qui manque.
* Un playbook décrit un **état voulu** : relancé, il ne change rien (`changed=0`) ; un *handler* ne s'exécute que si une tâche a changé quelque chose.
* `terraform destroy` supprime tout ce que Terraform a créé, et rien d'autre.

Les serveurs se recréent et se configurent en quelques minutes. Mais Padel365, elle, se déploie encore à la main, et sa base de données évolue par des scripts envoyés par courriel. L'Atelier 05 automatise les **deux**.

---

## Critères de Validation (Checklist)

- [ ] `ansible nodes -m ping` répondait `pong` pour les deux machines.
- [ ] La seconde exécution d'`ansible-playbook socle.yml` affichait `changed=0` pour les deux machines.
- [ ] Vous vous êtes connecté avec votre compte, créé par Ansible, et `docker --version` répondait.
- [ ] Après l'ajout d'une troisième machine, le même playbook affichait `changed=0` pour les deux anciennes et configurait la nouvelle.
- [ ] `terraform destroy` a affiché `10 destroyed`.

---

👉 Rendez-vous à l'[Atelier 05 : Déployer sans stress avec Ansible et Liquibase](../05-Deploiement-Liquibase/README.md).
