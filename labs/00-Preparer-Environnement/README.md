# Atelier 00 : Préparer l'environnement — `bootstrap` et l'usine

### Objectifs Pédagogiques :
* **Lancer** en une commande, depuis **AWS CloudShell**, le poste de travail **`bootstrap`** et tous les outils de la formation.
* **Se connecter** à l'usine partagée du formateur : GitLab, son registre d'images et son exécuteur de pipelines (GitLab Runner).
* **Maîtriser** le coût de l'environnement : arrêt le soir, reprise le matin, suppression en fin de formation.

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 3 · connaître les composants d'une usine logicielle (l'usine que vous utiliserez pendant toute la formation).
* **Outils :** un navigateur. Rien ne s'installe sur votre poste.
* **Fournis par le formateur :** votre accès **AWS Academy Learner Lab**, puis votre identifiant et votre mot de passe **GitLab**, sur l'**usine** qu'il a préparée pour toute la session (GitLab, registre d'images, GitLab Runner). Vous ne créez pas l'usine : vous n'avez à vous que `bootstrap`, puis les serveurs que vous créerez depuis lui.
* Le libellé en gras au-dessus de chaque bloc indique le terminal : **AWS CloudShell** (le terminal de la console AWS) ou **Terminal `bootstrap`** (ouvert depuis CloudShell avec `ssh bootstrap`). Il précise aussi le **dossier** où vous placer : c'est celui qu'affiche l'invite (par exemple `ubuntu@bootstrap:~/padel365/infra$`) ; un nouveau terminal s'ouvre dans `~`.

</div>

---

## Contexte Métier

Padel365 (un frontend React servi par Nginx, une API Java, une base PostgreSQL) gère les joueurs, les matchs et le classement de clubs de padel. Elle marche, mais chaque mise en production est une aventure : développeurs et exploitants ne travaillent ni avec les mêmes outils, ni sur les mêmes environnements. Pendant deux jours, vous allez construire sa chaîne DevOps, du commit à la supervision. Il faut d'abord un environnement identique pour tous, quel que soit le poste : même un PC d'entreprise verrouillé n'a besoin que d'un navigateur.

```text
Votre navigateur -> AWS CloudShell -> ssh bootstrap -> vos serveurs EC2 (créés aux Ateliers 03 et 05)
                                           |
                                           +--> usine partagée du formateur (HTTPS) : GitLab + registre d'images + GitLab Runner
```

Beaucoup de mots nouveaux ce matin : pas d'inquiétude, chaque outil sera présenté au moment de s'en servir. Pour cet atelier, ceci suffit :

| Mot | Ce qu'il veut dire, en gros | Présenté en détail |
| :--- | :--- | :--- |
| **AWS CloudShell** | un terminal Linux, ouvert dans votre navigateur | ici |
| **`bootstrap`** | votre machine de travail, louée chez AWS, avec tous les outils déjà installés | ici |
| **`ssh`** | la commande qui ouvre un terminal sur une autre machine | ici |
| **GitLab** | le site où l'équipe range son code, commun à toute la salle | cet après-midi, avant l'Atelier Git |
| **Jeton d'accès** | un mot de passe spécial, réservé aux outils, que l'on peut retirer à tout moment | ici |
| **Registre d'images**, **GitLab Runner** | deux services de GitLab : l'un range les applications prêtes à lancer, l'autre fait le travail des pipelines | cet après-midi, à l'Atelier 02 |

<div class="admonition warning" markdown>
<p class="admonition-title"><strong>Budget AWS Academy : 50 $ pour toute la formation</strong></p>

`bootstrap` et vos serveurs sont facturés tant qu'ils tournent : arrêtez-les chaque soir (section « Le soir, le matin, la fin »). CloudShell est gratuit.

</div>

<div class="admonition tip" markdown>
<p class="admonition-title"><strong>Mode d'emploi</strong></p>

* Les encadrés **« Indice »** sont repliés : ouvrez-les seulement si vous bloquez.
* Dans CloudShell, collez avec `Ctrl+Maj+V` (ou clic droit → **Coller**).

</div>

---

## Exercice 1 : Préparer votre environnement

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Une seule commande, lancée dans CloudShell, crée tout votre environnement et sert aussi chaque matin.
* Vous travaillez sur `bootstrap`, une machine dans le cloud, et non sur votre poste.

</div>

### Étape 1 : Ouvrir CloudShell

1. Sur **AWS Academy**, ouvrez le cours **AWS Academy Learner Lab** → **Modules** → **Launch AWS Academy Learner Lab**.

    ![AWS Academy : Modules puis Launch AWS Academy Learner Lab, encadrés](img/aws-academy-modules.png)

2. Cliquez sur **Start Lab** (encadré). Le voyant à côté de **AWS** est jaune : le lab démarre. Attendez qu'il passe au **vert** (1 à 2 minutes).

    ![Learner Lab : le bouton Start Lab encadré, le voyant AWS jaune pendant le démarrage](img/atelier00-learner-lab-start.png)

3. Voyant **vert** : cliquez sur **AWS**, le lien à gauche du voyant (encadré en rouge). La **console AWS** s'ouvre dans un nouvel onglet.

    ![Learner Lab démarré : le lien AWS et son voyant vert, encadrés en rouge](img/atelier00-learner-lab-voyant-vert.png)
4. En haut à droite de la console, vérifiez la région : **N. Virginia** (`us-east-1`).
5. Cliquez sur l'icône **CloudShell** (`>_`) de la barre du haut. Un terminal s'ouvre en bas de la page.

### Étape 2 : Lancer l'environnement

**À faire :** lancez la création de votre environnement.

**AWS CloudShell, dossier `~`**

```bash
# Crée bootstrap et installe tous les outils de la formation
curl -fsSL https://raw.githubusercontent.com/Rym28/Formation---DevOps---demarche-et-outils/main/labs/00-Preparer-Environnement/scripts/launch-bootstrap.sh | bash
```

L'installation prend 5 à 10 minutes : le formateur commence le chapitre 1 pendant ce temps. Elle est finie à la ligne :

```text
==> Environnement prêt.
```

<details class="tip" markdown>
<summary><strong>Indice : la commande échoue ou CloudShell s'est fermé</strong></summary>

* **« AWS refuse les identifiants »** : la session du Learner Lab est arrêtée. **Start Lab**, rouvrez la console et CloudShell, puis relancez la commande.
* **« Vous êtes sur bootstrap »** : tapez `exit` pour revenir dans CloudShell, puis relancez la commande.
* **CloudShell s'est fermé** (inactivité) : l'installation continue sur `bootstrap`. Rouvrez CloudShell et suivez-la avec `ssh bootstrap sudo tail -f /var/log/bootstrap-ec2.log` (`Ctrl+C` pour sortir).
* **Type d'instance refusé** : ajoutez `-s -- --type t3.medium` après `bash`.

</details>

### Étape 3 : Vérifier votre environnement

**À faire :** ouvrez un terminal sur `bootstrap`.

**AWS CloudShell, dossier `~`**

```bash
# Ouvre une session sur bootstrap (pour revenir dans CloudShell : exit)
ssh bootstrap
```

**À faire :** vérifiez les outils et les adresses de l'usine.

**Terminal `bootstrap`, dossier `~`**

```bash
# Version de Docker (conteneurs)
docker --version
# Version de Terraform (créer des serveurs)
terraform version
# Version d'Ansible (configurer des serveurs), première ligne
ansible --version
# Version de Vagrant (environnements de développement)
vagrant --version
# Les serveurs Padel365 de votre compte AWS : aucun pour le moment
serveurs liste
# Affiche les adresses de GitLab et de son registre d'images
echo "GitLab   : $GITLAB_URL"
echo "Registre : $REGISTRE"
```

Résultat attendu : une version pour chaque outil, `Aucun serveur Padel365.`, puis deux adresses en `sslip.io`. Gardez l'adresse de GitLab : vous l'ouvrez à l'étape 4.

<details class="tip" markdown>
<summary><strong>Indice : un outil est introuvable ou les adresses sont vides</strong></summary>

* **`command not found`** : l'installation n'est pas finie. Suivez-la avec `sudo tail -f /var/log/bootstrap-ec2.log` (`Ctrl+C` pour sortir) jusqu'à `Environnement prêt`.
* **`echo` n'affiche rien** : fermez le terminal (`exit`), puis rouvrez-le avec `ssh bootstrap`.
* **Un outil manque toujours** : relancez l'installation, elle saute ce qui est déjà là : `sudo bash ~/labs/00-Preparer-Environnement/scripts/bootstrap-ec2.sh`.

</details>

### Étape 4 : Se connecter à l'usine

L'usine (GitLab, son registre d'images et le GitLab Runner qui exécute les pipelines) est créée par le formateur et partagée par toute la session. Il vous remet, **en privé**, votre identifiant et votre mot de passe GitLab. L'adresse est celle affichée à l'étape 3.

