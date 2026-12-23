# Atelier 06 : Comprendre un incident avec ELK

### Objectifs Pédagogiques :
* **Centraliser** les journaux de plusieurs serveurs au même endroit.
* **Transformer** une ligne de texte en champs que l'on peut filtrer.
* **Enquêter** sur un incident dans Kibana, sans se connecter à aucun serveur.
* **Écrire** un plan de monitoring : quoi surveiller, à partir de quel seuil, qui prévenir.

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Objectif de la formation :** 2 · mesurer les enjeux ; 5 · identifier les étapes de mise en œuvre et les risques (chapitre 7, le monitoring applicatif).
* **Environnement :** celui de l'[Atelier 00](../00-Preparer-Environnement/README.md).
* **[Atelier 05](../05-Deploiement-Liquibase/README.md) :** pas obligatoire. La commande `atelier 06` crée les serveurs et déploie Padel365 si besoin (elle demande alors votre identifiant et votre jeton GitLab).
* Le libellé en gras au-dessus de chaque bloc indique le terminal et le **dossier** où vous placer.

</div>

---

## Contexte Métier

À l'Atelier 05, Padel365 a été livrée en recette et en production, en quelques minutes. Les serveurs tournent ; chacun écrit ses journaux dans son coin.

Samedi, 10 h. Des joueurs écrivent : « le classement ne s'affiche pas, enfin, une fois sur trois ». Hugo se connecte au serveur de recette, puis à celui de production, ouvre des fichiers, cherche « error » à la main. Une heure plus tard, il ne sait toujours pas depuis quand, ni pour qui.

L'équipe veut **un seul endroit** où chercher, ouvert aussi à Léa, qui n'a pas accès aux serveurs.

```text
padel365-recette     ── Filebeat ──┐
                                   ├──► Logstash ──► Elasticsearch ──► Kibana ──► votre navigateur
padel365-production  ── Filebeat ──┘    découpe       range, indexe     montre
                                        └──────────── sur bootstrap ───────────┘
```

**E**lasticsearch range les journaux et y cherche très vite ; **L**ogstash les reçoit et les découpe ; **K**ibana les montre. Sur chaque serveur, un petit agent, **Filebeat**, les envoie.

<div class="admonition info" markdown>
<p class="admonition-title"><strong>Pas besoin de connaître ELK</strong></p>

