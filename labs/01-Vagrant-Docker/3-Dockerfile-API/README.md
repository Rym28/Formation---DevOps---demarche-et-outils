# Atelier 01, partie 3 : Lire le Dockerfile de l'API

### Objectifs Pédagogiques :
* **Lire** un Dockerfile **multi-stage** et dire à quoi sert chaque ligne.
* **Expliquer** pourquoi l'image livrée est plus légère et plus sûre que l'image construite en une seule étape.
* **Publier** une image dans le registre de l'usine : la commande que le pipeline de l'Atelier 02 utilisera.
* *S'il reste du temps :* **construire** les deux images de l'API et les **comparer**.

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 6 · standardiser les livrables (chapitre 2, la virtualisation des environnements).
* **Vu juste avant :** votre premier Dockerfile, à la [partie 2](../2-Premiere-Image/README.md) (`FROM`, `COPY`, `docker build`).
* **Exercice 1 :** tout est donné sur cette page. Vous **lisez**, vous ne tapez rien.
* **Exercice 2 :** trois commandes dans le terminal `bootstrap` de l'[Atelier 00](../../00-Preparer-Environnement/README.md), avec votre jeton GitLab et l'image `accueil:1.0` de la partie 2.
* **Exercices 3 et 4, facultatifs :** construire vous-même les images de l'API, s'il reste du temps, ou après la formation.

</div>

---

## Contexte Métier

À la partie 2, votre Dockerfile tenait en deux lignes : une page, et un serveur web déjà prêt. L'API de Padel365 demande plus de travail : elle est écrite en Java, et il faut d'abord la **fabriquer**.

Léa veut une image légère, sans ses outils de fabrication, et qui ne tourne pas avec tous les droits. La même image servira de son poste à la production.

```text
Dockerfile ──docker build──► image ──docker push──► registre de l'usine ──docker run──► conteneurs
(la recette)                (le modèle)            (le lieu de stockage)                          (les instances)
```

---

## Exercice 1 : Lire la recette de l'API

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un Dockerfile **traduit** en instructions ce que l'équipe de développement fait pour fabriquer, puis lancer l'application.
* **Fabriquer** et **lancer** demandent des outils différents : le **multi-stage** fabrique dans une étape et ne livre que le résultat.

</div>

### Étape 1 : Connaître l'application

Pas besoin de savoir programmer en Java : voici ce qu'il faut savoir de l'API pour la mettre dans une image.

<div class="admonition info" markdown>
<p class="admonition-title"><strong>Fiche de l'application : API Padel365</strong></p>

```text
 CE QUE L'ÉQUIPE ÉCRIT          CE QUI LE FABRIQUE         CE QUI EST LIVRÉ          CE QUI LE FAIT TOURNER
 code source (.java)  ───────►  Maven + JDK      ───────►  padel365-api.jar  ──────► JRE  (java -jar …)
 + pom.xml                      télécharge les             un seul fichier           l'API écoute
   (liste des bibliothèques)    bibliothèques, compile     qui contient tout         sur le port 8080
```

| Mot | Ce qu'il veut dire |
| :--- | :--- |
| **Maven** | l'outil de Léa pour le Java : il lit `pom.xml`, télécharge les bibliothèques, puis fabrique le JAR |
| **JDK** | Java complet, avec de quoi fabriquer |
| **JAR** | le fichier unique produit par Maven, ici `padel365-api.jar` |
| **JRE** | Java réduit à ce qu'il faut pour lancer un JAR |

En une image : **Maven et le JDK sont la cuisine, le JAR est le plat, le JRE est le micro-ondes.** On ne livre au client que le plat et le micro-ondes.

</div>

### Étape 2 : Lire le Dockerfile

**À faire :** lisez le Dockerfile ci-dessous, puis le tableau qui le suit. C'est le vrai Dockerfile de Padel365 : l'usine s'en sert à l'Atelier 02.

