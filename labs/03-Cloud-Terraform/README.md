# Atelier 03 : Créer des serveurs dans le cloud avec Terraform

### Objectifs Pédagogiques :
* **Lire** une infrastructure décrite en code.
* **Compléter** la configuration Terraform de l'environnement de recette de Padel365.
* **Prévoir** avec `terraform plan` ce qui va être créé, **avant** d'agir, puis **créer** les machines sur AWS.
* **Détecter** une modification faite à la main, et la **réparer**.

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 4 · connaître les outils de gestion de configuration ; 2 · mesurer les enjeux (délais, coûts) (chapitres 4 et 5, le cloud et l'automatisation du provisioning).
* **Environnement :** celui de l'[Atelier 00](../00-Preparer-Environnement/README.md). Terraform, Ansible, Docker et l'AWS CLI sont installés sur `bootstrap`, qui agit dans **votre** Learner Lab grâce à son rôle IAM : aucun identifiant AWS à copier.
* **Créé à l'Atelier 00 :** votre jeton d'accès GitLab.
* **Branche de départ :** `pratique-iac-depart`. Le dossier `terraform/` est à compléter ici ; le dossier `ansible/` le sera à l'[Atelier 04](../04-Provisioning-Ansible/README.md).
* **Coût :** cet atelier crée deux petites machines `t3.small` (environ 2 centimes de dollar l'heure chacune). La fin de l'Atelier 04 les supprime : ne la sautez pas.
* Le libellé en gras au-dessus de chaque bloc indique le terminal : **AWS CloudShell** ou **Terminal `bootstrap`**. Il précise aussi le **dossier** où vous placer : c'est celui qu'affiche l'invite (par exemple `ubuntu@bootstrap:~/padel365/terraform$`) ; un nouveau terminal s'ouvre dans `~`.

</div>

---

## Contexte Métier

L'usine livre maintenant des images testées. Mais où les faire tourner ? Padel365 tourne aujourd'hui sur **un seul serveur** : Java, PostgreSQL et Nginx y ont été installés à la main, et Hugo n'ose plus y toucher. La recette, elle, a été installée à la main il y a deux ans : personne ne sait plus exactement comment, et elle ne ressemble plus à la production.

L'équipe veut que ses serveurs se recréent **depuis du code**. Un serveur qu'on « soigne » pendant des heures est un animal de compagnie (*pet*) ; l'équipe veut du **bétail** (*cattle*) : des machines identiques, numérotées, recréées en quelques minutes. Le **cloud** loue les machines à l'heure (**IaaS**) ; deux outils les décrivent en code :

| Atelier | Dossier | Outil | Rôle |
| :---: | :--- | :--- | :--- |
| **03** (ici) | `terraform/` | **Terraform** | **Créer** le réseau et les machines. Déclaratif, avec un **état** : il ne change que l'écart entre le code et la réalité |
| 04 | `ansible/` | **Ansible** | **Configurer** les machines existantes : paquets, comptes, SSH, Docker. Idempotent : relancé, il ne refait rien |

| Mot | Ce qu'il veut dire, en gros |
| :--- | :--- |
| **VPC** | votre réseau privé chez AWS, isolé de celui des autres clients |
| **Sous-réseau** | une partie de ce réseau, où l'on range les machines |
| **Passerelle** | la porte entre votre réseau et Internet |
| **Pare-feu** (groupe de sécurité) | la liste des portes (les ports) ouvertes vers une machine : par exemple SSH, pour s'y connecter |
| **État** (`terraform.tfstate`) | le carnet où Terraform note ce qu'il a déjà créé |

```text
terraform/  (Atelier 03)                             ansible/socle.yml  (Atelier 04)
VPC + sous-réseau + passerelle + pare-feu   ──►   2 machines Ubuntu   ──►   paquets, compte, SSH durci, Docker
étiquettes projet / centre_cout                   padel365-dev-1, -2
```

<div class="admonition tip" markdown>
<p class="admonition-title"><strong>Avant de commencer</strong></p>

* Dans CloudShell, collez avec `Ctrl+Maj+V` ; dans `micro`, `Ctrl+S` enregistre, `Ctrl+Q` quitte.

</div>

---

## Étape 0 : Préparer le terminal `bootstrap`

**À faire :** ouvrez `bootstrap`, puis préparez l'atelier.

**AWS CloudShell, dossier `~`**

```bash
# Ouvre un terminal sur la machine bootstrap (sortie : exit)
ssh bootstrap
```

**Terminal `bootstrap`, dossier `~`**

```bash
# Prépare l'atelier et se place dans le dossier ~/padel365/terraform
atelier 03
# Les fichiers Terraform
ls
```

<details class="info" markdown>
<summary><strong>Que fait la commande <code>atelier 03</code> ?</strong></summary>

Elle rend l'atelier **indépendant des précédents** : vous pouvez le commencer même si vous n'avez pas fait les autres.

1. Elle met à jour le dépôt de la formation et clone Padel365 dans `~/padel365` s'il n'y est pas encore (Git demande alors votre identifiant GitLab, puis votre **jeton** comme mot de passe).
2. Elle range vos modifications en cours sans les perdre (`git stash list` pour les retrouver).
3. Elle place le dépôt sur la branche de départ `pratique-iac-depart`, à jour.
4. Elle crée une clé SSH pour les machines et écrit `personnel.auto.tfvars` : votre clé **publique** et l'adresse de `bootstrap`, la seule autorisée à se connecter. Ce fichier reste sur `bootstrap`, hors de Git.
5. Si un essai précédent a laissé des machines, elle propose de les supprimer : répondez `o` pour repartir de zéro.

</details>

---

## Exercice 1 : Lire le code

**Le but :** savoir ce que Terraform va créer, avant de compléter quoi que ce soit.

**À faire :** ouvrez `main.tf` et parcourez-le de haut en bas, à l'aide du tableau. Ne modifiez rien pour l'instant.

**Terminal `bootstrap`, dossier `~/padel365/terraform`**

```bash
# Le fichier principal (Ctrl+Q pour quitter)
micro main.tf
```

| Bloc | Ce qu'il fait |
| :--- | :--- |
| `provider "aws"` | dit à Terraform de travailler chez AWS, et pose les mêmes **étiquettes** sur tout ce qu'il crée |
| `module "reseau"` | appelle un dossier de code déjà écrit : le réseau et le pare-feu |
| `data "aws_ami"` | **lit** une image Ubuntu qui existe déjà |
| `resource "aws_key_pair"` | **crée** la clé SSH des machines |
| `resource "aws_instance"` | **crée** les machines |

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Quelle est la différence entre un bloc `data` et un bloc `resource` ?
2. Sans ce fichier, où seraient écrites ces informations dans votre entreprise ?

</div>

---

## Exercice 2 : Compléter le code

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Le **code** est le même pour tous les environnements ; les **valeurs** qui changent (nom, nombre de machines) sont rangées à part.

</div>

### Étape 1 : Les étiquettes et les machines

Une **étiquette** (*tag*) est une paire `nom = valeur` posée sur une ressource. Elle sert à trier la facture : combien coûte Padel365, et qui paie ?

**La demande de la DSI :** « Toute ressource porte le nom du projet et le centre de coût qui la paie, **CC-1042**. Sans étiquette, la dépense part dans les frais généraux. »

**À faire :** dans `main.tf`, remplacez les quatre `???`.

```bash
# Remplacez les quatre ??? (Ctrl+S pour enregistrer, Ctrl+Q pour quitter)
micro main.tf
```

| `???` | Ce qu'il faut écrire |
| :--- | :--- |
| `projet` | le nom du projet, en minuscules : `padel365` |
| `centre_cout` | le centre de coût demandé par la DSI |
| `count` | le nombre de machines, lu dans la variable `nb_nodes` : `var.nb_nodes` |
| `instance_type` | la taille des machines, lue dans la variable `instance_type` : sur le même modèle que `count` |

Les deux premiers sont des **textes** : gardez les guillemets. Les deux autres sont des **variables** : pas de guillemets.

<details class="success" markdown>
<summary><strong>Réponse : les quatre <code>???</code></strong></summary>

* `projet = "padel365"`
* `centre_cout = "CC-1042"`
* `count = var.nb_nodes`
* `instance_type = var.instance_type`

</details>

### Étape 2 : Les valeurs de l'environnement

**À faire :** dans `formation.tfvars`, demandez un environnement `dev` avec **2** machines.

```bash
# Remplacez les deux ??? : un texte entre guillemets, puis un nombre sans guillemets
micro formation.tfvars
```

<details class="success" markdown>
<summary><strong>Réponse</strong></summary>

* `env = "dev"`
* `nb_nodes = 2`

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Pour créer la recette avec 3 machines, que changeriez-vous : le code ou les valeurs ?

</div>

---

## Exercice 3 : Planifier, puis créer

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* `plan` **montre** sans rien changer ; `apply` **agit**, et enregistre ce qu'il a créé dans l'**état**.
* Relancer le même code sur une infrastructure déjà conforme ne change rien : c'est l'**idempotence**.

</div>

### Étape 1 : Prévoir

**À faire :** lancez les commandes une par une, et lisez ce que chacune affiche.

**Terminal `bootstrap`, dossier `~/padel365/terraform`**

```bash
# Prépare le dossier : télécharge ce qu'il faut pour parler à AWS
terraform init
# Vérifie l'écriture du code
terraform validate
# Montre ce qui serait créé, sans rien créer
terraform plan -var-file=formation.tfvars
```

Résultat attendu : `Success! The configuration is valid.`, puis, à la fin du plan, `Plan: 9 to add, 0 to change, 0 to destroy.`

<details class="tip" markdown>
<summary><strong>Indice : lire une erreur</strong></summary>

Terraform indique toujours le **fichier** et la **ligne** en cause.

* `Invalid expression` ou `Invalid character` : un `???` est resté.
* `Reference to undeclared…` : un nom est mal écrit, ou `var.` est oublié.
* `No value for required variable` : il manque `-var-file=formation.tfvars`, ou vous n'êtes pas dans `~/padel365/terraform`.

</details>

### Étape 2 : Créer

**À faire :** créez l'environnement. Terraform réaffiche le plan, puis attend votre accord : tapez `yes`.

**Terminal `bootstrap`, dossier `~/padel365/terraform`**

```bash
# Crée ce que le plan annonçait (répondez yes)
terraform apply -var-file=formation.tfvars
```

Résultat attendu : `Apply complete! Resources: 9 added`, puis les adresses de vos deux machines (`ips`).

**À faire :** dans la **console AWS**, ouvrez **EC2** → **Instances**. Cliquez sur `padel365-dev-1`, puis sur l'onglet **Tags** (*Balises*), et cherchez `centre_cout`.

<details class="tip" markdown>
<summary><strong>Indice : <code>InvalidKeyPair.Duplicate</code></strong></summary>

Un essai précédent a laissé une clé `padel365-dev` chez AWS. Dans la console, **EC2** → **Key Pairs** (*Paires de clés*), supprimez `padel365-dev`, puis relancez `terraform apply -var-file=formation.tfvars`.

</details>

### Étape 3 : Recommencer

**À faire :** demandez à nouveau le plan, sans rien changer.

```bash
# Le même plan, une deuxième fois
terraform plan -var-file=formation.tfvars
```

Résultat attendu : `No changes.` Le code et la réalité sont identiques : il n'y a rien à faire. C'est l'**idempotence**.

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Combien de temps faut-il, chez vous, pour obtenir deux serveurs ? Et ici ?
2. Qui pourrait relire le plan avant de répondre `yes` ?

</div>

---

## Exercice 4 : Quelqu'un modifie à la main

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Une modification faite **à la main**, hors du code, est une **dérive**. Le plan la montre, et propose de la réparer.

</div>

Un collègue « dépanne » la facture en changeant une étiquette dans la console. Jouez ce collègue.

**À faire :** dans la console AWS, sur `padel365-dev-1` : onglet **Tags** (*Balises*) → **Manage tags** (*Gérer les balises*). Remplacez `CC-1042` par `CC-9999`, puis **Save** (*Enregistrer*).

**À faire :** demandez le plan, puis réparez.

**Terminal `bootstrap`, dossier `~/padel365/terraform`**

```bash
# Terraform compare le code et la réalité
terraform plan -var-file=formation.tfvars
# Remet la valeur écrite dans le code (répondez yes)
terraform apply -var-file=formation.tfvars
```

Résultat attendu : le plan montre `"CC-9999" -> "CC-1042"` et `1 to change`. Après `apply`, rechargez la console : l'étiquette est revenue à `CC-1042`.

<details class="info" markdown>
<summary><strong>Pourquoi le plan affiche aussi <code>"CC-9999" -> null</code> ?</strong></summary>

Terraform range les étiquettes de la machine dans deux listes : `tags`, celles écrites sur la machine elle-même, et `tags_all`, toutes ses étiquettes, y compris celles posées une fois pour toutes dans le bloc `provider` (`default_tags`).

* Dans `tags`, `"CC-9999" -> null` : l'étiquette ajoutée à la main n'est pas dans le code de la machine ; Terraform la retire de cette liste.
* Dans `tags_all`, `"CC-9999" -> "CC-1042"` : la valeur écrite dans le `provider` revient.

Les deux lignes décrivent **une seule** modification, d'où `1 to change`.

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Que devient le « dépannage » du collègue ? Que doit-il faire la prochaine fois ?
2. Chez vous, comment saurait-on qu'un serveur a été modifié à la main ?

</div>

**Gardez vos deux machines** : l'Atelier 04 les configure, puis les supprime. Le soir, la commande `arret` les met en pause.

---

<div class="admonition example" markdown>
<p class="admonition-title"><strong>Côté décision : serveurs en code, qu'est-ce que cela change ?</strong></p>

| | Serveur installé à la main | Infrastructure en code |
| :--- | :--- | :--- |
| **Délai** | des jours : demande, achat ou ticket, installation | quelques minutes, à la demande |
| **Coût** | investissement, machine payée même inutilisée | facture à l'usage ; l'étiquette `centre_cout` dit qui dépense ; un environnement oublié coûte aussi |
| **Risque** | serveur unique, que personne ne sait refaire | chaque changement est relu (`plan`) et rejouable ; l'état Terraform devient un fichier sensible |

**La question à poser à votre équipe :** « Si ce serveur disparaît ce soir, combien de temps pour le refaire, et qui sait le faire ? »

</div>

---

## À retenir

* L'**Infrastructure as Code** fait de l'environnement un produit **jetable et reproductible** : créé, modifié et détruit par le même code, relu et versionné comme l'application.
* Terraform **crée** (`resource`), **lit** ce qui existe déjà (`data`) et **réutilise** du code (`module`).
* `plan` montre l'écart entre le code, l'**état** et la réalité ; `apply` ne change que cet écart. Relancé sans changement : `No changes`.
* Terraform note ce qu'il a créé dans un fichier d'**état**. Il est sensible : jamais dans Git, partagé et protégé en équipe.
* Les **étiquettes** posées une fois (`default_tags`) attribuent chaque coût à un projet et à un centre de coût. Une modification manuelle est une **dérive**, détectée au plan suivant.

Les machines existent, mais elles sont vides : ni compte administrateur, ni Docker. L'Atelier 04 les **configure**, avec Ansible.

---

## Critères de Validation (Checklist)

- [ ] `terraform validate` répondait `Success!`.
- [ ] Le premier plan annonçait `9 to add`, et `apply` a affiché deux adresses.
- [ ] La console AWS montrait vos deux machines, avec le centre de coût `CC-1042`.
- [ ] Le plan relancé affichait `No changes`.
- [ ] Vous avez vu la dérive dans le plan, et `apply` l'a réparée.

---

👉 Rendez-vous à l'[Atelier 04 : Préparer les serveurs avec Ansible](../04-Provisioning-Ansible/README.md).
