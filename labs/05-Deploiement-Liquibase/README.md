# Atelier 05 : Déployer sans stress avec Ansible et Liquibase

### Objectifs Pédagogiques :
* **Ranger** les secrets d'un déploiement dans un coffre chiffré (Ansible Vault).
* **Déployer** la même version, de la même façon, en recette puis en production.
* **Faire évoluer** une base de données avec Liquibase : prévisualiser, appliquer, annuler.
* **Revenir** à la version précédente d'une application, et **mesurer** le temps que cela prend.

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 5 · identifier les étapes de mise en œuvre et les risques ; 6 · standardiser les livrables (chapitre 6, l'automatisation des déploiements applicatifs).
* **Environnement :** celui de l'[Atelier 00](../00-Preparer-Environnement/README.md), et l'usine du formateur pour les images de Padel365.
* **[Atelier 04](../04-Provisioning-Ansible/README.md) :** pas obligatoire. La commande `atelier 05` crée vos deux serveurs, `padel365-recette` et `padel365-production`, et leur applique le socle s'il manque.
* **Créé à l'Atelier 00 :** votre jeton d'accès GitLab.
* Le libellé en gras au-dessus de chaque bloc indique le terminal et le **dossier** où vous placer.

</div>

---

## Contexte Métier

À l'Atelier 04, Ansible a préparé deux serveurs : comptes, paquets, sécurité. Ils sont prêts, mais vides : Padel365 n'y tourne pas encore.

Chez Padel365, livrer est une soirée entière. Hugo se connecte au serveur de production, suit une page de wiki, copie des fichiers, puis tape le SQL que Léa lui a envoyé par messagerie. Le mois dernier, il a oublié une colonne : le site est resté en panne jusqu'au matin, et personne ne savait revenir en arrière.

L'équipe veut que la recette et la production soient déployées par **le même fichier**, avec **le même geste**, et que la base évolue avec la même rigueur que le code.

```text
                       deployer.yml  -e cible=recette     -e version=1.4.0 ──►  padel365-recette
registre (images) ──►
                       deployer.yml  -e cible=production  -e version=1.4.0 ──►  padel365-production

changelog.sql (Git) ─► migrer.yml    -e cible=…  ──► Liquibase ──► PostgreSQL
```

| Outil | Son rôle ici | Équivalents cités dans le cours |
| :--- | :--- | :--- |
| **Ansible** | déployer l'application : copier la configuration, démarrer la bonne version, vérifier | Capistrano, Fabric, Salt |
| **Ansible Vault** | chiffrer les mots de passe dans un fichier | HashiCorp Vault, AWS Secrets Manager |
| **Liquibase** | faire évoluer la base, dans l'ordre, une seule fois | Flyway |

<div class="admonition info" markdown>
<p class="admonition-title"><strong>Pas besoin de connaître Liquibase</strong></p>

Liquibase tient le **carnet** des changements de la base de données : il sait lesquels elle a déjà reçus, et n'applique que les autres. Ici, il tourne dans un conteneur sur chaque serveur, et c'est Ansible qui le lance (`migrer.yml`) : vous ne taperez que des commandes `ansible-playbook`.

</div>

---

## Étape 0 : Préparer le terminal `bootstrap`

**AWS CloudShell, dossier `~`**

```bash
# Ouvre un terminal sur la machine bootstrap
ssh bootstrap
```

**Terminal `bootstrap`, dossier `~`**

```bash
# Crée les deux serveurs et leur socle s'ils manquent, puis prépare les fichiers
atelier 05
# Vos deux serveurs et leur adresse dans le navigateur
serveurs liste
```

Résultat attendu : deux serveurs `running`. **Notez les deux adresses** de la dernière colonne : elles servent dans tout l'atelier.

<details class="info" markdown>
<summary><strong>Les fichiers du dossier <code>~/atelier-05</code></strong></summary>

| Fichier | Rôle |
| :--- | :--- |
| `inventaire` | les serveurs, rangés par environnement |
| `deployer.yml` | installe une version de Padel365 sur un environnement (**à compléter**) |
| `modeles/compose.yaml.j2` | la description de l'application ; `{{ version }}` et `{{ registre }}` sont remplacés par Ansible |
| `secrets.exemple.yml` | le modèle du coffre |
| `migrer.yml` | lance Liquibase sur un environnement |
| `liquibase/changelog.sql` | le journal des évolutions de la base (**à compléter**) |

</details>

---

## Exercice 1 : Mettre les secrets au coffre

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un déploiement a besoin de secrets : l'accès au registre, le mot de passe de la base. Ils ne doivent **jamais** être lisibles dans un fichier.
* Un coffre chiffré peut vivre à côté du code : sans la clé, il ne vaut rien.

</div>

### Étape 1 : Lire le modèle du coffre

Le fichier `secrets.exemple.yml` contient trois lignes, une par secret :

| Ligne | Ce que vous écrirez | À quoi elle sert |
| :--- | :--- | :--- |
| `registre_utilisateur: "…"` | votre identifiant GitLab | le serveur se connecte au registre pour télécharger les images de Padel365 |
| `registre_jeton: "…"` | votre jeton GitLab, créé à l'Atelier 00 | le mot de passe de cette connexion |
| `db_mot_de_passe: "…"` | un mot de passe que vous inventez | le mot de passe de la base PostgreSQL de Padel365 |

### Étape 2 : Remplir, puis chiffrer

**À faire :** créez le fichier de secrets, remplissez les trois valeurs, puis chiffrez-le.

**Terminal `bootstrap`, dossier `~/atelier-05`**

```bash
# Part du modèle fourni
cp secrets.exemple.yml secrets.yml
# Remplacez les trois valeurs entre guillemets (Ctrl+S pour enregistrer, Ctrl+Q pour quitter)
micro secrets.yml
# Chiffre le fichier, avec la clé rangée dans .vault-pass
ansible-vault encrypt secrets.yml
# Ce que verrait un curieux
cat secrets.yml
# Ce que voit l'équipe, qui a la clé
ansible-vault view secrets.yml
```

Résultat attendu : `cat` affiche `$ANSIBLE_VAULT;1.1;AES256`, puis des chiffres ; `view` affiche vos trois valeurs.

| Commande | En gros |
| :--- | :--- |
| `cp secrets.exemple.yml secrets.yml` | copier le modèle ; on travaille sur la copie |
| `ansible-vault encrypt secrets.yml` | chiffrer le fichier ; la clé est dans `.vault-pass`, préparé par `atelier 05` |
| `cat secrets.yml` | afficher le fichier tel qu'il est sur le disque : illisible |
| `ansible-vault view secrets.yml` | afficher le contenu en clair, avec la clé, sans rien modifier |

Pendant le déploiement, Ansible déchiffre le coffre tout seul, en mémoire : le fichier reste chiffré sur le disque.

<details class="tip" markdown>
<summary><strong>Indice : une faute dans secrets.yml, déjà chiffré</strong></summary>

`ansible-vault edit secrets.yml` : le fichier s'ouvre en clair dans `micro`, et se rechiffre tout seul à l'enregistrement.

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Lequel de ces deux fichiers peut aller dans Git : `secrets.yml` ou `.vault-pass` ? Pourquoi ?
2. Dans votre entreprise, où se trouve aujourd'hui le mot de passe de la base de production ? Qui peut le lire ?

</div>

<details class="tip" markdown>
<summary><strong>Indice : ce que dit le cours</strong></summary>

* **Question 1 :** diapositive « Ansible Vault : les mots de passe au coffre » : un coffre-fort, on ne laisse pas la clé dessus. Lequel des deux fichiers est le coffre, lequel est la clé ?
* **Question 2 :** pas de bonne réponse ; c'est le point de départ de votre équipe.

</details>

---

## Exercice 2 : Déployer en recette

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un seul playbook sert à tous les environnements : seules deux variables changent, la **cible** et la **version**.
* Un bon déploiement **vérifie** que l'application répond, dans la bonne version.

</div>

### Étape 1 : Lire le playbook deployer.yml

Un playbook est une liste de tâches, jouées dans l'ordre, sur chaque serveur visé. Lisez-le avant de le compléter.

**Terminal `bootstrap`, dossier `~/atelier-05`**

```bash
# Affiche le playbook de déploiement
cat deployer.yml
```

| Ligne ou tâche (`name:`) | En gros |
| :--- | :--- |
| `hosts: "{{ ??? }}"` ① | sur quels serveurs : ceux de l'environnement donné au lancement |
| `vars_files: [secrets.yml]` | lire le coffre de l'exercice 1 |
| `version_web`, `taux_erreurs` | des réglages fixés ici ; `taux_erreurs` servira à l'Atelier 06 |
| Dossier de l'application | créer `/opt/padel365` sur le serveur |
| Description de l'application | copier `compose.yaml`, avec la version et le registre remplis à partir du modèle `.j2` |
| Réglages et mot de passe de la base | écrire le fichier `.env`, qui contient le mot de passe ; `mode` ② fixe qui peut le lire ; `no_log` cache le secret à l'écran |
| Connexion au registre d'images | `docker login` avec votre identifiant et votre jeton |
| Application démarrée | Docker Compose télécharge l'image de la version demandée et la démarre |
| L'API répond, dans la bonne version | interroger `/api/version` jusqu'à ce que l'application annonce la bonne version ③ : 40 essais, toutes les 3 secondes |
| Résultat | afficher « Padel365 1.4.0 tourne en recette. » |

### Étape 2 : Compléter le playbook

**À faire :** ouvrez `deployer.yml` et remplacez les trois `???`.

| N° | Ce qu'il faut écrire | Où trouver la réponse |
| :---: | :--- | :--- |
| ① | le nom de la variable qui désigne l'environnement | la commande de l'étape 3 : `-e cible=recette` |
| ② | les droits du fichier `.env` : lecture et écriture pour son propriétaire, rien pour les autres | l'indice ② |
| ③ | le nom de la variable qui contient la version demandée | la commande de l'étape 3 : `-e version=1.4.0` |

**Terminal `bootstrap`, dossier `~/atelier-05`**

```bash
# Remplacez les trois ???
micro deployer.yml
```

<details class="tip" markdown>
<summary><strong>Indice : ① et ③, une variable dans un playbook</strong></summary>

Le mot écrit après `-e`, avant le `=`, est le nom de la variable. Dans le playbook, on l'écrit entre doubles accolades, `"{{ nom }}"`, sauf dans une condition comme `until:`, où le nom suffit.

</details>

<details class="tip" markdown>
<summary><strong>Indice : ②, les droits en chiffres</strong></summary>

Trois chiffres : propriétaire, groupe, autres. Lecture vaut 4, écriture vaut 2. « Lecture et écriture pour moi, rien pour les autres » donne 6, 0, 0, précédés d'un 0.

</details>

<details class="success" markdown>
<summary><strong>Réponse : les trois <code>???</code></strong></summary>

| N° | Réponse |
| :---: | :--- |
| ① | `hosts: "{{ cible }}"` |
| ② | `mode: "0600"` |
| ③ | `reponse.json.commit == version` |

</details>

### Étape 3 : Déployer, deux fois

**À faire :** déployez la version 1.4.0 en recette, puis relancez exactement la même commande.

**Terminal `bootstrap`, dossier `~/atelier-05`**

```bash
# Déploie la version 1.4.0 en recette
ansible-playbook deployer.yml -e cible=recette -e version=1.4.0
# La même commande, une deuxième fois
ansible-playbook deployer.yml -e cible=recette -e version=1.4.0
```

Résultat attendu : `Padel365 1.4.0 tourne en recette.`, puis `changed=0` au deuxième passage.

**À faire :** ouvrez l'adresse de la recette dans votre navigateur. Ajoutez `/api/version` à la fin de l'adresse : l'application annonce elle-même sa version, `1.4.0`.

<details class="tip" markdown>
<summary><strong>Indice : le playbook échoue</strong></summary>

* **`Connexion au registre d'images`** échoue : l'identifiant ou le jeton est faux. `ansible-vault edit secrets.yml` corrige le coffre (il s'ouvre dans `micro` et se rechiffre tout seul).
* **`Attempting to decrypt but no vault secrets found`** : vous n'êtes pas dans `~/atelier-05`.
* **`'cible' is undefined`** : il manque `-e cible=…` sur la ligne de commande. C'est voulu : on ne déploie jamais « partout » par erreur.
* **`UNREACHABLE`** : un serveur est arrêté. `serveurs demarrer`, puis recommencez.

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Que veut dire `changed=0` au deuxième passage ? Pourquoi est-ce rassurant avant une mise en production ?
2. Quelle tâche du playbook remplace Hugo, qui ouvrait le site pour « voir si ça marche » ?

