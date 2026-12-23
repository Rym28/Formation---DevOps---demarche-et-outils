# Atelier 01, partie 2 : Ma première image Docker

### Objectifs Pédagogiques :
* **Lancer** un conteneur à partir d'une image toute faite, et l'ouvrir dans le navigateur.
* **Écrire** un `Dockerfile` de deux lignes.
* **Construire** votre image, puis la lancer.
* **Changer de version**, et revenir en arrière.

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 6 · standardiser les livrables (chapitre 2, la virtualisation des environnements).
* **Environnement :** celui de l'[Atelier 00](../../00-Preparer-Environnement/README.md). Docker est installé sur `bootstrap`.
* Cette partie ne dépend pas de la partie 1.
* Le libellé en gras au-dessus de chaque bloc indique le terminal et le **dossier** où vous placer.

</div>

---

## Contexte Métier

Nora veut annoncer l'arrivée de Padel365 avec une petite page web. Léa l'a écrite. Hugo doit la mettre en ligne, et il pose toujours la même question : « Qu'est-ce que je dois installer pour que ça marche ? »

Avec Docker, la réponse est : rien. Léa met la page **et** le serveur web dans une seule boîte. Hugo lance la boîte.

```text
Dockerfile  ──docker build──►  image  ──docker run──►  conteneur
(la recette)                  (la boîte fermée)        (la boîte en marche)
```

| Mot | Ce qu'il veut dire |
| :--- | :--- |
| **Dockerfile** | la recette : un petit fichier texte qui dit comment fabriquer l'image |
| **Image** | la boîte fermée : l'application et tout ce dont elle a besoin |
| **Conteneur** | une image en marche ; on le supprime et on le recrée en quelques secondes |

---

## Étape 0 : Préparer le terminal `bootstrap`

**AWS CloudShell, dossier `~`**

```bash
# Ouvre un terminal sur la machine bootstrap
ssh bootstrap
```

**Terminal `bootstrap`, dossier `~`**

```bash
# Prépare l'atelier et affiche l'adresse à ouvrir dans votre navigateur
atelier 01-2
# Les deux fichiers de l'atelier : Dockerfile et index.html
ls
```

**Notez l'adresse** affichée (`http://…:8080`) : elle sert dans tout l'atelier.

<div class="admonition info" markdown>
<p class="admonition-title"><strong>D'où vient cette adresse ?</strong></p>

Vos conteneurs tournent sur `bootstrap`, une machine d'AWS, et non sur votre poste. Votre navigateur la joint par :

* son **adresse IP publique** : fixe pendant toute la formation ;
* le **port 8080** : ouvert dans le pare-feu de `bootstrap` dès sa création.

```text
navigateur de votre poste ──► http://<IP publique de bootstrap>:8080 ──► bootstrap ──► conteneur (port 80)
```

Adresse perdue ? Sur `bootstrap`, `curl -s https://checkip.amazonaws.com` affiche l'IP publique : ajoutez `:8080`. Exemple : `http://203.0.113.10:8080`.

</div>

---

## Exercice 1 : Lancer une image toute faite

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un conteneur démarre en quelques secondes, sans rien installer sur la machine.
* Il est fermé par défaut : on choisit la **porte** (le port) que l'on ouvre.

</div>

**À faire :** lancez un serveur web, puis ouvrez dans votre navigateur l'adresse notée à l'étape 0 : `http://<IP publique de bootstrap>:8080`.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Lance le serveur web Nginx ; son port 80 devient le port 8080 de bootstrap
docker run -d --name accueil -p 8080:80 nginx:1.29-alpine
# Les conteneurs en marche
docker ps
```

Résultat attendu : le navigateur affiche `Welcome to nginx!`.

**À faire :** supprimez ce conteneur, puis rechargez la page (F5) : elle ne répond plus.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Arrête et supprime le conteneur
docker rm -f accueil
```

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Qu'avez-vous installé sur `bootstrap` pour avoir ce serveur web ? Que reste-t-il après la suppression ?

</div>

---

## Exercice 2 : Fabriquer votre image

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un `Dockerfile` part d'une image existante (`FROM`) et y ajoute ce qui vous appartient (`COPY`).
* `docker build` suit la recette et fabrique l'image.

</div>

### Étape 1 : Écrire la recette

