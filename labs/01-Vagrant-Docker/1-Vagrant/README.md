# Atelier 01, partie 1 : Un poste de développement avec Vagrant

### Objectifs Pédagogiques :
* **Décrire** un environnement de développement dans un fichier, le `Vagrantfile`.
* **Créer**, **utiliser** et **détruire** cet environnement avec trois commandes.
* **Distinguer** ce qui est jetable (la machine) de ce qui reste (le projet).
* **Comparer** VM du cloud, machine Vagrant et conteneur : quand utiliser quoi ?

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 6 · standardiser les livrables (chapitre 2, la virtualisation des environnements).
* **Environnement :** celui de l'[Atelier 00](../../00-Preparer-Environnement/README.md). Vagrant est installé sur `bootstrap`. Aucune connaissance de Docker n'est demandée.
* Le libellé en gras au-dessus de chaque bloc indique le terminal et le **dossier** où vous placer.

</div>

---

## Contexte Métier

Léa change d'ordinateur. Elle met **deux jours** à tout réinstaller, en suivant une page de wiki vieille d'un an. Résultat : Léa a PostgreSQL 16, Hugo a le 15, et la production le 17. « Chez moi, ça marche. »

**Vagrant** est un outil qui crée une machine de travail à partir d'un fichier, le `Vagrantfile`. Le même fichier donne la même machine à tout le monde. Il est déjà installé sur `bootstrap`.

L'équipe veut que chacun tape **une commande** et obtienne le même environnement que tout le monde.

```text
Vagrantfile  ──vagrant up──►  machine « dev »  ──socle.sh──►  git, client PostgreSQL
(dans Git, avec le projet)        │
                                  └── /vagrant = le dossier du projet, partagé avec le poste
```

<div class="admonition info" markdown>
<p class="admonition-title"><strong>Pas besoin de connaître Docker</strong></p>

Vagrant ne fabrique pas les machines lui-même : il demande à un autre logiciel, le **fournisseur** (*provider*). Sur un PC, c'est en général VirtualBox. `bootstrap` est déjà une machine virtuelle d'AWS, qui ne peut pas en créer d'autres à l'intérieur : ici, le fournisseur s'appelle **Docker**.

Vous ne taperez que des commandes `vagrant`. Docker travaille en coulisses, et nous le présentons juste après cet atelier.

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
# Prépare l'atelier dans un dossier neuf
atelier 01-1
# Les deux fichiers : socle.sh et Vagrantfile
ls
```

---

## Exercice 1 : Décrire, puis créer la machine

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un `Vagrantfile` répond à trois questions : **quelle** machine de base, **quelle** configuration (le script `socle.sh`), **quel** nom.
* La configuration (*provisioning*) se joue une fois, à la création.

</div>

### Étape 1 : Lire le script d'installation, socle.sh

Une machine neuve est vide : ni Git, ni outil pour parler à la base de données. Plutôt que d'installer ces outils à la main sur chaque poste, l'équipe les a écrits dans un petit script, `socle.sh`. Vagrant le jouera **une fois**, à la création de la machine.

On le lit **avant** le `Vagrantfile`, parce que le `Vagrantfile` ne fait que l'appeler : il faut savoir ce qu'il fait, et comment il s'appelle.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Affiche le script que la machine jouera à sa création
cat socle.sh
```

| Ligne de `socle.sh` | En gros |
| :--- | :--- |
| `#!/bin/bash` | c'est un script, lu par le terminal Linux |
| `set -e` | s'arrêter à la première erreur |
| `apt-get update` | mettre à jour la liste des logiciels disponibles |
| `apt-get install -y git postgresql-client` | installer Git et le client PostgreSQL ; `-y` répond « oui » à la place de l'utilisateur |
| `echo "Socle prêt"`, `git --version`, `psql --version` | afficher « Socle prêt », puis les versions installées, pour vérifier |

Pas besoin de savoir écrire ce script : retenez **son nom** et **ce qu'il installe**.

### Étape 2 : Compléter le Vagrantfile

**À faire :** ouvrez le `Vagrantfile` et remplacez les trois `???` numérotés ①, ② et ③.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Remplacez les ??? (Ctrl+S pour enregistrer, Ctrl+Q pour quitter)
micro Vagrantfile
```

| À compléter | Ce qu'on attend | Où trouver la réponse |
| :--- | :--- | :--- |
| ① `path: "???"` | le nom du script à jouer à la création | l'étape 1 |
| ② `define "???"` | le nom de la machine, pour Vagrant | le schéma du contexte : la machine s'appelle « dev » |
| ③ `hostname = "???"` | le nom de la machine, vu de l'intérieur | le même nom, pour s'y retrouver |

<details class="success" markdown>
<summary><strong>Réponse : ①, ② et ③</strong></summary>

```ruby
  config.vm.provision "shell", path: "socle.sh"

  config.vm.define "dev" do |dev|
    dev.vm.hostname = "dev"
  end
