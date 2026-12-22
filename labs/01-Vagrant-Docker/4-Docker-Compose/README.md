# Atelier 01, partie 4 : Tout l'environnement avec Docker Compose

### Objectifs Pédagogiques :
* **Décrire** une application complète (base, API, site) dans un seul fichier, `compose.yaml`.
* **Démarrer** cette application en une commande.
* **Vérifier** ce qui est jetable (les conteneurs) et ce qui doit rester (les données).

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 6 · standardiser les livrables (chapitre 2, la virtualisation des environnements).
* **Environnement :** celui de l'[Atelier 00](../../00-Preparer-Environnement/README.md). Docker est installé sur `bootstrap`.
* **Créé à l'Atelier 00 :** votre jeton d'accès GitLab.
* Les mots image, conteneur et Dockerfile sont expliqués aux [parties 2](../2-Premiere-Image/README.md) et [partie 3](../3-Dockerfile-API/README.md).
* Le libellé en gras au-dessus de chaque bloc indique le terminal et le **dossier** où vous placer.

</div>

---

## Contexte Métier

Vous avez fabriqué une image et lancé un conteneur. Léa veut maintenant voir Padel365 en entier. Il lui faut trois conteneurs : une base de données, une API et un site, chacun dans la bonne version, reliés entre eux. À la main, il faut cinq longues commandes, dans le bon ordre. Avec **Docker Compose**, fourni avec Docker, on écrit tout dans un fichier, et une commande suffit.

```text
navigateur ──► web (port 8080) ──► api ──► db (PostgreSQL) ──► volume pgdata (les données)
               └──────────── décrits dans compose.yaml ───────────┘
```

| Mot | Ce qu'il veut dire |
| :--- | :--- |
| **Service** | un morceau de l'application : ici `db`, `api` et `web` ; un service = un conteneur |
| **Registre** | l'endroit où l'on range les images, ici celui de GitLab |
| **Volume** | un espace de stockage qui reste quand le conteneur disparaît |

<div class="admonition info" markdown>
<p class="admonition-title"><strong>Lire un fichier YAML (<code>.yaml</code>)</strong></p>

`compose.yaml` est votre premier fichier **YAML**. Vous en reverrez dans tous les ateliers. Trois règles suffisent pour le lire :

* `nom: valeur` : un réglage et sa valeur (`image: postgres:17-alpine`).
* Le **décalage** (deux espaces) dit à quoi appartient une ligne : tout ce qui est décalé sous `db:` concerne le service `db`. Jamais de tabulation.
* Un **tiret** `-` commence un élément de liste (sous `ports:`, chaque ligne `- "…"` est une porte ouverte).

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
# Prépare l'atelier et affiche l'adresse à ouvrir dans votre navigateur
atelier 01-4
# Se connecte au registre d'images : votre identifiant GitLab, puis votre jeton
docker login $REGISTRE
```

Résultat attendu : `Login Succeeded`. **Notez l'adresse** affichée par `atelier 01-4` : `http://<IP publique de bootstrap>:8080`, la même qu'à la partie 2. Elle sert dans tout l'atelier. Perdue ? `curl -s https://checkip.amazonaws.com` affiche l'IP publique de `bootstrap` : ajoutez `:8080`.

---

## Exercice 1 : Décrire Padel365 dans un fichier

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* `compose.yaml` décrit toute l'application : les services, leurs réglages, les ports, le volume.
* Les services se trouvent **par leur nom**, sans adresse IP.

</div>

**À faire :** ouvrez `compose.yaml`. Lisez-le de haut en bas, puis remplacez les trois `???`.

**Terminal `bootstrap`, dossier `~/atelier-01-4`**

```bash
# Remplacez les trois ??? (Ctrl+S pour enregistrer, Ctrl+Q pour quitter)
micro compose.yaml
```

| N° | Ce qu'il faut écrire | Où le trouver |
| :---: | :--- | :--- |
| ① | le nom du volume qui garde les données | tout en bas du fichier, sous `volumes:` |
| ② | le nom du service de la base de données | le premier service, sous `services:` |
| ③ | le port à ouvrir dans le navigateur | le même qu'à la partie 2, avant les deux-points |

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

## Exercice 2 : Tout démarrer en une commande

**À faire :** démarrez l'application, puis affichez l'adresse du frontend.