**À faire :** dans `index.html`, remplacez `???` par votre prénom. Puis complétez les deux `???` du `Dockerfile`.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# La page : votre prénom à la place de ??? (Ctrl+S pour enregistrer, Ctrl+Q pour quitter)
micro index.html
# La recette : les deux ??? à compléter
micro Dockerfile
```

| Ligne | Ce qu'il faut écrire | Où le trouver |
| :--- | :--- | :--- |
| `FROM ???` | l'image de départ | la même qu'à l'exercice 1 : le dernier mot de `docker run` |
| `COPY ???` | le fichier à mettre dans l'image | la page que vous venez de modifier |

<details class="success" markdown>
<summary><strong>Réponse : les deux lignes</strong></summary>

```dockerfile
FROM nginx:1.29-alpine
COPY index.html /usr/share/nginx/html/
```

</details>

### Étape 2 : Construire, puis lancer

**À faire :** fabriquez l'image, lancez-la, puis rechargez la page dans votre navigateur.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Fabrique l'image « accueil », version 1.0, avec les fichiers de ce dossier (le point)
docker build -t accueil:1.0 .
# Votre image est rangée sur la machine
docker images accueil
# La lance
docker run -d --name accueil -p 8080:80 accueil:1.0
```

Résultat attendu : le navigateur affiche **Padel365 arrive bientôt**, avec votre prénom.

<details class="tip" markdown>
<summary><strong>Indice : une erreur ?</strong></summary>

* **`invalid reference format`** ou **`failed to parse`** : un `???` reste dans le `Dockerfile`.
* **`"/…": not found`** : le nom du fichier est mal écrit sur la ligne `COPY`.
* **`requires 1 argument`** : il manque le point à la fin de `docker build`.
* **`name "/accueil" is already in use`** : supprimez l'ancien conteneur, `docker rm -f accueil`, puis relancez.

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Léa envoie cette image à Hugo. Que doit-il installer pour afficher la page ?

</div>

---

## Exercice 3 : Une nouvelle version, puis un retour en arrière

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Une image est **figée** : modifier un fichier ne change pas une image déjà fabriquée.
* Chaque version garde son numéro. Revenir en arrière, c'est relancer l'ancienne.

</div>

**À faire :** Nora change d'avis. Dans `index.html`, remplacez « arrive bientôt » par « est ouvert ». Enregistrez, puis rechargez la page.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Modifiez le titre (Ctrl+S, Ctrl+Q)
micro index.html
```

La page n'a pas changé. Réfléchissez un instant avant de continuer : pourquoi ?

**À faire :** fabriquez la version 1.1, puis remplacez le conteneur.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Fabrique la version 1.1
docker build -t accueil:1.1 .
# Retire l'ancien conteneur, lance le nouveau
docker rm -f accueil
docker run -d --name accueil -p 8080:80 accueil:1.1
```

Rechargez : **Padel365 est ouvert**. L'ancienne page s'affiche encore ? `Ctrl+F5` vide la mémoire du navigateur.

**À faire :** Nora s'est trompée de date ! Revenez à la version 1.0, sans rien reconstruire.

<details class="success" markdown>
<summary><strong>Réponse : revenir en arrière</strong></summary>

```bash
# La version 1.0 existe toujours : on la relance
docker rm -f accueil
docker run -d --name accueil -p 8080:80 accueil:1.0
```

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Pourquoi la page n'a-t-elle pas changé quand vous avez modifié `index.html` ?
2. Combien de temps a pris le retour en arrière ? Et dans votre entreprise ?

</div>

**À faire :** supprimez le conteneur, pour libérer la porte 8080.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Arrête et supprime le conteneur ; vos deux images restent
docker rm -f accueil
```

---

<div class="admonition example" markdown>
<p class="admonition-title"><strong>Côté décision : que gagne-t-on à livrer une image ?</strong></p>

| | Livrer des fichiers et une procédure | Livrer une image |
| :--- | :--- | :--- |
| **Délai** | une installation à suivre pas à pas | une commande |
| **Coût** | chaque serveur se prépare à la main | une recette à maintenir avec le projet |
| **Risque** | « chez moi, ça marche » ; retour en arrière incertain | même boîte partout ; l'ancienne version reste prête |

**La question à poser à votre équipe :** « Si la version d'hier pose problème, combien de temps pour remettre la précédente ? »

</div>

---

## À retenir

* Le **Dockerfile** est la recette, l'**image** est la boîte fermée, le **conteneur** est la boîte en marche.
* `FROM` : d'où l'on part. `COPY` : ce que l'on ajoute.
* Une image est **figée** : pour changer, on en fabrique une nouvelle, avec un nouveau numéro.
* L'ancienne version reste là : revenir en arrière prend quelques secondes.

Une page, c'est une boîte. Mais Padel365 en a trois : une base de données, une API et un site. Comment les lancer ensemble ?

---

## Critères de Validation (Checklist)

- [ ] `Welcome to nginx!` s'est affiché dans votre navigateur.
- [ ] Votre page s'est affichée, avec votre prénom.
- [ ] `docker images accueil` montre deux versions, `1.0` et `1.1`.
- [ ] Vous êtes revenu à la version 1.0 sans rien reconstruire.

---

👉 Rendez-vous à la [partie 3 : Lire le Dockerfile de l'API](../3-Dockerfile-API/README.md).