```

</details>

### Étape 3 : Créer la machine et y entrer

**À faire :** créez la machine.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# time, placé devant une commande, chronomètre cette commande
# vagrant up crée la machine dev, puis joue socle.sh
time vagrant up
```

Résultat attendu : beaucoup de lignes d'installation défilent, puis `Socle prêt`, `git version 2.43…` et `psql (PostgreSQL) 16…`. Puis `time` affiche trois durées : lisez la ligne `real`, le temps réellement écoulé. Notez-le : vous le comparerez aux deux jours de Léa, et à la recréation de l'exercice 2.

**À faire :** entrez dans la machine, créez un fichier dans le dossier partagé, puis ressortez.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Ouvre un terminal dans la machine de développement
vagrant ssh
```

**Machine `dev`** (l'invite affiche `vagrant@dev`)

```bash
# Le dossier du projet, partagé avec bootstrap
ls /vagrant
# Écrit un fichier dans le projet, et un autre dans la machine
echo "note de Léa" > /vagrant/projet.txt
echo "brouillon" > ~/brouillon.txt
# Retour sur bootstrap
exit
```

<details class="tip" markdown>
<summary><strong>Indice : <code>vagrant up</code> échoue</strong></summary>

* **`padel365/poste` … pull access denied** : la machine de base manque ; relancez `atelier 01-1`, puis complétez de nouveau le `???`.
* **`path` … does not exist** : le `???` ① est mal remplacé ; le nom exact est `socle.sh`.
* **L'invite n'affiche pas `vagrant@dev`** : vérifiez ② et ③, écrits `dev`, en minuscules ; puis `vagrant destroy -f` et `vagrant up`.
* **Une erreur de téléchargement** : relancez `vagrant up --provision`, il reprend où il s'est arrêté.
* **Machine dans un état bizarre** : `vagrant destroy -f`, puis `vagrant up`.

</details>

---

## Exercice 2 : Jeter la machine, puis la refaire à l'identique

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* La machine se détruit et se recrée sans regret ; le projet, lui, reste sur le poste.
* Deux machines décrites par le même fichier sont identiques.

</div>

### Étape 1 : Détruire, recréer

**À faire :** détruisez la machine, recréez-la, puis cherchez vos deux fichiers.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Supprime la machine et tout ce qu'elle contient (-f : sans confirmation)
vagrant destroy -f
# La recrée à l'identique
time vagrant up
# Cherche les deux fichiers dans la nouvelle machine
vagrant ssh -c "ls /vagrant ~"
```

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Lequel des deux fichiers a survécu ? Pourquoi ?
2. Combien de temps faudrait-il maintenant à Léa pour avoir un poste de travail prêt ? Et à Hugo, pour réparer le sien ?

</div>

### Étape 2 : Une deuxième machine

Hugo veut essayer une nouvelle version d'un outil **sans risquer** sa machine de travail.

**À faire :** dans le `Vagrantfile`, **gardez le bloc de `dev`** et ajoutez **en dessous** un deuxième bloc, pour une machine `essai`, sur le même modèle. Remplacez seulement la ligne du commentaire ④. Puis créez la machine.

<div class="admonition warning" markdown>
<p class="admonition-title"><strong>Attention</strong></p>

Ne renommez pas `dev` en `essai` : Vagrant ne connaît que les machines écrites dans le fichier. Avec un seul bloc, `vagrant status` n'affiche qu'une machine, et l'ancienne continue de tourner sans que Vagrant la voie. Si cela vous arrive, relancez `atelier 01-1` : elle repart de zéro et supprime ces machines oubliées.

</div>

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Ajoutez le bloc de la machine « essai »
micro Vagrantfile
# Crée seulement ce qui manque
vagrant up
# L'état de chaque machine
vagrant status
```

<details class="tip" markdown>
<summary><strong>Indice : le bloc à compléter</strong></summary>

Copiez ce bloc à la place de la ligne ④, sous celui de `dev`, puis remplacez les deux `???` : comparez avec les lignes ② et ③ du bloc `dev`.

```ruby
  config.vm.define "dev" do |dev|        # déjà là : on n'y touche pas
    dev.vm.hostname = "dev"
  end

  config.vm.define "???" do |essai|      # le nom pour Vagrant
    essai.vm.hostname = "???"            # le nom à l'intérieur
  end