**Terminal `bootstrap`, dossier `~/atelier-01-4`**

```bash
# Télécharge les images, démarre les trois services et attend qu'ils soient prêts
docker compose up -d --wait
# L'état des trois services
docker compose ps
# L'adresse du frontend : l'IP publique de bootstrap, suivie du port 8080
echo "http://$(curl -s https://checkip.amazonaws.com):8080"
```

<div class="admonition info" markdown>
<p class="admonition-title"><strong>Ouvrir le frontend dans votre navigateur</strong></p>

Copiez l'adresse affichée par la dernière commande, par exemple `http://203.0.113.10:8080`, et ouvrez-la dans le navigateur de **votre poste**.

* C'est l'**adresse IP publique** de `bootstrap`, la machine AWS où tournent les conteneurs. N'utilisez ni `localhost` ni l'adresse privée en `172.31…` : votre poste ne les joint pas.
* `8080` est le port ③ : le service `web` (le frontend) y répond.
* C'est la même adresse qu'à la partie 2 : elle ne change pas pendant la formation.

</div>

Résultat attendu : trois services `Up`, et le classement des joueurs dans votre navigateur.

![Padel365 servie par Compose : le frontend affiche le classement calculé par l'API à partir de la base](img/atelier04-padel365-compose.png)

<details class="tip" markdown>
<summary><strong>Indice : une erreur au démarrage</strong></summary>

* **`invalid`, `must be`…** : un `???` reste dans le fichier, ou un espace a bougé. Rouvrez `compose.yaml` et comparez avec la réponse. Trop de changements ? `atelier 01-4` redonne un fichier neuf.
* **`denied` ou `unauthorized`** : la connexion au registre a échoué. Relancez `docker login $REGISTRE`.
* **`api` est `unhealthy`** : le nom de la base (②) est mal écrit. Corrigez, puis relancez `docker compose up -d --wait`.
* **La page ne s'ouvre pas** : vérifiez l'adresse : `http://` et non `https://`, port `8080`.
* **Erreur 403 en ajoutant un joueur** : votre `compose.yaml` date d'avant la correction. Relancez `atelier 01-4`, ou ajoutez sous `SPRING_DATASOURCE_PASSWORD:` la ligne `PADEL365_CORS_ORIGINES: "*"` (même décalage). Puis `docker compose up -d --wait`.

</details>

---

## Exercice 3 : Que deviennent les données ?

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Les conteneurs sont **jetables**. Les données sont dans le **volume**, qui leur survit.

</div>

**À faire :** dans Padel365, ouvrez la page **Joueurs** et ajoutez un joueur à votre prénom. Puis supprimez et recréez toute l'application.

**Terminal `bootstrap`, dossier `~/atelier-01-4`**

```bash
# Supprime les trois conteneurs
docker compose down
# Recrée l'application
docker compose up -d --wait
```

Rechargez la page **Joueurs** : votre joueur est-il toujours là ?

**À faire :** recommencez, en supprimant **aussi le volume**.

**Terminal `bootstrap`, dossier `~/atelier-01-4`**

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

## Exercice 4 : Une panne

**À faire :** arrêtez la base, rechargez la page, puis remettez-la en marche.

**Terminal `bootstrap`, dossier `~/atelier-01-4`**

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

* `compose.yaml` décrit toute l'application. Une commande la démarre : `docker compose up`.
* Les services se joignent **par leur nom** ; on n'ouvre que le port utile.
* Les données durables vont dans un **volume**.
* Compose pilote **une seule machine** : parfait pour un poste ou une petite recette.

À la partie 2, vous avez fabriqué votre image à la main ; à la partie 3, vous avez lu le Dockerfile de l'API. Les images `api:1.4.0` et `web:1.4.0`, elles, sont fabriquées par une **usine logicielle**, qui les teste à chaque modification du code. C'est l'Atelier 02.

---

## Critères de Validation (Checklist)

- [ ] `docker compose ps` montrait trois services `Up`, et le classement s'affichait.
- [ ] Votre joueur a survécu à `down`, pas à `down -v`.
- [ ] Vous savez expliquer la différence entre un conteneur et un volume.

---

👉 Rendez-vous à l'[Atelier Git : Les gestes de base](../../02-0-Git/README.md).
