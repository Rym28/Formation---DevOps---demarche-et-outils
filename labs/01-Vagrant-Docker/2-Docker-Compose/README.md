# Atelier 01, partie 2 : Tout l'environnement avec Docker Compose

### Objectifs Pédagogiques :
* **Lancer** un premier conteneur et l'ouvrir dans le navigateur.
* **Décrire** une application complète (base, API, site) dans un seul fichier, `compose.yaml`.
* **Démarrer** cette application en une commande.
* **Vérifier** ce qui est jetable (les conteneurs) et ce qui doit rester (les données).

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 6 · standardiser les livrables (chapitre 2, la virtualisation des environnements).
* **Environnement :** celui de l'[Atelier 00](../../00-Preparer-Environnement/README.md). Docker est installé sur `bootstrap`.
* **Créé à l'Atelier 00 :** votre jeton d'accès GitLab.
* Cette partie ne dépend pas de la partie 1.
* Le libellé en gras au-dessus de chaque bloc indique le terminal et le **dossier** où vous placer.

</div>

---

## Contexte Métier

Le poste de Nora est prêt. Elle veut maintenant voir Padel365 fonctionner. Il lui faut une base de données, une API et un site, chacun dans la bonne version, reliés entre eux. À la main, c'est une matinée. Avec Docker Compose, c'est une commande.

```text
navigateur ──► web (port 8080) ──► api ──► db (PostgreSQL) ──► volume pgdata (les données)
               └──────────── décrits dans compose.yaml ───────────┘
```

| Mot | Ce qu'il veut dire |
| :--- | :--- |
| **Image** | le modèle prêt à l'emploi : l'application et tout ce dont elle a besoin |
| **Conteneur** | une image en marche ; on le supprime et on le recrée en quelques secondes |
| **Registre** | l'endroit où l'on range les images, ici celui de GitLab |
| **Volume** | un espace de stockage qui reste quand le conteneur disparaît |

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
# Se connecte au registre d'images : votre identifiant GitLab, puis votre jeton
docker login $REGISTRE
```

Résultat attendu : `Login Succeeded`. **Notez l'adresse** affichée par `atelier 01-2` (`http://…:8080`) : elle sert dans tout l'atelier.

---

## Exercice 1 : Un premier conteneur

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un conteneur démarre en quelques secondes, sans rien installer sur la machine.
* Il est fermé par défaut : on choisit la **porte** (le port) que l'on ouvre.

</div>

**À faire :** lancez un serveur web, puis ouvrez l'adresse notée à l'étape 0 dans votre navigateur.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Lance le serveur web Nginx ; son port 80 devient le port 8080 de bootstrap
docker run -d --name accueil -p 8080:80 nginx:1.29-alpine
# Les conteneurs en marche
docker ps
```

Résultat attendu : le navigateur affiche `Welcome to nginx!`.

**À faire :** supprimez ce conteneur, puis rechargez la page : elle ne répond plus.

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

## Exercice 2 : Décrire Padel365 dans un fichier

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* `compose.yaml` décrit toute l'application : les services, leurs réglages, les ports, le volume.
* Les services se trouvent **par leur nom**, sans adresse IP.

</div>

**À faire :** ouvrez `compose.yaml`. Lisez-le de haut en bas, puis remplacez les trois `???`.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Remplacez les trois ??? (Ctrl+S pour enregistrer, Ctrl+Q pour quitter)
micro compose.yaml
```

| N° | Ce qu'il faut écrire | Où le trouver |
| :---: | :--- | :--- |
| ① | le nom du volume qui garde les données | tout en bas du fichier, sous `volumes:` |
| ② | le nom du service de la base de données | le premier service, sous `services:` |
| ③ | le port à ouvrir dans le navigateur | le même qu'à l'exercice 1 |

<details class="success" markdown>
<summary><strong>Réponse : les trois <code>???</code></strong></summary>

| N° | Réponse |
| :---: | :--- |
| ① | `- pgdata:/var/lib/postgresql/data` |
| ② | `jdbc:postgresql://db:5432/padel365` |
| ③ | `- "8080:8080"` |

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Seul le service `web` ouvre un port. Pourquoi ne pas en ouvrir un pour la base ?
2. Le mot de passe n'est pas dans `compose.yaml`, mais dans un fichier `.env` à part. Lequel des deux va dans Git ?

</div>

---

## Exercice 3 : Tout démarrer en une commande