```dockerfile
# --- Étape 1 « build » : la cuisine (Maven + JDK) ---
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
# d'abord la liste des bibliothèques, puis leur téléchargement
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
# ensuite le code, et la fabrication du JAR
COPY src ./src
RUN mvn -B -q package -DskipTests

# --- Étape 2 : l'image livrée (JRE + JAR, sans droits d'administrateur) ---
FROM eclipse-temurin:21-jre-alpine
RUN apk upgrade --no-cache
WORKDIR /app
RUN addgroup -S -g 10001 app && adduser -S -u 10001 -G app app
COPY --from=build /src/target/padel365-api.jar app.jar
USER 10001
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s \
  CMD wget -qO- http://127.0.0.1:8080/actuator/health || exit 1
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "app.jar"]
```

| Ligne | Ce qu'elle fait |
| :--- | :--- |
| `FROM … AS build` | part d'une image qui contient Java et Maven, et nomme cette étape `build` |
| `WORKDIR /src` | « travaille dans ce dossier » ; Docker le crée s'il manque |
| `COPY pom.xml .` puis `RUN … go-offline` | copie la liste des bibliothèques, puis les télécharge. Placées **avant** le code, elles restent en mémoire (le « cache ») tant que la liste ne change pas |
| `COPY src ./src` puis `RUN … package` | copie le code, puis Maven fabrique le JAR. `RUN` s'exécute **une fois, pendant** `docker build` |
| `FROM eclipse-temurin:21-jre-alpine` | **repart de zéro**, avec seulement le JRE, sur Alpine, un Linux très léger |
| `RUN apk upgrade` | installe les correctifs de sécurité parus depuis la publication de l'image |
| `RUN addgroup … adduser …` | crée l'utilisateur `app`, numéro (UID) `10001` |
| `COPY --from=build …` | va chercher le JAR dans l'étape `build`, et **laisse tout le reste** |
| `USER 10001` | l'application tournera sous cet utilisateur, sans droits d'administrateur |
| `EXPOSE 8080` | note le port où l'API répond. Cela n'ouvre rien : c'est `-p`, au lancement, qui ouvre |
| `HEALTHCHECK` | toutes les 30 secondes, Docker demande à l'API si elle va bien ; il affiche alors `healthy` |
| `ENTRYPOINT` | la commande lancée **à chaque démarrage** d'un conteneur ; Java prend au plus 75 % de la mémoire donnée |

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Quelles lignes ne servent qu'à **fabriquer** ? Partent-elles en production ?
2. Quelle ligne fait le pont entre les deux étapes ? Que prend-elle, que laisse-t-elle ?
3. `RUN` et `ENTRYPOINT` : laquelle s'exécute pendant `docker build`, laquelle à chaque démarrage ?
4. Sous quel utilisateur tourne l'API ? Pourquoi est-ce important si quelqu'un pénètre dans l'application ?

</div>

### Étape 3 : Lire le résultat de la construction

L'équipe a aussi écrit une version **en une seule étape** : elle fabrique et lance dans la même image. Voici ce que donnent les deux images, une fois construites.

<div class="admonition example" markdown>
<p class="admonition-title"><strong>Résultat de la construction (donné)</strong></p>

```text
$ docker images padel365/api
REPOSITORY     TAG      SIZE
padel365/api   dev      ≈ 430MB      ← multi-stage
padel365/api   simple   ≈ 1.13GB     ← une seule étape

$ docker inspect padel365/api:simple | grep User      (aucune ligne : root, l'administrateur)
$ docker inspect padel365/api:dev | grep User
            "User": "10001",
```

</div>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

5. Quel rapport de taille entre les deux images ? Qu'est-ce qui est resté dans la « cuisine » ?
6. Moins de choses dans l'image : qu'y gagne-t-on, en plus de la place ?

</div>

---

## Exercice 2 : Publier votre image dans le registre

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Une image construite sur `bootstrap` n'existe que sur `bootstrap`. Pour la donner à un autre serveur, on la **publie** dans un **registre**, ici celui de GitLab.
* Le nom complet d'une image dit **où** elle est rangée : `registre/groupe/projet/image:tag`. C'est ce nom que vous compléterez dans le pipeline de l'Atelier 02.