</div>

<details class="tip" markdown>
<summary><strong>Indice : ce que dit le cours</strong></summary>

* **Question 1 :** diapositive « Un processus répétable » : le mot **idempotent**. Relancer ne change rien si tout est déjà en place.
* **Question 2 :** relisez le tableau de l'étape 1 : quelle tâche interroge l'application ?

</details>

---

## Exercice 3 : Faire évoluer la base avec Liquibase

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Le **changelog** est la suite des évolutions de la base, écrite dans un fichier versionné avec le code.
* Liquibase tient dans la base le registre de ce qui est déjà passé : il n'applique que **ce qui manque**, une seule fois.
* Chaque évolution dit aussi comment s'**annuler**.

</div>

### Étape 1 : Lire le changelog

Le changelog est un fichier SQL ordinaire, avec quelques commentaires, commençant par `--`, que Liquibase sait lire.

**Terminal `bootstrap`, dossier `~/atelier-05`**

```bash
# Affiche le journal des évolutions de la base
cat liquibase/changelog.sql
```

| Ligne | En gros |
| :--- | :--- |
| `--liquibase formatted sql` | « ce fichier contient des consignes pour Liquibase » ; une seule fois, en haut |
| `--changeset padel365:1-table-terrains` | le début d'une évolution : un auteur (`padel365`) et un nom unique (`1-table-terrains`) |
| `--comment …` | pourquoi cette évolution, pour les collègues |
| `CREATE TABLE terrains (…);` | du SQL ordinaire : créer la table des terrains |
| `--rollback DROP TABLE terrains;` | comment annuler cette évolution |