**À faire :** dans le navigateur de **votre poste**, ouvrez GitLab et connectez-vous avec votre identifiant et votre mot de passe.

Vous êtes connecté quand votre avatar s'affiche dans GitLab et que le projet `padel365/padel365` s'ouvre.

![GitLab connecté : l'avatar en haut à droite et le projet padel365/padel365 ouvert, encadrés](img/atelier00-gitlab-connecte.png)

**À faire :** créez votre jeton d'accès GitLab. Les outils des ateliers, sur `bootstrap`, l'utiliseront à la place de votre mot de passe.

1. GitLab → votre avatar → *Edit profile* → *Access* → *Personal access tokens* → *Generate token* → *Legacy token* ;
2. nom `formation`, portées `read_repository`, `write_repository`, `read_registry` et `write_registry`, puis *Generate token* ;
3. copiez le jeton tout de suite : GitLab ne l'affichera plus. Gardez-le pour toute la formation, sans jamais l'écrire dans un fichier du dépôt.

<details class="example" markdown>
<summary><strong>Résultat attendu</strong></summary>

**Point 1 :** sur la page *Personal access tokens*, le bouton *Generate token* ouvre un menu ; choisissez *Legacy token*.

![Page Personal access tokens : le bouton Generate token et l'entrée Legacy token du menu, encadrés](img/atelier00-gitlab-jeton-menu.png)

**Point 2 :** le nom du jeton. La date d'expiration proposée par défaut convient.

![Formulaire Generate legacy token : le champ Token name rempli avec formation, encadré](img/atelier00-gitlab-jeton-nom.png)

Plus bas, les quatre portées cochées, puis le bouton *Generate token*.

![Les portées read_repository, read_registry, write_repository et write_registry cochées, et le bouton Generate token, encadrés](img/atelier00-gitlab-jeton-portees.png)

</details>

<details class="tip" markdown>
<summary><strong>Indice : vous ne parvenez pas à vous connecter</strong></summary>

* **Page introuvable ou délai dépassé :** l'usine est arrêtée ; prévenez le formateur.
* **Mot de passe refusé :** respectez les majuscules ; en cas de doute, demandez au formateur de le réinitialiser.
* **Projet Padel365 absent (erreur 404) :** votre compte n'a pas été ajouté au projet ; prévenez le formateur.

</details>

---

## Le soir, le matin, la fin

Ces commandes se lancent dans **AWS CloudShell** (invite `~ $`), jamais dans le terminal `bootstrap`.

### Le soir : tout arrêter

**À faire :** arrêtez vos serveurs et `bootstrap` pour ne pas consommer de crédits la nuit.

**AWS CloudShell, dossier `~`**

```bash
# Arrête vos serveurs, puis bootstrap une minute plus tard
ssh bootstrap arret
```

Rien n'est supprimé : disques et fichiers sont conservés.

### Le matin : tout redémarrer

Le matin, ou quand la session du Learner Lab a expiré : **Start Lab** (voyant vert), lien **AWS**, puis CloudShell en `us-east-1`.

**À faire :** redémarrez `bootstrap` et vos serveurs.

**AWS CloudShell, dossier `~`**

```bash
# Redémarre bootstrap et vos serveurs, met à jour le dépôt de la formation
curl -fsSL https://raw.githubusercontent.com/Rym28/Formation---DevOps---demarche-et-outils/main/labs/00-Preparer-Environnement/scripts/launch-bootstrap.sh | bash
```

C'est la commande de l'étape 2, sans rien changer. Résultat attendu : `==> Environnement prêt.`

### Fin de formation : tout supprimer

**À faire :** supprimez tout votre environnement.

**AWS CloudShell, dossier `~`**

```bash
# Supprime vos serveurs, puis bootstrap, son adresse IP fixe et son groupe de sécurité
curl -fsSL https://raw.githubusercontent.com/Rym28/Formation---DevOps---demarche-et-outils/main/labs/00-Preparer-Environnement/scripts/launch-bootstrap.sh | bash -s -- --destroy
```

Résultat attendu : `bootstrap supprimée.` Si la commande échoue, relancez-la : elle reprend là où elle s'est arrêtée.

---

## Annexe : l'éditeur des ateliers, `micro`

Les ateliers modifient des fichiers sur `bootstrap` avec **`micro`**, un éditeur dans le terminal qui reprend les raccourcis de Windows. Il est installé avec votre environnement.

**Terminal `bootstrap`**

```bash
# Ouvre (ou crée) un fichier dans micro
micro essai.txt
```

| Action | Raccourci |
| :--- | :--- |
| Enregistrer | `Ctrl+S` |
| Quitter | `Ctrl+Q` |
| Copier, couper, coller (dans micro) | `Ctrl+C`, `Ctrl+X`, `Ctrl+V` |
| Coller un texte copié dans le navigateur | `Ctrl+Maj+V` (ou clic droit → **Coller**) |
| Chercher | `Ctrl+F` |
| Annuler | `Ctrl+Z` |

La souris sélectionne du texte et place le curseur.

`micro` est réglé pour la formation à l'installation de votre environnement : un texte collé garde son indentation, `micro` n'ajoute pas tout seul de guillemets ni de parenthèses, et la touche `Tab` insère 2 espaces (YAML refuse les tabulations).

---

## Annexe : les commandes de la formation

| Commande (terminal `bootstrap`) | Ce qu'elle fait |
| :--- | :--- |
| `atelier 04` | Prépare l'Atelier 04, quel que soit votre point de départ : fichiers, serveurs et application dont il a besoin. Relancée, elle repart de zéro et garde votre essai précédent. |
| `serveurs liste` | Vos serveurs de recette et de production : état, adresse privée, adresse dans le navigateur. |
| `arret` | Le soir : arrête vos serveurs, puis `bootstrap`. |

Vous pouvez donc faire les ateliers **dans n'importe quel ordre**, ou en reprendre un après une absence. Votre terminal s'est fermé en plein atelier ? Ne relancez pas `atelier` (il repartirait de zéro) : revenez dans le dossier de travail, par exemple `cd ~/atelier-05`.

---

## À retenir

* Tout se passe dans le navigateur : **CloudShell** → `ssh bootstrap`. Votre poste n'a besoin de rien.
* **Une seule commande** crée l'environnement, le redémarre chaque matin et, avec `--destroy`, le supprime.
* L'**usine partagée** du formateur (GitLab, registre d'images, GitLab Runner) sert à toute la session ; Git et Docker s'y authentifient par **jeton d'accès**, jamais par mot de passe dans un fichier.
* Les ressources AWS coûtent tant qu'elles tournent : **`ssh bootstrap arret`** chaque soir.

L'environnement est prêt, votre jeton aussi. Avant de toucher aux outils, l'**Activité 1** regarde où Padel365 perd son temps ; l'Atelier 01 donne à chaque développeur le même environnement.

---

## Critères de Validation (Checklist)

- [ ] Dans CloudShell, la commande de l'étape 2 s'est terminée par `==> Environnement prêt.`
- [ ] Dans le terminal `bootstrap`, `docker`, `terraform`, `ansible` et `vagrant` affichent leur version.
- [ ] `echo $GITLAB_URL` affiche l'adresse de GitLab.
- [ ] Vous vous connectez à GitLab, le projet `padel365/padel365` s'ouvre, et votre jeton GitLab est créé et noté.

---

👉 Rendez-vous à l'[Atelier 01, partie 1 : Un poste de développement avec Vagrant](../01-Vagrant-Docker/1-Vagrant/README.md).