</div>

**À faire :** publiez l'image `accueil:1.0` de la partie 2. Elle est déjà sur `bootstrap` : rien à reconstruire.

**AWS CloudShell, dossier `~`**

```bash
# Ouvre un terminal sur la machine bootstrap
ssh bootstrap
```

**Terminal `bootstrap`, dossier `~`**

```bash
# 1. Se connecter au registre de l'usine : votre identifiant GitLab, puis votre jeton comme mot de passe
docker login $REGISTRE
# 2. Donner à l'image son nom complet dans le registre, avec votre prénom comme tag
docker tag accueil:1.0 $REGISTRE/padel365/padel365/accueil:<prenom>
# 3. L'envoyer au registre
docker push $REGISTRE/padel365/padel365/accueil:<prenom>
```

| Commande | Ce qu'elle fait |
| :--- | :--- |
| `docker login` | ouvre l'accès au registre ; à faire une fois par machine |
| `docker tag` | ajoute un **deuxième nom** à la même image : rien n'est copié |
| `docker push` | envoie les couches de l'image ; celles déjà présentes dans le registre ne voyagent pas |

Résultat attendu : `Login Succeeded`, puis la dernière ligne de `docker push` commence par `<prenom>: digest: sha256:…`.

**À faire :** dans GitLab, ouvrez le projet `padel365/padel365` → **Deploy** → **Container Registry** → `accueil` et retrouvez votre tag.