<div class="admonition info" markdown>
<p class="admonition-title"><strong>Comment Liquibase se souvient-il ?</strong></p>

Dans la base elle-même : une table, `DATABASECHANGELOG`, reçoit une ligne par évolution jouée (auteur, nom, date, empreinte du texte). Avant de jouer, Liquibase compare le fichier à cette table et ne joue que ce qui manque. Si l'on modifie une évolution déjà jouée, son empreinte change et Liquibase s'arrête : on ajoute plutôt une nouvelle évolution.

</div>

### Étape 2 : Écrire une évolution

Padel365 prépare la réservation de terrains. La table `terrains` est déjà décrite dans le changelog. Les joueurs demandent maintenant si un terrain est **couvert**.

**À faire :** ouvrez `liquibase/changelog.sql` et lisez la première évolution. Puis collez la deuxième à la fin du fichier, en remplaçant les deux `???` : le nom de la **table**, et le nom de la **colonne** à ajouter.

**Terminal `bootstrap`, dossier `~/atelier-05`**

```bash
# Ajoutez la deuxième évolution à la fin du fichier (Ctrl+Fin pour y aller)
micro liquibase/changelog.sql
```

```sql
--changeset padel365:2-terrain-couvert
--comment Les joueurs veulent savoir s'ils joueront sous la pluie
ALTER TABLE ??? ADD COLUMN ??? BOOLEAN NOT NULL DEFAULT false;
--rollback ALTER TABLE terrains DROP COLUMN couvert;
```

