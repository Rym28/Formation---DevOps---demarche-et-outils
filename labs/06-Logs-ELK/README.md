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

| Lettre | Outil | Rôle |
| :---: | :--- | :--- |
| **E** | Elasticsearch | range les journaux et y cherche très vite |
| **L** | Logstash | reçoit, découpe, enrichit |
| **K** | Kibana | montre : recherches, graphiques, tableaux de bord |
| (+) | Filebeat | l'agent léger, sur chaque serveur, qui envoie les journaux |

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

| Morceau | En gros |
| :--- | :--- |
| `172.26.0.4` | l'adresse de celui qui demande |
| `[18/Dec/2026:21:18:03 +0000]` | l'heure de la demande |
| `"GET /api/classement HTTP/1.1"` | la page demandée : le classement |
| `503` | le code de réponse : ici, le serveur a échoué |
| `1065` | la taille de la réponse, en octets |
| `"curl/8.5.0"` | le logiciel du visiteur |

Pour un humain, c'est lisible. Pour compter « toutes les 503 depuis 10 h », il faut que chaque morceau devienne un **champ**, avec un nom. C'est le travail de Logstash.

### Étape 2 : Lire le fichier de Logstash

**Terminal `bootstrap`, dossier `~/atelier-06`**

```bash
# Affiche la consigne de Logstash : recevoir, découper, ranger
cat elk/logstash/padel365.conf
```

| Bloc | En gros |
| :--- | :--- |
| `input { beats { port => 5044 } }` | recevoir les lignes envoyées par Filebeat, depuis les serveurs |
| `if [container][name] =~ "web"` | ne découper que les journaux du frontend, Nginx |
| `grok { match => … "%{???}" }` | découper la phrase avec un **modèle tout fait** : Logstash connaît déjà le format de Nginx |
| `date { … }` | l'heure écrite dans la ligne devient l'heure du journal |
| `if … status_code >= ??? { mutate … }` | ajouter le champ `niveau : erreur` quand le serveur a échoué |
| `output { elasticsearch { index => "???-…" } }` | ranger dans Elasticsearch, un **index** (un tiroir) par jour |

### Étape 3 : Compléter les trois ???

**À faire :** ouvrez `elk/logstash/padel365.conf` et remplacez les trois `???`.

| Ligne | Ce qu'il faut écrire | Où trouver la réponse |
| :--- | :--- | :--- |
| `match => { "message" => "%{???}" }` | le nom du modèle fourni par Logstash pour ce format de journal | il est donné : `HTTPD_COMBINEDLOG` |
| `[status_code] >= ???` | le premier code qui signale une erreur **du serveur** | l'indice sur les codes HTTP |
| `index => "???-%{+YYYY.MM.dd}"` | le nom de l'application, en minuscules : il servira à retrouver ses journaux | le titre de l'atelier ; l'exercice 2 cherche `padel365-*` |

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

| Commande | En gros |
| :--- | :--- |
| `docker compose up -d --wait` | démarrer Elasticsearch, Logstash, Kibana et `acces`, la porte qui demande un mot de passe avant Kibana ; attendre qu'ils soient prêts |
| `ansible-playbook collecte.yml` | installer Filebeat sur la recette et la production : il lit les journaux des conteneurs et les envoie à Logstash, sur `bootstrap` |
| `trafic recette 40` | simuler 40 visiteurs sur la recette, pour avoir des journaux |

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

**À faire :** dans votre navigateur, ouvrez l'adresse de Kibana et connectez-vous. Puis :

1. Menu **☰** → **Discover**.
2. À gauche, cliquez sur **Tous les logs**, puis **Créer une vue de données**.
3. **Modèle d'indexation** : `padel365-*`. Kibana répond que le modèle correspond à une source.
4. **Enregistrer la vue de données dans Kibana**.

![Création de la vue de données padel365 dans Kibana : le modèle d'indexation padel365-* correspond à une source](img/atelier06-kibana-vue-de-donnees.png)

Kibana vous prévient que « vos données ne sont pas sécurisées » : il a raison. Pour la formation, Elasticsearch est isolé sur un réseau interne et Kibana est derrière un mot de passe ; en production, on active la sécurité d'Elasticsearch et le chiffrement.

### Étape 2 : Provoquer l'incident, puis enquêter

**À faire :** redéployez la production avec 30 % d'erreurs simulées sur l'API, et envoyez des visiteurs.

**Terminal `bootstrap`, dossier `~/atelier-06`**

```bash
# La même version, mais trois requêtes sur dix échouent
ansible-playbook deployer.yml -e cible=production -e version=1.4.0 -e taux_erreurs=0.3
# Du trafic sur les deux environnements
trafic production 200
trafic recette 200
```

**À faire :** dans Discover, menez l'enquête. Votre seule source : Kibana.

| Dans la barre de recherche | Ce que Kibana montre |
| :--- | :--- |
| `niveau : erreur` | les journaux où Logstash a ajouté `niveau : erreur` |
| `niveau : erreur and environnement : production` | les erreurs de la production seulement |
| `url.original : "/api/classement"` | une seule page ; les guillemets entourent une valeur avec des `/` |

La forme est toujours `champ : valeur`, combinée avec `and`, `or`, `not`. La période se choisit en haut à droite.

1. Dans la barre de recherche, tapez `niveau : erreur`, puis **Entrée**.
2. Dans la liste des champs à gauche, passez la souris sur `environnement`, `http.response.status_code` et `url.original`, et cliquez sur **+** : ils deviennent des colonnes.
3. Au-dessus du graphique, remplacez **Pas de répartition** par `environnement.keyword`.

![Journaux filtrés sur les erreurs dans Kibana : environnement, code de réponse et page demandée, avec un graphique dans le temps](img/atelier06-kibana-erreurs.png)

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. **Depuis quand** l'incident dure-t-il ? Que s'est-il passé juste avant ?
2. **Où** : recette, production, ou les deux ?
3. **Quoi** : quelles pages échouent ? La page d'accueil est-elle touchée ?
4. Vous verrez peut-être quelques codes `502` au moment du déploiement. Que se passait-il à cet instant ?

</div>

<details class="tip" markdown>
<summary><strong>Indice : répondre aux questions avec Kibana</strong></summary>

* **Depuis quand :** regardez où les barres du graphique montent, puis comparez avec l'heure de votre commande `ansible-playbook deployer.yml`.
* **Où :** la répartition `environnement.keyword` colore le graphique, une couleur par environnement.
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