**À faire :** démarrez l'application, puis rechargez la page dans votre navigateur.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Télécharge les images, démarre les trois services et attend qu'ils soient prêts
docker compose up -d --wait
# L'état des trois services
docker compose ps
```

Résultat attendu : trois services `Up`, et le classement des joueurs dans votre navigateur.

![Padel365 servie par Compose : le frontend affiche le classement calculé par l'API à partir de la base](img/atelier04-padel365-compose.png)

<details class="tip" markdown>
<summary><strong>Indice : une erreur au démarrage</strong></summary>

* **`invalid`, `must be`…** : un `???` reste dans le fichier, ou un espace a bougé. Rouvrez `compose.yaml` et comparez avec la réponse. Trop de changements ? `atelier 01-2` redonne un fichier neuf.
* **`denied` ou `unauthorized`** : la connexion au registre a échoué. Relancez `docker login $REGISTRE`.
* **`api` est `unhealthy`** : le nom de la base (②) est mal écrit. Corrigez, puis relancez `docker compose up -d --wait`.
* **La page ne s'ouvre pas** : vérifiez l'adresse : `http://` et non `https://`, port `8080`.

</details>

---

## Exercice 4 : Que deviennent les données ?

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Les conteneurs sont **jetables**. Les données sont dans le **volume**, qui leur survit.

</div>

**À faire :** dans Padel365, ouvrez la page **Joueurs** et ajoutez un joueur à votre prénom. Puis supprimez et recréez toute l'application.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Supprime les trois conteneurs
docker compose down
# Recrée l'application
docker compose up -d --wait
```

Rechargez la page **Joueurs** : votre joueur est-il toujours là ?

**À faire :** recommencez, en supprimant **aussi le volume**.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Supprime les conteneurs ET le volume (-v)
docker compose down -v
# Recrée l'application
docker compose up -d --wait
```

Rechargez encore la page **Joueurs**.

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Votre joueur a survécu à la première suppression, pas à la seconde. Pourquoi ?
2. Le volume est sur le disque de `bootstrap`. Suffit-il pour la production, ou faut-il autre chose ?

</div>

---

## Exercice 5 : Une panne

**À faire :** arrêtez la base, rechargez la page, puis remettez-la en marche.

**Terminal `bootstrap`, dossier `~/atelier-01-2`**

```bash
# Arrête la base de données
docker compose stop db
# Les services encore en marche
docker compose ps
```

Rechargez la page : le site s'affiche, mais le classement ne vient plus.

```bash
# Remet la base en marche, puis rechargez la page
docker compose start db
# À la fin : supprime tout
docker compose down -v
```

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Compose pilote **une seule** machine. Que devient Padel365 si c'est `bootstrap` qui tombe ?

</div>

---

<div class="admonition example" markdown>
<p class="admonition-title"><strong>Côté décision : pourquoi passer aux conteneurs ?</strong></p>

| | Application installée sur un serveur | Application en conteneurs |
| :--- | :--- | :--- |
| **Délai** | installation propre à chaque serveur | la même commande partout, en quelques secondes |
| **Coût** | une machine par application, souvent peu utilisée | plusieurs applications par machine ; une compétence à acquérir dans l'équipe |
| **Risque** | « chez moi, ça marche » | même image du poste à la production ; mais un seul hôte reste un point de panne, et les images doivent être mises à jour |

**La question à poser à votre équipe :** « Pour chaque application, sait-on quelle version exacte tourne en production ? »

</div>

---

## À retenir

* Une **image** est un modèle ; un **conteneur** est une image en marche, jetable.
* `compose.yaml` décrit toute l'application. Une commande la démarre : `docker compose up`.
* Les services se joignent **par leur nom** ; on n'ouvre que le port utile.
* Les données durables vont dans un **volume**.
* Compose pilote **une seule machine** : parfait pour un poste ou une petite recette.

Mais d'où viennent les images `api:1.4.0` et `web:1.4.0` ? L'Atelier 02 les fait construire, tester et analyser par l'**usine logicielle**, à chaque modification du code.

---

## Critères de Validation (Checklist)

- [ ] `Welcome to nginx!` s'est affiché dans votre navigateur.
- [ ] `docker compose ps` montrait trois services `Up`, et le classement s'affichait.
- [ ] Votre joueur a survécu à `down`, pas à `down -v`.
- [ ] Vous savez expliquer la différence entre une image, un conteneur et un volume.

---

👉 Rendez-vous à l'[Atelier 02 : L'usine logicielle teste, construit et analyse](../../02-Usine-Logicielle-CI/README.md). Groupe en avance : [partie 3 (facultative), construire les images de Padel365](../3-Images-Docker/README.md).