La dernière ligne, `--rollback`, dit comment **annuler** cette évolution.

| `???` | Ce qu'on attend | Où trouver la réponse |
| :---: | :--- | :--- |
| le premier | le nom de la table à modifier | la première évolution, que vous venez de lire |
| le second | le nom de la colonne à ajouter | la ligne `--rollback`, qui la retire |

<details class="tip" markdown>
<summary><strong>Indice : la forme de la ligne</strong></summary>

`ALTER TABLE <table> ADD COLUMN <colonne> BOOLEAN NOT NULL DEFAULT false;` : « modifier la table, ajouter une colonne oui ou non, qui vaut non par défaut ».

</details>

<details class="success" markdown>
<summary><strong>Réponse : les deux <code>???</code></strong></summary>

`ALTER TABLE terrains ADD COLUMN couvert BOOLEAN NOT NULL DEFAULT false;`

</details>

### Étape 3 : Prévisualiser, puis appliquer

**À faire :** demandez d'abord à voir le SQL, sans rien exécuter. Puis appliquez-le et lisez l'historique.

**Terminal `bootstrap`, dossier `~/atelier-05`**

```bash
# Montre le SQL qui serait exécuté : c'est la version à faire relire
ansible-playbook migrer.yml -e cible=recette -e commande=apercu
# Applique les évolutions manquantes
ansible-playbook migrer.yml -e cible=recette -e commande=appliquer
# Ce que la base a déjà reçu, et quand
ansible-playbook migrer.yml -e cible=recette -e commande=historique
```