![Registre GitLab : un dépôt d'images, ses tags, et le bouton pour copier le nom complet](img/atelier03-gitlab-registre-tag.png)

<details class="tip" markdown>
<summary><strong>Indice : un message d'erreur</strong></summary>

* **`denied` ou `unauthorized`** : la connexion a échoué. Relancez `docker login $REGISTRE` et collez bien le **jeton**, pas votre mot de passe GitLab.
* **`No such image: accueil:1.0`** : l'image de la partie 2 manque. Tapez `atelier 01-2`, puis reconstruisez-la : `docker build -t accueil:1.0 .`
* **`invalid reference format`** : il reste `<prenom>` dans la commande. Remplacez-le par votre prénom, sans accent ni espace.

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

7. Dans `$REGISTRE/padel365/padel365/accueil:<prenom>`, où sont le registre, le projet, l'image et le tag ?
8. Pourquoi ne publie-t-on jamais une image de production sous le tag `latest` ?

</div>

---

## S'il reste du temps : construire vous-même

Les exercices 3 et 4 sont **facultatifs**. Ils refont, dans le terminal, ce que vous venez de lire.

### Préparer le dossier de l'API

**Terminal `bootstrap`, dossier `~`**

```bash
# Prépare le terminal pour cet atelier : Padel365, avec le Dockerfile de l'exercice 1
atelier 01-3
# Les deux Dockerfile de l'API
ls api
```

Résultat attendu : `api` contient `Dockerfile` (multi-stage), `Dockerfile.simple` (une seule étape), `pom.xml` et `src`.

<details class="info" markdown>
<summary><strong>Que fait la commande <code>atelier 01-3</code> ?</strong></summary>

1. Elle met à jour le dépôt de la formation et clone Padel365 dans `~/padel365` s'il n'y est pas encore (Git demande alors votre identifiant GitLab, puis votre **jeton** comme mot de passe).
2. Elle range vos modifications en cours sans les perdre (`git stash list` pour les retrouver).
3. Elle place le dépôt sur la branche `pratique-3.1-depart`, puis y dépose le Dockerfile de l'exercice 1, dans `api/Dockerfile`.

Elle vous laisse dans `~/padel365`. Pour repartir de zéro, relancez-la.

</details>

### Exercice 3 : Construire et comparer

**À faire :** construisez les deux images, puis vérifiez le résultat de l'exercice 1, étape 3. Chaque construction prend deux à trois minutes la première fois : Maven télécharge les bibliothèques.

**Terminal `bootstrap`, dossier `~/padel365`**

```bash
# L'image en une seule étape
#   -f : le Dockerfile à utiliser ; -t : le nom de l'image ; api : le dossier du code (le « contexte »)
docker build -f api/Dockerfile.simple -t padel365/api:simple api
# L'image multi-stage (sans -f, Docker prend api/Dockerfile)
docker build -t padel365/api:dev api
# Les deux images, avec leur taille
docker images padel365/api
# L'utilisateur prévu par chaque image
docker inspect padel365/api:simple | grep User
docker inspect padel365/api:dev | grep User
# Les couches de l'image dev : ni Maven ni le code source
docker history padel365/api:dev
# Publie l'image dev, comme à l'exercice 2
docker tag padel365/api:dev $REGISTRE/padel365/padel365/api:<prenom>
docker push $REGISTRE/padel365/padel365/api:<prenom>
```

### Exercice 4 : Le cache de construction

**À faire :** modifiez une ligne de code Java sans toucher à `pom.xml`, puis reconstruisez.

**Terminal `bootstrap`, dossier `~/padel365`**

```bash
# Modifiez un commentaire : « quelle version tourne » devient « quelle version de Padel365 tourne » (Ctrl+S, Ctrl+Q)
micro api/src/main/java/fr/padel365/version/VersionController.java
# Reconstruit : repérez les étapes marquées CACHED, et la durée sur la ligne [+] Building …s
docker build -t padel365/api:dev api
```

<details class="example" markdown>
<summary><strong>Résultat attendu</strong></summary>

`COPY pom.xml .` et `RUN mvn -B -q dependency:go-offline` sont `CACHED` ; `COPY src ./src` et `RUN mvn -B -q package` sont rejouées. La construction prend une fraction du temps de la première.

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

9. Pourquoi `COPY src ./src` est-elle rejouée, et pas le téléchargement des bibliothèques ?

</div>

<details class="tip" markdown>
<summary><strong>Pour aller plus loin : sous le capot, et les vulnérabilités</strong></summary>

`docker` n'est qu'un client : il parle au service `dockerd`, qui confie chaque conteneur à `containerd`, puis à `runc`. Kubernetes parle directement à `containerd` : les mêmes images y tournent.

```bash
# Deux blocs : Client (la commande docker) et Server (dockerd, containerd, runc)
docker version
# Trivy compare les paquets de chaque image à une liste de failles connues (la première fois, il télécharge cette liste)
trivy image --severity HIGH,CRITICAL --quiet --pkg-types os --table-mode summary padel365/api:simple
trivy image --severity HIGH,CRITICAL --quiet --pkg-types os --table-mode summary padel365/api:dev
```

Moins de paquets, moins de failles. Dans l'usine, ce contrôle bloque une image dangereuse : vous le verrez à l'Atelier 02.

</details>

---

## À retenir

* Un Dockerfile **multi-stage** fabrique dans une étape et ne livre que le résultat : une image près de trois fois plus petite, sans outils de fabrication.
* `COPY --from=build` : on prend le plat, on laisse la cuisine.
* `USER` : l'application tourne **sans droits d'administrateur**.
* `RUN` s'exécute pendant la construction ; `ENTRYPOINT` (ou `CMD`) à chaque démarrage.
* Pour donner une image à un autre serveur : `docker login`, `docker tag` avec le nom complet, `docker push`. Jamais de `latest` en production.
* L'**ordre** des lignes fait le cache : les bibliothèques d'abord, le code ensuite.

L'API est maintenant une image : le même livrable, du poste de développement à la production.

---

## Critères de Validation (Checklist)

- [ ] Vous savez dire quelles lignes restent dans la « cuisine » et lesquelles partent en production.
- [ ] Vous savez expliquer `COPY --from=build` et `USER 10001` avec vos mots.
- [ ] Votre image `accueil:<prenom>` apparaît dans le Container Registry du projet `padel365/padel365`.
- [ ] *Facultatif :* `docker images padel365/api` montre l'image `dev` nettement plus petite que l'image `simple`.

---

👉 Rendez-vous à la [partie 4 : Padel365 complète avec Docker Compose](../4-Docker-Compose/README.md).
