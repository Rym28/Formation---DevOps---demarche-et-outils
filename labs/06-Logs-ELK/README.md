# Atelier 06 : Comprendre un incident avec ELK

### Objectifs Pédagogiques :
* **Centraliser** les journaux de plusieurs serveurs au même endroit.
* **Transformer** une ligne de texte en champs que l'on peut filtrer.
* **Enquêter** sur un incident dans Kibana, sans se connecter à aucun serveur.
* **Écrire** un plan de monitoring : quoi surveiller, à partir de quel seuil, qui prévenir.

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Environnement :** celui de l'[Atelier 00](../00-Preparer-Environnement/README.md).
* **[Atelier 05](../05-Deploiement-Liquibase/README.md) :** pas obligatoire. La commande `atelier 06` crée les serveurs et déploie Padel365 si besoin (elle demande alors votre identifiant et votre jeton GitLab).
* Le libellé en gras au-dessus de chaque bloc indique le terminal et le **dossier** où vous placer.

</div>

---

## Contexte Métier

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
# Télécharge les images d'ELK en arrière-plan, pour gagner du temps
docker compose -f elk/compose.yaml pull --quiet &
```

Notez l'adresse, l'identifiant et le mot de passe de Kibana (à relire avec `cat kibana.txt`). Le téléchargement continue pendant l'exercice 1.

---

## Exercice 1 : Découper une ligne de journal

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un journal brut est une phrase. Pour compter les erreurs, il faut des **champs** : le code, la page, l'heure.

</div>

Voici une ligne écrite par Nginx, le frontend de Padel365 :

```text
172.26.0.4 - - [18/Dec/2026:21:18:03 +0000] "GET /api/classement HTTP/1.1" 503 1065 "-" "curl/8.5.0"
```

**À faire :** repérez l'heure, la page demandée et le code de réponse. Puis ouvrez `elk/logstash/padel365.conf` et remplacez les trois `???`.

| Ligne | Ce qu'il faut écrire |
| :--- | :--- |
| `match => { "message" => "%{???}" }` | le nom du modèle fourni par Logstash pour ce format de journal : `HTTPD_COMBINEDLOG` |
| `[status_code] >= ???` | le premier code qui signale une erreur **du serveur** |
| `index => "???-%{+YYYY.MM.dd}"` | le nom de l'application : il servira à retrouver ses journaux |

**Terminal `bootstrap`, dossier `~/atelier-06`**

```bash
# Remplacez les trois ???
micro elk/logstash/padel365.conf
# Aucune ligne affichée : il ne reste aucun ???
grep -n "???" elk/logstash/padel365.conf
```

<details class="tip" markdown>
<summary><strong>Indice : les familles de codes HTTP</strong></summary>

200 : tout va bien. 300 : allez voir ailleurs. 400 : le client s'est trompé (page inconnue). 500 et plus : le serveur a un problème.

</details>

<details class="success" markdown>
<summary><strong>Réponse : les trois <code>???</code></strong></summary>

`HTTPD_COMBINEDLOG`, `500` et `padel365` (en minuscules : Elasticsearch refuse les majuscules).

</details>

**À faire :** démarrez ELK, puis installez Filebeat sur les deux serveurs avec Ansible.

**Terminal `bootstrap`, dossier `~/atelier-06`**

```bash
# Démarre les quatre conteneurs et attend qu'ils soient prêts (une à deux minutes)
docker compose -f elk/compose.yaml up -d --wait
# Installe l'agent de collecte sur la recette et la production
ansible-playbook collecte.yml
# Envoie des visiteurs sur les deux environnements
trafic $(adresse recette) 40
trafic $(adresse production) 40
```

<details class="tip" markdown>
<summary><strong>Indice : un conteneur ne démarre pas</strong></summary>

* **`logstash`** redémarre en boucle : une erreur dans `padel365.conf`. `docker compose -f elk/compose.yaml logs --tail 20 logstash` donne la ligne ; corrigez, puis `docker compose -f elk/compose.yaml restart logstash`.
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
trafic $(adresse production) 200
trafic $(adresse recette) 200
```

**À faire :** dans Discover, menez l'enquête. Votre seule source : Kibana.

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

### Étape 3 : Réparer, et le prouver

**À faire :** remettez la production en état, renvoyez du trafic, et vérifiez dans Kibana que les erreurs s'arrêtent.

**Terminal `bootstrap`, dossier `~/atelier-06`**

```bash
# Redéploie sans les erreurs simulées
ansible-playbook deployer.yml -e cible=production -e version=1.4.0
# De nouveaux visiteurs
trafic $(adresse production) 100
```

---

## Exercice 3 : Écrire le plan de monitoring

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un outil ne surveille rien tout seul : il faut décider **quoi**, **à partir de quand** et **qui agit**.
* On surveille d'abord ce que vit l'utilisateur, ensuite la machine.

</div>

**À faire :** en binôme, complétez le plan de monitoring de Padel365. La première ligne est un exemple.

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
docker compose -f elk/compose.yaml stop
```

---

## À retenir

* Les serveurs écrivent, l'agent **collecte**, Logstash **découpe**, Elasticsearch **range**, Kibana **montre**.
* Une ligne de texte devient utile quand elle a des **champs** : environnement, code, page, heure.
* Enquêter : depuis quand, où, quoi, combien. Comparez toujours avec le **dernier déploiement**.
* Un **plan de monitoring** tient en quatre colonnes : quoi, seuil, qui, première action. Une alerte sans action est du bruit.
* Les journaux disent *pourquoi* ; les **métriques** (Prometheus, CloudWatch) disent *combien* et *depuis quand*. Les deux se complètent.

L'équipe voit, comprend et répare. Il reste à partager tout cela : c'est le rôle du robot de l'Atelier 07.

---

## Critères de Validation (Checklist)

- [ ] Les quatre conteneurs d'ELK tournent et Kibana demande un mot de passe.
- [ ] La vue de données `padel365-*` montre des journaux des **deux** environnements.
- [ ] Vous avez trouvé, sans ouvrir un serveur, l'environnement et les pages touchés par l'incident.
- [ ] Après la réparation, plus aucune nouvelle erreur n'apparaît.
- [ ] Votre plan de monitoring a un seuil et une première action sur chaque ligne.

---

👉 Rendez-vous à l'[Atelier 07 : Déployer depuis la messagerie avec un robot ChatOps](../07-ChatOps-Hubot/README.md).