Résultat attendu : `Run: 2` après l'application, puis deux lignes dans l'historique.

| Notre mot (`-e commande=`) | Commande Liquibase lancée | Ce que vous voyez |
| :--- | :--- | :--- |
| `apercu` | `update-sql` | le SQL qui **serait** joué ; rien n'est exécuté |
| `appliquer` | `update` | `Run: 2` : deux évolutions jouées, aucune n'était encore passée |
| `historique` | `history` | une ligne par évolution reçue, avec sa date |
| `annuler` | `rollback-count 1` | `Rolling Back Changeset` : la ligne `--rollback` de la dernière évolution est jouée |

<details class="info" markdown>
<summary><strong>Ce que fait migrer.yml</strong></summary>

Il copie votre `changelog.sql` sur le serveur visé, puis lance le conteneur Liquibase avec la commande correspondant à votre mot. Liquibase se connecte à la base de ce serveur avec le mot de passe du coffre.

</details>

### Étape 4 : Annuler, puis rejouer

**À faire :** annulez la dernière évolution, puis relancez la mise à jour.

**Terminal `bootstrap`, dossier `~/atelier-05`**

```bash
# Annule la dernière évolution, avec le SQL de sa ligne --rollback
ansible-playbook migrer.yml -e cible=recette -e commande=annuler
# Applique ce qui manque : une seule évolution cette fois
ansible-playbook migrer.yml -e cible=recette -e commande=appliquer
```

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Au dernier passage, que valent `Run` et `Previously run` ? Comment Liquibase sait-il ce qui est déjà passé ?
2. Annuler l'ajout d'une colonne fait-il perdre des données ? Et si la colonne avait été remplie pendant une semaine ?

</div>

<details class="tip" markdown>
<summary><strong>Indice : ce que dit le cours</strong></summary>

* **Question 1 :** diapositive « Liquibase : quatre commandes, une table », et l'encadré « Comment Liquibase se souvient-il ? » de l'étape 1.
* **Question 2 :** diapositive « La base de données : le maillon oublié » : le code se remplace, la base se **transforme**, car les données restent. Que contient la colonne au moment où on la retire ?

</details>

---

