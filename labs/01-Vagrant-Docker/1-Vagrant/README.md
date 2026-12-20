# Atelier 01, partie 1 : Un poste de développement avec Vagrant

### Objectifs Pédagogiques :
* **Décrire** un environnement de développement dans un fichier, le `Vagrantfile`.
* **Créer**, **utiliser** et **détruire** cet environnement avec trois commandes.
* **Distinguer** ce qui est jetable (la machine) de ce qui reste (le projet).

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

**À faire :** entrez dans la machine, regardez le dossier `/vagrant`, puis ressortez.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Ouvre un terminal dans la machine de développement
vagrant ssh
```

**Machine `dev`** (l'invite affiche `vagrant@dev`)

```bash
# Le dossier /vagrant de la machine
ls /vagrant
# Retour sur bootstrap
exit
```

`ls /vagrant` affiche `Vagrantfile` et `socle.sh` : ce sont les fichiers de `~/atelier-01-1`, sur `bootstrap`. Vagrant **partage** le dossier du projet avec la machine, sous le nom `/vagrant`.

<div class="admonition info" markdown>
<p class="admonition-title"><strong>Deux endroits dans la machine</strong></p>

| Endroit | Où sont vraiment les fichiers | Quand la machine est jetée |
| :--- | :--- | :--- |
| `/vagrant` | dans le dossier du projet, sur `bootstrap` | ils restent |
| `~` et tout le reste | sur le disque de la machine | ils partent avec elle |

Vous le vérifierez à l'exercice 2.

</div>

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

</div>

### Étape 1 : Un fichier à chaque endroit

Léa prend des notes : une note sur le projet, à garder, et un brouillon, sans importance.

**À faire :** entrez dans `dev`, écrivez la note dans `/vagrant` et le brouillon dans `~`, puis ressortez. Ce sont les seuls fichiers de l'atelier : ils servent jusqu'à la fin.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
vagrant ssh
```

**Machine `dev`**

```bash
# La note, dans le dossier du projet
echo "note de Léa" > /vagrant/projet.txt
# Le brouillon, dans le dossier personnel de la machine
echo "brouillon" > ~/brouillon.txt
exit
```

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Le dossier du projet : projet.txt y est apparu, pas brouillon.txt
ls
```

### Étape 2 : Détruire, recréer

**À faire :** détruisez la machine, recréez-la, puis cherchez vos deux fichiers.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Supprime la machine et tout ce qu'elle contient (-f : sans confirmation)
vagrant destroy -f
# La recrée à l'identique
time vagrant up
# Entre dans la nouvelle machine
vagrant ssh
```

**Machine `dev`**

```bash
ls /vagrant
ls ~
exit
```

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Lequel des deux fichiers a survécu ? Pourquoi ?
2. Combien de temps faudrait-il maintenant à Léa pour avoir un poste de travail prêt ? Et à Hugo, pour réparer le sien ?

</div>

---

## Exercice 3 : Une deuxième machine

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Deux machines décrites par le même fichier sont identiques ; chacune a son propre disque.
* Le nom de la machine, à la fin d'une commande, limite la commande à cette machine.

</div>

### Étape 1 : Ajouter la machine essai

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

### Étape 2 : Ce que voit essai

**À faire :** entrez dans `essai` et regardez les deux endroits. Rien à écrire.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
vagrant ssh essai
```

**Machine `essai`** (l'invite affiche `vagrant@essai`)

```bash
ls /vagrant
ls ~
exit
```

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. `essai` voit `projet.txt`, que vous avez écrit depuis `dev`. Pourquoi ?
2. Hugo supprime un fichier de `/vagrant` depuis `essai`. Que voit `dev` ? Et s'il supprime un fichier de son `~` ?

</div>

### Étape 3 : Jeter une seule machine

Hugo a cassé `dev`. `essai` doit continuer de tourner.

**À faire :** jetez seulement `dev`, vérifiez l'état des deux machines, puis refaites `dev`.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Jette seulement dev : le nom à la fin limite la commande à cette machine
vagrant destroy -f dev
# dev : not created ; essai : running
vagrant status
# Refait seulement dev, avec socle.sh
vagrant up dev
```

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

3. Pendant que `dev` était détruite, dans quel état était `essai` ?
4. Que ferait `vagrant destroy -f`, **sans** nom de machine ? Et `vagrant up` seul, si `dev` existait encore mais ne marchait plus ?

</div>

<details class="tip" markdown>
<summary><strong>Indice : question 4</strong></summary>

Sans nom, `up` et `destroy` s'appliquent à **toutes** les machines du fichier. Et `vagrant up` ne crée que les machines qui **manquent** : il ne touche pas à une machine qui existe déjà.

</details>

### Étape 4 : Tout ranger

**À faire :** supprimez les deux machines, l'une après l'autre.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Supprime essai, puis dev
vagrant destroy -f essai
vagrant destroy -f dev
# Les deux : not created
vagrant status
```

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

La partie 2 présente le conteneur, puis vous fabriquez votre première image Docker.

---

## Critères de Validation (Checklist)

- [ ] `vagrant up` a affiché `Socle prêt`.
- [ ] Après `destroy` puis `up`, `projet.txt` est toujours là et `brouillon.txt` a disparu.
- [ ] `vagrant status` a montré deux machines `running`.
- [ ] Vous savez dire ce que deux machines partagent (`/vagrant`) et ce qu'elles ne partagent pas (`~`).
- [ ] Vous savez jeter et refaire **une seule** machine : `vagrant destroy -f dev`, `vagrant up dev`.

---

👉 Rendez-vous à l'[Atelier 01, partie 2 : Ma première image Docker](../2-Premiere-Image/README.md).
