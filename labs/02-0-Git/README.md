# Atelier Git : Les gestes de base

### Objectifs Pédagogiques :
* **Récupérer** le code de Padel365 sur votre machine.
* **Ouvrir** une branche, pour travailler sans gêner personne.
* **Enregistrer** une modification, avec son auteur et sa raison.
* **Envoyer** votre travail à GitLab, et l'y retrouver.

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 3 · connaître les composants d'une usine logicielle (chapitre 3).
* **Environnement :** celui de l'[Atelier 00](../00-Preparer-Environnement/README.md). **Créé à l'Atelier 00 :** votre jeton d'accès GitLab.
* Vous utilisez déjà Git ? Faites l'atelier en quelques minutes, puis aidez votre binôme : ces gestes servent à l'Atelier 02.
* Remplacez partout `<prenom>` par votre prénom en minuscules, sans accent (exemple : `lea`).

</div>

---

## Contexte Métier

Léa et Hugo modifient le même code. Avant, ils s'envoyaient des fichiers par messagerie : personne ne savait quelle version était la bonne.

**Git** garde l'histoire du code : chaque modification, son auteur, sa raison. **GitLab** range ce code au même endroit pour toute l'équipe, et lance les contrôles. Il est déjà installé, commun à toute la salle.

```text
GitLab (le dépôt commun)  ──récupérer──►  votre copie sur bootstrap
                          ◄──envoyer───   une branche, avec vos enregistrements
```

| Geste | Commande | Ce qu'il fait |
| :--- | :--- | :--- |
| Se mettre à l'écart | `git switch -c <branche>` | ouvre une branche : vos essais ne gênent personne |
| Choisir | `git add <fichier>` | dit ce qui ira dans le prochain enregistrement |
| Enregistrer | `git commit -m "pourquoi"` | garde une étape, avec son auteur et sa raison |
| Envoyer | `git push` | envoie votre branche à GitLab |

---

## Étape 0 : Récupérer le code

**AWS CloudShell, dossier `~`**

```bash
# Ouvre un terminal sur la machine bootstrap
ssh bootstrap
```

**Terminal `bootstrap`, dossier `~`**

```bash
# Récupère le code de Padel365 dans ~/padel365 ; Git demande votre identifiant GitLab, puis votre jeton
atelier git
# Votre nom et votre adresse, qui signeront vos enregistrements
git config --global user.name "<Prénom Nom>"
git config --global user.email "<prenom>@padel365.local"
```

Quand Git demande le mot de passe, collez votre **jeton**, pas votre mot de passe GitLab. Rien ne s'affiche pendant la saisie : c'est normal.

---

## Exercice 1 : Regarder l'histoire

**À faire :** affichez les derniers enregistrements du projet, puis l'état de votre copie.

**Terminal `bootstrap`, dossier `~/padel365`**

```bash
# Les cinq derniers enregistrements : un numéro, puis la raison
git log --oneline -5
# Sur quelle branche êtes-vous ? Avez-vous modifié quelque chose ?
git status
```

Résultat attendu : une seule ligne d'histoire pour l'instant, `feat: application Padel365 1.4.0`, puis `On branch main` et `nothing to commit, working tree clean`.

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Sur quelle branche êtes-vous ? Que veut dire `nothing to commit` ?

</div>

---

## Exercice 2 : Ouvrir votre branche, puis enregistrer

**À faire :** ouvrez une branche à votre nom, créez un petit fichier, puis enregistrez-le.

**Terminal `bootstrap`, dossier `~/padel365`**

```bash
# Ouvre la branche essai/<prenom> et s'y place
git switch -c essai/<prenom>
# Crée un fichier qui vous présente
echo "<Prénom> rejoint l'équipe Padel365" > equipe-<prenom>.txt
# Git voit un fichier nouveau, pas encore choisi (en rouge)
git status
# Choisit ce fichier pour le prochain enregistrement (il passe en vert)
git add equipe-<prenom>.txt
# Enregistre, avec la raison
git commit -m "docs: présenter <prenom> à l'équipe"
# Votre enregistrement est en tête de l'histoire
git log --oneline -3
```

<details class="tip" markdown>
<summary><strong>Indice : une erreur ?</strong></summary>

* **`a branch named … already exists`** : vous recommencez l'atelier. Utilisez `git switch essai/<prenom>`.
* **`Please tell me who you are`** : la configuration de l'étape 0 manque. Relancez les deux lignes `git config`.
* **`nothing added to commit`** : le `git add` a été oublié, ou le nom du fichier est mal écrit.

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Après le `git commit`, votre binôme voit-il déjà votre fichier dans GitLab ? Pourquoi ?

</div>

---

## Exercice 3 : Envoyer à GitLab

**À faire :** envoyez votre branche, puis retrouvez-la dans GitLab.

**Terminal `bootstrap`, dossier `~/padel365`**

```bash
# Envoie votre branche à GitLab ; -u la relie à sa copie sur le serveur
git push -u origin essai/<prenom>
```

**À faire :** dans GitLab, ouvrez le projet `padel365/padel365` → **Code** → **Branches**. Trouvez `essai/<prenom>`, ouvrez-la, puis cliquez sur votre fichier. Regardez aussi la branche de votre binôme.

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Quelle différence entre `git commit` et `git push` ?
2. Votre fichier est-il sur la branche `main` ? Pourquoi est-ce une bonne chose ?

</div>

**À faire :** pour finir, supprimez votre branche de GitLab. Elle ne servait qu'à l'essai.

**Terminal `bootstrap`, dossier `~/padel365`**

```bash
# Supprime la branche essai/<prenom> sur GitLab ; votre copie locale reste
git push origin --delete essai/<prenom>
```

---

<div class="admonition example" markdown>
<p class="admonition-title"><strong>Côté décision : pourquoi tout passe par Git ?</strong></p>

| | Fichiers envoyés par messagerie | Code dans Git |
| :--- | :--- | :--- |
| **Délai** | on cherche la bonne version | la dernière version est toujours au même endroit |
| **Coût** | des heures perdues à fusionner à la main | un outil, et quatre gestes à apprendre |
| **Risque** | « qui a changé ça, et pourquoi ? » : personne ne sait | chaque modification a un auteur, une date et une raison |

**La question à poser à votre équipe :** « Pour la version en production, sait-on qui a changé quoi, et pourquoi ? »

</div>

---

## À retenir

* Une **branche** permet d'essayer sans gêner personne.
* `git add` choisit, `git commit` enregistre **chez vous**, `git push` envoie **à GitLab**.
* Chaque enregistrement garde son auteur, sa date et sa raison : écrivez **pourquoi**, pas seulement quoi.

À l'Atelier 02, vous ferez les mêmes gestes avec un vrai fichier : le pipeline. Et cette fois, GitLab le lira, et lancera les contrôles.

---

## Critères de Validation (Checklist)

- [ ] `git log --oneline -3` montre votre enregistrement en tête.
- [ ] Votre branche `essai/<prenom>` est apparue dans GitLab, avec votre fichier.
- [ ] Vous savez dire la différence entre `git commit` et `git push`.

---

👉 Rendez-vous à l'[Atelier 02 : L'usine logicielle teste, construit et analyse](../02-Usine-Logicielle-CI/README.md).