## Exercice 4 : Mettre en production, puis revenir en arrière

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* La production reçoit **exactement** ce qui a été essayé en recette.
* Revenir en arrière n'est pas une procédure spéciale : c'est le même déploiement, avec l'ancienne version.

</div>

**À faire :** mettez la production en 1.4.0 avec sa base à jour, livrez la 1.4.1, puis simulez un mauvais retour des joueurs : revenez à la 1.4.0 en chronométrant.

**Terminal `bootstrap`, dossier `~/atelier-05`**

```bash
# La version en service aujourd'hui en production
ansible-playbook deployer.yml -e cible=production -e version=1.4.0
# La base d'abord : l'ancienne version de l'application ignore la nouvelle table, rien ne casse
ansible-playbook migrer.yml -e cible=production -e commande=appliquer
# La nouvelle version ensuite
ansible-playbook deployer.yml -e cible=production -e version=1.4.1
# Retour en arrière ; « time » affiche la durée (ligne real)
time ansible-playbook deployer.yml -e cible=production -e version=1.4.0
```

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Combien de temps a pris le retour en arrière ? Et chez vous, la dernière fois ?
2. Pourquoi ne pas avoir annulé aussi l'évolution de la base ?
3. Quelles étapes feriez-vous valider par une personne avant la production, et lesquelles laisseriez-vous à la machine ?

</div>

<details class="tip" markdown>
<summary><strong>Indice : ce que dit le cours</strong></summary>

* **Question 1 :** lisez la ligne `real` affichée par `time`. La deuxième partie n'a pas de bonne réponse.
* **Question 2 :** diapositive « Faire évoluer la base sans coupure » : la base d'abord, l'application ensuite. L'ancienne version de l'application fonctionne-t-elle avec la nouvelle table ?
* **Question 3 :** diapositive « Intégrer, livrer, déployer en continu » : avec la livraison continue, la machine prépare tout, et une personne appuie sur le bouton.

</details>

<div class="admonition example" markdown>
<p class="admonition-title"><strong>Côté décision : que vaut un déploiement automatisé ?</strong></p>

| | À la main | Avec Ansible et Liquibase |
| :--- | :--- | :--- |
| **Délai** | une soirée, quand Hugo est disponible | quelques minutes, par toute personne autorisée |
| **Coût** | faible au début, payé à chaque livraison | quelques jours d'écriture, amortis livraison après livraison |
| **Risque** | dépend d'une personne et d'une page de wiki | même geste en recette et en production ; retour arrière connu et mesuré |

**La question à poser à votre équipe :** « Combien de temps pour revenir à la version d'hier, et quand l'avons-nous essayé pour la dernière fois ? »

</div>

---

## À retenir

* Un déploiement tient en deux réponses : **quelle version**, **où**. Tout le reste est écrit dans le playbook.
* La recette n'a de valeur que si elle est déployée **comme** la production.
* Les secrets sont **chiffrés** ; la clé du coffre ne va jamais dans Git.
* La base évolue par un **changelog** versionné : prévisualiser, appliquer, annuler. Une évolution déjà appliquée ne se modifie plus : on en ajoute une nouvelle.
* On livre la **base d'abord**, avec des évolutions compatibles avec l'ancienne version ; c'est ce qui rend le retour arrière simple.

Padel365 se livre en quelques minutes, et revient en arrière en quelques secondes. Reste une question : quand les joueurs signalent une erreur, comment savoir ce qui se passe **sans** se connecter à chaque serveur ? C'est le sujet de l'Atelier 06.

---

## Critères de Validation (Checklist)

- [ ] `cat secrets.yml` commence par `$ANSIBLE_VAULT`.
- [ ] Le deuxième déploiement en recette a affiché `changed=0`.
- [ ] L'historique Liquibase de la recette contient deux évolutions.
- [ ] La production est revenue en 1.4.0, et vous savez en combien de temps.

---

👉 Rendez-vous à l'[Atelier 06 : Comprendre un incident avec ELK](../06-Logs-ELK/README.md).