Un **journal** (*log*) est un fichier où un programme écrit une ligne à chaque événement : une page demandée, une erreur. ELK réunit les journaux de tous les serveurs au même endroit, les découpe en **champs** (l'heure, la page, le code d'erreur) et permet de les chercher depuis un navigateur. Tout est déjà installé sur `bootstrap`, dans des conteneurs.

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
# Prépare les serveurs, Padel365 et les fichiers ELK ; affiche vos accès à Kibana
atelier 06
```

**Notez** l'adresse, l'identifiant et le mot de passe de Kibana. Pour les relire : `cat kibana.txt`.

<details class="tip" markdown>
<summary><strong>Indice : <code>atelier 06</code> demande votre jeton GitLab</strong></summary>

Quand les serveurs de Padel365 ne sont pas encore prêts, `atelier 06` les crée et y déploie l'application. Elle demande alors votre identifiant GitLab, puis votre **jeton d'accès** : il sert à télécharger les images du registre. Rien ne s'affiche pendant que vous le collez : c'est normal.

Reprenez le jeton créé à l'Atelier 00. Si vous ne l'avez plus, créez-en un nouveau (GitLab n'affiche un jeton qu'une seule fois) :

1. GitLab → votre avatar → *Edit profile* → *Access* → *Personal access tokens* → *Generate token* → *Legacy token* ;
2. nom `formation`, portées `read_repository`, `write_repository`, `read_registry` et `write_registry`, puis *Generate token* ;
3. copiez le jeton tout de suite, collez-le dans le terminal, et ne l'écrivez jamais dans un fichier du dépôt.

**Point 1 :** sur la page *Personal access tokens*, le bouton *Generate token* ouvre un menu ; choisissez *Legacy token*.

![Page Personal access tokens : le bouton Generate token et l'entrée Legacy token du menu, encadrés](img/atelier06-gitlab-jeton-menu.png)

**Point 2 :** le nom du jeton. La date d'expiration proposée par défaut convient.

![Formulaire Generate legacy token : le champ Token name rempli avec formation, encadré](img/atelier06-gitlab-jeton-nom.png)

Plus bas, les quatre portées cochées, puis le bouton *Generate token*.

![Les portées read_repository, read_registry, write_repository et write_registry cochées, et le bouton Generate token, encadrés](img/atelier06-gitlab-jeton-portees.png)

Le jeton est refusé (`Déploiement en échec (jeton GitLab incorrect ?)`) : relancez `atelier 06` et collez-le de nouveau, ou créez-en un autre.

</details>

---

## Exercice 1 : Découper une ligne de journal

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un journal brut est une phrase. Pour compter les erreurs, il faut des **champs** : le code, la page, l'heure.

</div>

### Étape 1 : Lire une ligne de journal

Voici une ligne écrite par Nginx, le frontend de Padel365, à chaque page demandée :

```text
172.26.0.4 - - [18/Dec/2026:21:18:03 +0000] "GET /api/classement HTTP/1.1" 503 1065 "-" "curl/8.5.0"
```

On y lit, dans l'ordre : l'adresse du visiteur, l'heure, la page demandée (`/api/classement`), le code de réponse (`503` : le serveur a échoué), la taille de la réponse et le logiciel du visiteur.

Pour compter « toutes les 503 depuis 10 h », chaque morceau doit devenir un **champ**, avec un nom. C'est le travail de Logstash.

### Étape 2 : Lire le fichier de Logstash

**Terminal `bootstrap`, dossier `~/atelier-06`**

```bash
# Affiche la consigne de Logstash : recevoir, découper, ranger
cat elk/logstash/padel365.conf
```

Trois parties, toujours les mêmes : `input` reçoit les lignes de Filebeat ; `filter` les découpe (`grok`, avec un modèle tout fait pour Nginx), met la bonne heure (`date`) et ajoute `niveau : erreur` quand le serveur échoue ; `output` les range dans Elasticsearch, un **index** (un tiroir) par jour.

### Étape 3 : Compléter les trois ???

**À faire :** ouvrez `elk/logstash/padel365.conf` et remplacez les trois `???`.

* le modèle de `grok` : il est donné, `HTTPD_COMBINEDLOG` ;
* le premier code qui signale une erreur **du serveur** (voir l'indice) ;
* le début du nom de l'index : le nom de l'application, en minuscules ; l'exercice 2 cherchera `padel365-*`.

**Terminal `bootstrap`, dossier `~/atelier-06`**

```bash
# Remplacez les trois ???
micro elk/logstash/padel365.conf
```

<details class="tip" markdown>
<summary><strong>Indice : les familles de codes HTTP</strong></summary>

200 : tout va bien. 300 : allez voir ailleurs. 400 : le client s'est trompé (page inconnue). 500 et plus : le serveur a un problème.

</details>

<details class="success" markdown>
<summary><strong>Réponse : les trois <code>???</code></strong></summary>

`HTTPD_COMBINEDLOG`, `500` et `padel365` (en minuscules : Elasticsearch refuse les majuscules).

</details>

### Étape 4 : Démarrer ELK, puis collecter

**À faire :** démarrez ELK, puis installez Filebeat sur les deux serveurs avec Ansible.

**Terminal `bootstrap`, dossier `~/atelier-06`**

```bash
# Démarre les quatre conteneurs et attend qu'ils soient prêts (deux à quatre minutes la première fois)
docker compose up -d --wait
# Installe l'agent de collecte sur la recette et la production
ansible-playbook collecte.yml
# Envoie des visiteurs sur les deux environnements
trafic recette 40
trafic production 40
```

Le quatrième conteneur, `acces`, est la porte qui demande un mot de passe avant Kibana.

Logstash écarte les journaux écrits avant son démarrage (fichier `elk/logstash/historique.conf`) : Kibana ne montre que ce qui se passe pendant l'atelier, pas les déploiements préparés par `atelier 06`.

<details class="tip" markdown>
<summary><strong>Indice : un conteneur ne démarre pas</strong></summary>

* **`logstash`** redémarre en boucle : une erreur dans `padel365.conf`. `docker compose logs --tail 20 logstash` donne la ligne ; corrigez, puis `docker compose restart logstash`.
* **`port is already allocated`** sur 8080 : une autre application l'occupe. Relancez `atelier 06`, qui libère le port.

</details>

---

## Exercice 2 : Enquêter dans Kibana

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Une bonne enquête répond à quatre questions, dans l'ordre : **depuis quand**, **où**, **quoi**, **combien**.

</div>

### Étape 1 : Ouvrir les journaux de Padel365

**À faire :** dans votre navigateur, ouvrez l'adresse de Kibana et connectez-vous. Puis suivez les repères rouges des captures.

**Kibana s'ouvre sur Discover**, la page qui montre les journaux :

![Kibana ouvert sur Discover : repère 1, le nom de la page ; repère 2, la case Ne plus afficher ; repère 3, le bouton Rejeter de l'avertissement de sécurité](img/atelier06-kibana-01-ouverture.png)

* ① Le nom de la page : **Discover**. Vous êtes ailleurs ? Menu **☰** → **Discover**.
* Kibana prévient que « vos données ne sont pas sécurisées » : il a raison. Pour la formation, Elasticsearch est isolé sur un réseau interne et Kibana est derrière un mot de passe ; en production, on active la sécurité d'Elasticsearch et le chiffrement.
* ② Cochez **Ne plus afficher**, puis ③ cliquez sur **Rejeter**. Avec la croix, l'avertissement revient à chaque ouverture de Kibana.

**Créer la vue de données** : la vue dit à Kibana quels journaux lire.

![Le sélecteur des vues de données, en haut à gauche : repère 1 sur Tous les logs](img/atelier06-kibana-02-tous-les-logs.png)

* ① En haut à gauche, cliquez sur **Tous les logs**.

![La liste des vues de données ouverte : repère 1 sur Créer une vue de données](img/atelier06-kibana-03-creer-une-vue.png)

* ① Cliquez sur **Créer une vue de données**.

![Le formulaire Créer une vue de données : repère 1, le modèle padel365-* ; repère 2, le message qui confirme une source ; repère 3, le bouton Enregistrer la vue de données dans Kibana](img/atelier06-kibana-04-modele-padel365.png)

* ① **Modèle d'indexation** : tapez `padel365-`, **sans** l'étoile : Kibana l'ajoute tout seul et affiche `padel365-*`.
* ② À droite, Kibana confirme : « Votre modèle d'indexation correspond à 1 source ». Laissez le reste tel quel.
* ③ Cliquez sur **Enregistrer la vue de données dans Kibana**.

![La vue padel365-* sélectionnée : repère 1 sur son nom, repère 2 sur la période affichée](img/atelier06-kibana-05-vue-creee.png)

* ① La vue `padel365-*` est sélectionnée : les journaux de Padel365 s'affichent.
* ② La période, ici les 15 dernières minutes : elle se change en haut à droite.

### Étape 2 : Provoquer l'incident, puis enquêter

**À faire :** redéployez la production avec 30 % d'erreurs simulées sur l'API, et envoyez des visiteurs.

**Terminal `bootstrap`, dossier `~/atelier-06`**

```bash
# L'heure de Paris, celle qu'affiche Kibana : notez-la, c'est le début de l'incident
TZ=Europe/Paris date +%H:%M
# La même version, mais trois requêtes sur dix échouent
ansible-playbook deployer.yml -e cible=production -e version=1.4.0 -e taux_erreurs=0.3
# Du trafic sur les deux environnements
trafic production 200
trafic recette 200
```

**À faire :** dans Discover, menez l'enquête. Votre seule source : Kibana.

Une recherche s'écrit `champ : valeur`, combinée avec `and`, `or`, `not` ; par exemple `niveau : erreur and environnement : production`. La période se choisit en haut à droite.

**1. Ne garder que les erreurs**

![La recherche niveau : erreur : repère 1 sur la barre de recherche, repère 2 sur le nombre de journaux trouvés](img/atelier06-kibana-06-niveau-erreur.png)

* ① Dans la barre de recherche, tapez `niveau : erreur`, puis **Entrée**.
* ② Le nombre de journaux trouvés. Le graphique montre **quand** ils sont arrivés.

**2. Trois colonnes lisibles**, une par champ : `environnement`, puis `http.response.status_code`, puis `url.original`.

![Ajouter une colonne : repère 1, la recherche de champ ; repère 2, le bouton + du champ environnement](img/atelier06-kibana-07-ajouter-une-colonne.png)

* ① Dans **Rechercher les noms de champs**, à gauche, tapez le nom du champ. La liste en compte plus de cinquante : chercher est plus rapide que faire défiler.
* ② Passez la souris sur le champ, puis cliquez sur son **+** : il devient une colonne.
* Recommencez pour les deux autres champs.

![Les trois colonnes ajoutées : environnement, code de réponse et page demandée](img/atelier06-kibana-08-trois-colonnes.png)

* ① ② ③ Les trois colonnes : **où**, **quel code**, **quelle page**.

**3. Une couleur par environnement**

![Le bouton Pas de répartition au-dessus du graphique : repère 1](img/atelier06-kibana-09-pas-de-repartition.png)

* ① Au-dessus du graphique, cliquez sur **Pas de répartition**.

![La liste Sélectionner le champ de répartition, filtrée sur environnement : repère 1 sur environnement.keyword](img/atelier06-kibana-10-choisir-environnement.png)

* ① Tapez `environnement`, puis choisissez `environnement.keyword`.

![Les erreurs réparties par environnement : repère 1 sur Répartir par environnement.keyword, repère 2 sur la légende des environnements](img/atelier06-kibana-11-erreurs-par-environnement.png)

* ① Le bouton affiche maintenant **Répartir par environnement.keyword**.
* ② La légende : une couleur par environnement touché.

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. **Depuis quand** l'incident dure-t-il ? Que s'est-il passé juste avant ?
2. **Où** : recette, production, ou les deux ?
3. **Quoi** : quelles pages échouent ? La page d'accueil est-elle touchée ?
4. Vous verrez peut-être quelques codes `502` au moment du déploiement. Que se passait-il à cet instant ?

</div>

<details class="tip" markdown>
<summary><strong>Indice : répondre aux questions avec Kibana</strong></summary>

* **Depuis quand :** regardez où les barres du graphique montent, puis comparez avec l'heure notée juste avant la commande `ansible-playbook deployer.yml`. Sans `TZ=Europe/Paris`, `date` donne l'heure UTC de `bootstrap`, une heure de moins que Kibana en hiver.
* **Où :** la répartition `environnement.keyword` colore le graphique, une couleur par environnement. Ne comptez pas les `502` sur `/api/version` : ce sont les vérifications des déploiements (question 4).
* **Quoi :** cliquez sur le champ `url.original` dans la liste à gauche : Kibana affiche ses valeurs les plus fréquentes.
* **Question 4 :** diapositive « Remplacer l'ancienne version : quatre façons ». L'atelier utilise la première : on arrête, on remplace. Que voit le frontend pendant les quelques secondes où l'API redémarre ?
* La méthode : diapositive « Enquêter : quatre questions, dans l'ordre ». Les gestes : diapositive « Kibana : chercher et compter ».

</details>

### Étape 3 : Réparer, et le prouver

**À faire :** remettez la production en état, renvoyez du trafic, et vérifiez dans Kibana que les erreurs s'arrêtent.

**Terminal `bootstrap`, dossier `~/atelier-06`**

```bash
# Redéploie sans les erreurs simulées
ansible-playbook deployer.yml -e cible=production -e version=1.4.0
# De nouveaux visiteurs
trafic production 100
```

Pendant le redéploiement, quelques `502` sur `/api/version` s'ajoutent encore : ce sont ses vérifications, comme à la question 4. Ce qui compte : plus aucune erreur après, sous le nouveau trafic.

---

## Exercice 3 : Écrire le plan de monitoring

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un outil ne surveille rien tout seul : il faut décider **quoi**, **à partir de quand** et **qui agit**.
* On surveille d'abord ce que vit l'utilisateur, ensuite la machine.

</div>

**À faire :** en binôme, choisissez **deux** lignes du plan et complétez-les. La première ligne est un exemple.

| Ce que l'on surveille | Seuil d'alerte | Qui est prévenu, comment | Première action |
| :--- | :--- | :--- | :--- |
| Part des requêtes en erreur (5xx) | plus de 5 % pendant 5 minutes | astreinte, téléphone | revenir à la version précédente |
| Temps de réponse du classement | … | … | … |
| Disque du serveur de base de données | … | … | … |
| Échec d'un déploiement | … | … | … |
| Connexions refusées en grand nombre | … | … | … |

<details class="success" markdown>
<summary><strong>Réponse : un plan possible</strong></summary>

| Ce que l'on surveille | Seuil d'alerte | Qui est prévenu, comment | Première action |
| :--- | :--- | :--- | :--- |
| Temps de réponse du classement | plus de 2 s pour une requête sur vingt, pendant 10 minutes | équipe, messagerie | regarder le dernier déploiement et la charge |
| Disque du serveur de base de données | 80 % : à prévoir ; 90 % : à traiter | exploitation, messagerie puis téléphone | libérer de la place, agrandir le disque |
| Échec d'un déploiement | dès le premier | auteur de la modification, messagerie | lire le journal, revenir en arrière si la production est touchée |
| Connexions refusées en grand nombre | dix fois plus que d'habitude | sécurité, messagerie | chercher une attaque, bloquer l'origine |

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Pourquoi ne pas envoyer une alerte à **chaque** erreur ?
2. Quelles informations ne doivent **jamais** se trouver dans un journal ?

</div>

<details class="tip" markdown>
<summary><strong>Indice : ce que dit le cours</strong></summary>

* **Question 1 :** diapositive « Le plan de monitoring » : une alerte sans action est du bruit. Que se passe-t-il quand le téléphone sonne cent fois par jour ?
* **Question 2 :** diapositive « ELK : du journal brut à la réponse », ligne « À prévoir ». Pensez aussi à ce que contient le coffre de l'Atelier 05.

</details>

<div class="admonition example" markdown>
<p class="admonition-title"><strong>Côté décision : centraliser les journaux ?</strong></p>

| | Journaux sur chaque serveur | Journaux centralisés |
| :--- | :--- | :--- |
| **Délai** | une enquête se compte en heures | quelques minutes, par toute l'équipe |
| **Coût** | presque nul, jusqu'au premier incident | stockage qui grossit vite : fixer une durée de conservation ; une plateforme à exploiter ou un service à payer |
| **Risque** | journaux perdus avec le serveur | traces conservées, utiles aussi à la sécurité ; mais données sensibles à filtrer, accès à protéger |

**La question à poser à votre équipe :** « Au dernier incident, qui nous a prévenus : notre surveillance ou nos clients ? »

</div>

**À faire :** libérez la mémoire de `bootstrap`.

**Terminal `bootstrap`, dossier `~/atelier-06`**

```bash
# Arrête ELK ; vos journaux sont conservés dans son volume
docker compose stop
```

---

## À retenir

* Les serveurs écrivent, l'agent **collecte**, Logstash **découpe**, Elasticsearch **range**, Kibana **montre**.
* Une ligne de texte devient utile quand elle a des **champs** : environnement, code, page, heure.
* Enquêter : depuis quand, où, quoi, combien. Comparez toujours avec le **dernier déploiement**.
* Un **plan de monitoring** tient en quatre colonnes : quoi, seuil, qui, première action. Une alerte sans action est du bruit.
* Les journaux disent *pourquoi* ; les **métriques** (Prometheus, CloudWatch) disent *combien* et *depuis quand*. Les deux se complètent.

L'équipe voit, comprend et répare. Mais Hugo reste le seul à savoir lancer un déploiement, et Nora apprend les incidents par hasard. Comment agir vite, toute l'équipe ensemble, au même endroit ? C'est le rôle du robot de l'Atelier 07.

---

## Critères de Validation (Checklist)

- [ ] Les quatre conteneurs d'ELK tournent et Kibana demande un mot de passe.
- [ ] La vue de données `padel365-*` montre des journaux des **deux** environnements.
- [ ] Vous avez trouvé, sans ouvrir un serveur, l'environnement et les pages touchés par l'incident.
- [ ] Après la réparation, plus aucune nouvelle erreur n'apparaît.
- [ ] Votre plan de monitoring a un seuil, une personne à prévenir et une première action sur deux lignes.

---

👉 Rendez-vous à l'[Atelier 07 : Déployer depuis la messagerie avec un robot ChatOps](../07-ChatOps-Hubot/README.md).
