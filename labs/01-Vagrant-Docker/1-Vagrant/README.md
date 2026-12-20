# Atelier 01, partie 1 : Un poste de développement avec Vagrant

### Objectifs Pédagogiques :
* **Décrire** un environnement de développement dans un fichier, le `Vagrantfile`.
* **Créer**, **utiliser** et **détruire** cet environnement avec trois commandes.
* **Distinguer** ce qui est jetable (la machine) de ce qui reste (le projet).
* **Comparer** VM du cloud, machine Vagrant et conteneur : quand utiliser quoi ?

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 6 · standardiser les livrables (chapitre 2, la virtualisation des environnements).
* **Environnement :** celui de l'[Atelier 00](../../00-Preparer-Environnement/README.md). Vagrant et Docker sont installés sur `bootstrap`.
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
<p class="admonition-title"><strong>VirtualBox ici ? Non, Docker</strong></p>

Vagrant ne crée pas les machines lui-même : il pilote un **fournisseur** (*provider*). Sur un PC, c'est en général VirtualBox, VMware ou Hyper-V, et Vagrant crée de vraies machines virtuelles. `bootstrap` est **déjà** une machine virtuelle d'AWS, qui ne permet pas d'en créer d'autres à l'intérieur : nous utilisons le fournisseur **Docker**. Le `Vagrantfile` et les commandes sont les mêmes ; seul le bloc du fournisseur change.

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
# Les trois fichiers : Dockerfile, socle.sh, Vagrantfile
ls
```

---

## Exercice 1 : Décrire, puis créer la machine

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un `Vagrantfile` répond à trois questions : **quelle** machine de base, **quel** fournisseur, **quelle** configuration.
* La configuration (*provisioning*) se joue une fois, à la création.

</div>

### Étape 1 : Lire et compléter

**À faire :** lisez le script de configuration, puis ouvrez le `Vagrantfile` et remplacez le `???` numéroté ①.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Ce que la machine recevra à sa création
cat socle.sh
# Remplacez ??? (Ctrl+S pour enregistrer, Ctrl+Q pour quitter)
micro Vagrantfile
```

<details class="success" markdown>
<summary><strong>Réponse : ①</strong></summary>

`config.vm.provision "shell", path: "socle.sh"`

</details>

### Étape 2 : Créer la machine et y entrer

**À faire :** créez la machine. `time` affiche la durée à la fin.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Construit la machine de base à partir du Dockerfile (une fois pour toutes)
docker build -t padel365/poste .
# Démarre une machine à partir de cette base, puis joue socle.sh
time vagrant up
```

Résultat attendu : `Socle prêt : git version …, psql (PostgreSQL) 16…`, puis la durée sur la ligne `real`.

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

* **`padel365/poste` … pull access denied** : la machine de base n'est pas construite ; lancez `docker build -t padel365/poste .`.
* **`path` … does not exist** : le `???` est mal remplacé ; le nom exact est `socle.sh`.
* **Une erreur de téléchargement** : relancez `vagrant up --provision`, il reprend où il s'est arrêté.
* **Machine dans un état bizarre** : `vagrant destroy -f`, puis `vagrant up`.

</details>

---

## Exercice 2 : Jetable et reproductible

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

**À faire :** dans le `Vagrantfile`, à la place du commentaire ②, ajoutez une machine `essai` sur le modèle de `dev`, puis créez-la.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Ajoutez le bloc de la machine « essai »
micro Vagrantfile
# Crée seulement ce qui manque
vagrant up
# L'état de chaque machine
vagrant status
```

<details class="success" markdown>
<summary><strong>Réponse : ②</strong></summary>

```ruby
  config.vm.define "essai" do |essai|
    essai.vm.hostname = "essai"
  end
```

</details>

Résultat attendu : `dev` et `essai` à l'état `running`.

**À faire :** comparez le coût de ces machines, puis supprimez-les.

**Terminal `bootstrap`, dossier `~/atelier-01-1`**

```bash
# Mémoire et processeur utilisés par chaque machine
docker stats --no-stream
# Supprime les deux machines
vagrant destroy -f
```

---

## Exercice 3 : Quand utiliser quoi ?

**À faire :** complétez ce tableau en binôme avec ce que vous venez de mesurer et de voir dans le cours, puis répondez à la question.

| | VM du cloud (EC2) | Machine Vagrant | Conteneur Docker |
| :--- | :--- | :--- | :--- |
| Temps de création | une à deux minutes (Atelier 03) | … | quelques secondes (partie 2) |
| Décrite par | un fichier Terraform, `main.tf` | `Vagrantfile` | `Dockerfile`, `compose.yaml` |
| Système d'exploitation | complet, dédié | complet (une VM, avec VirtualBox) | noyau partagé avec l'hôte |
| Où elle tourne | chez AWS, facturée à l'heure | sur le poste du développeur | partout, du poste à la production |
| Usage typique | … | … | … |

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

👉 Rendez-vous à l'[Atelier 01, partie 2 : Tout l'environnement avec Docker Compose](../2-Docker-Compose/README.md).