end
```

</details>

<details class="success" markdown>
<summary><strong>Réponse : ④ (en dernier recours)</strong></summary>

Les deux `???` deviennent `essai` : `config.vm.define "essai"` et `essai.vm.hostname = "essai"`. Deux blocs `config.vm.define`, l'un sous l'autre, avant le dernier `end`.

</details>

Résultat attendu : `vagrant up` crée seulement `essai` (`dev` existe déjà), puis `vagrant status` affiche deux lignes :

```text
dev                       running (docker)
essai                     running (docker)
```

Avec deux machines, `vagrant ssh` demande un nom : `vagrant ssh essai`.

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

3. La machine `dev` est cassée, `essai` doit continuer de tourner. Quelles commandes tapez-vous pour refaire seulement `dev` ? Et que ferait `vagrant destroy -f`, sans nom ?

</div>

<details class="tip" markdown>
<summary><strong>Indice : question 3</strong></summary>

Avec plusieurs machines, le nom ajouté à la fin d'une commande la limite à cette machine, comme pour `vagrant ssh essai`. Sans nom, `up` et `destroy` s'appliquent à **toutes** les machines du fichier.

</details>

<details class="success" markdown>
<summary><strong>Réponse : question 3</strong></summary>

```bash
# Jette seulement dev
vagrant destroy -f dev
# Recrée seulement dev, avec socle.sh
vagrant up dev
```

`vagrant destroy -f`, sans nom, détruirait `dev` **et** `essai`, sans demander de confirmation (`-f`). Et `vagrant up` seul ne répare pas une machine qui existe encore : il ne crée que celles qui manquent.

</details>

**À faire :** supprimez les deux machines.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Supprime les deux machines
vagrant destroy -f
```

---

## Exercice 3 : Quand utiliser quoi ?

**À faire :** complétez la colonne Vagrant en binôme, avec ce que vous venez de faire, puis répondez à la question. La colonne Docker est remplie pour vous : le conteneur est présenté juste après cet atelier. Revenez-y après la partie 2.

| | VM du cloud (EC2) | Machine Vagrant | Conteneur Docker |
| :--- | :--- | :--- | :--- |
| Temps de création | une à deux minutes (Atelier 03) | … | quelques secondes (partie 2) |
| Décrite par | un fichier Terraform, `main.tf` | `Vagrantfile` | un `Dockerfile` (partie 2) |
| Système d'exploitation | complet, dédié | complet (une VM, avec VirtualBox) | noyau partagé avec l'hôte |
| Où elle tourne | chez AWS, facturée à l'heure | sur le poste du développeur | partout, du poste à la production |
| Usage typique | … | … | livrer une application, du poste jusqu'à la production |

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Votre entreprise démarre un projet. Laquelle de ces trois solutions choisir pour les postes de développement, la recette et la production ? Justifiez en une phrase chacune.

</div>

---

<div class="admonition example" markdown>
<p class="admonition-title"><strong>Côté décision : un environnement par développeur ?</strong></p>

| | Poste installé à la main | Environnement décrit en code |
| :--- | :--- | :--- |
| **Délai** | un à deux jours par arrivée | quelques minutes, le temps d'un `vagrant up` |
| **Coût** | temps des collègues qui aident, à chaque arrivée | un fichier à maintenir avec le projet |
| **Risque** | versions différentes : des défauts vus seulement en production | même version pour tous ; le fichier vieillit si personne ne l'utilise |

**La question à poser à votre équipe :** « Combien de temps entre l'arrivée d'un développeur et sa première modification livrée ? »

</div>

---

## À retenir

* Le `Vagrantfile` décrit l'environnement de développement ; il est versionné **avec le projet**. Nouvel arrivant : `git clone`, `vagrant up`.
* Trois gestes : `vagrant up`, `vagrant ssh`, `vagrant destroy`.
* La machine est **jetable** ; seul le dossier partagé `/vagrant` reste.
* Vagrant pilote un **fournisseur** (VirtualBox, VMware, Hyper-V, Docker). Il garde tout son intérêt quand il faut un système **complet** : tester un noyau, un service système, un Windows.
* Pour livrer une application, le **conteneur** l'a largement remplacé : plus léger, et identique jusqu'en production.

La partie 2 lance Padel365 **au complet** (base, API, frontend) avec Docker Compose.

---

## Critères de Validation (Checklist)

- [ ] `vagrant up` a affiché `Socle prêt`.
- [ ] Après `destroy` puis `up`, `projet.txt` est toujours là et `brouillon.txt` a disparu.
- [ ] `vagrant status` a montré deux machines `running`.
- [ ] Vous savez dire quand choisir une VM du cloud, Vagrant ou un conteneur.

---

👉 Rendez-vous à l'[Atelier 01, partie 2 : Ma première image Docker](../2-Premiere-Image/README.md).
