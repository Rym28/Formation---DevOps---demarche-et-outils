# Atelier 07 : Déployer depuis la messagerie avec un robot ChatOps

### Objectifs Pédagogiques :
* **Lancer** un robot Hubot et lui parler comme à un collègue.
* **Écrire** une commande du robot, branchée sur l'application.
* **Décider** qui a le droit de déployer en production, et l'écrire dans le code.
* **Lire** le journal : qui a demandé quoi, quand, avec quel résultat.

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Prérequis et modalités</strong></p>

* **Environnement :** celui de l'[Atelier 00](../00-Preparer-Environnement/README.md).
* **[Atelier 05](../05-Deploiement-Liquibase/README.md) :** pas obligatoire. La commande `atelier 07` crée les serveurs et déploie Padel365 si besoin (elle demande alors votre identifiant et votre jeton GitLab).
* Ici, la « messagerie » est votre terminal : le robot répond dans la même fenêtre. En entreprise, seul l'**adaptateur** change (Slack, Microsoft Teams, Mattermost…) ; les commandes restent les mêmes.

</div>

---

## Contexte Métier

Vendredi, 16 h. Léa demande dans la messagerie : « Quelle version tourne en recette ? » Hugo est en réunion. Personne d'autre n'ose se connecter au serveur. Lundi, on découvre que quelqu'un a déployé pendant le week-end, sans le dire.

L'équipe installe un robot, **padelbot**, dans son canal. Il répond aux questions, lance les déploiements, et tout le monde **voit** ce qui se passe.

```text
Léa ── « padelbot deploie 1.4.1 en recette » ──►  padelbot (Hubot)
                                                    │ a-t-elle le droit ?      ──► journal.txt
                                                    └─► ansible-playbook deployer.yml ──► padel365-recette
```

Le robot ne sait **rien** faire de nouveau : il appelle le playbook de l'Atelier 05. Le ChatOps rend visible une automatisation qui existe déjà ; il ne la remplace pas.

---

## Étape 0 : Préparer le terminal `bootstrap`

**AWS CloudShell, dossier `~`**

```bash
# Ouvre un terminal sur la machine bootstrap
ssh bootstrap
```

**Terminal `bootstrap`, dossier `~`**

```bash
# Prépare les serveurs, Padel365 et les fichiers du robot
atelier 07
# Installe Hubot, dans la version écrite dans package.json
npm install
```

---

## Exercice 1 : Parler au robot

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Un robot écoute des phrases, les reconnaît par un **modèle**, et lance une action.

</div>

**À faire :** démarrez le robot sous votre nom, demandez-lui de l'aide, puis la version en recette.

**Terminal `bootstrap`, dossier `~/atelier-07`**

```bash
# Votre nom dans la messagerie
export HUBOT_SHELL_USER_NAME=<prenom>
# Démarre le robot (pour en sortir : tapez exit)
npm start -s
```

**Robot** (l'invite affiche `padelbot>`)

```text
padelbot aide
padelbot version recette
padelbot version production
exit
```

Résultat attendu : `recette : 1.4.1`, `production : 1.4.0`.

---

## Exercice 2 : Écrire une commande

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Une commande tient en trois lignes : la phrase à reconnaître, l'action, la réponse.

</div>

Léa veut l'état des deux environnements en une seule question.

**À faire :** dans `scripts/padel365.mjs`, à la place du commentaire ①, ajoutez la commande `etat`. Inspirez-vous de la commande `version`, juste au-dessus.

**Terminal `bootstrap`, dossier `~/atelier-07`**

```bash
# Ajoutez la commande à la place du commentaire ①
micro scripts/padel365.mjs
# Vérifie la syntaxe (aucune sortie = valide)
node --check scripts/padel365.mjs
# Relance le robot, puis essayez : padelbot etat
npm start -s
```

<details class="tip" markdown>
<summary><strong>Indice : par où commencer ?</strong></summary>

`robot.respond(/etat$/i, async res => { … })` reconnaît la phrase. À l'intérieur, une boucle `for` passe sur `'recette'` et `'production'` ; `await version(e)` donne la version, `await res.send(…)` envoie la réponse.

</details>

<details class="success" markdown>
<summary><strong>Réponse : ①</strong></summary>

```javascript
  robot.respond(/etat$/i, async res => {
    for (const e of ['recette', 'production']) await res.send(`${e} : ${await version(e)}`)
  })
```

</details>

---

## Exercice 3 : Qui a le droit de déployer ?

<div class="admonition abstract" markdown>
<p class="admonition-title"><strong>Ce que vous allez comprendre</strong></p>

* Le robot a les clés de la production : tout ce qu'il accepte est une porte ouverte. La règle d'accès fait partie du code, elle est relue comme lui.

</div>

La règle de l'équipe : **tout le monde** déploie en recette ; **seules** les personnes de la liste `AUTORISES_PRODUCTION` déploient en production.

**À faire :** à l'endroit marqué ②, remplacez `false` par la condition qui **refuse** la demande.

**Terminal `bootstrap`, dossier `~/atelier-07`**

```bash
# Remplacez false par la règle d'autorisation
micro scripts/padel365.mjs
# Vérifie la syntaxe
node --check scripts/padel365.mjs
# Seul hugo peut déployer en production
export AUTORISES_PRODUCTION=hugo
# Relance le robot, toujours sous votre nom
npm start -s
```

**Robot**

```text
padelbot deploie 1.4.1 en production
padelbot deploie 1.4.0 en recette
padelbot deploie 9.9.9 en recette
padelbot journal
exit
```

Attendez la réponse du robot entre deux déploiements : il n'en accepte qu'un à la fois.

<details class="tip" markdown>
<summary><strong>Indice : la condition</strong></summary>

On refuse si l'environnement est la production **et** (`&&`) si la personne n'est **pas** (`!`) dans la liste : `AUTORISES_PRODUCTION.includes(qui)`.

</details>

<details class="success" markdown>
<summary><strong>Réponse : ②</strong></summary>

```javascript
    if (environnement === 'production' && !AUTORISES_PRODUCTION.includes(qui)) {
```

</details>

**À faire :** devenez Hugo, et livrez la production.

**Terminal `bootstrap`, dossier `~/atelier-07`**

```bash
# Change de nom dans la messagerie
export HUBOT_SHELL_USER_NAME=hugo
# Relance le robot, puis : padelbot deploie 1.4.1 en production, et padelbot journal
npm start -s
```

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À vous de répondre</strong></p>

1. Vous venez de devenir Hugo en une ligne. Pourquoi est-ce acceptable ici, et inacceptable en entreprise ? Qui doit garantir l'identité ?
2. Le robot n'accepte que des lettres, chiffres, points et tirets dans la version. Que pourrait-il arriver sans cette limite ?
3. Le journal remplace-t-il la réunion où l'on annonce les mises en production ?

</div>

<div class="admonition example" markdown>
<p class="admonition-title"><strong>Côté décision : faut-il un robot ?</strong></p>

| | Ce que l'on gagne | Ce que cela demande |
| :--- | :--- | :--- |
| **Délai** | chacun a la réponse sans déranger un expert | des déploiements **déjà** automatisés (Atelier 05) |
| **Coût** | faible : quelques dizaines de lignes par commande | un script à maintenir ; le robot est une application comme une autre |
| **Risque** | tout est visible et tracé | le robot détient des droits étendus : identité vérifiée, liste d'autorisations, secrets au coffre |

**La question à poser à votre équipe :** « Qui a déployé la dernière version en production, et où est-ce écrit ? »

</div>

---

## À retenir

* Le **ChatOps** place les opérations dans la conversation : une seule vue pour les développeurs, l'exploitation et le métier.
* Le robot **appelle** l'automatisation existante. Sans déploiement fiable, il ne fait qu'accélérer les erreurs.
* Trois garde-fous : **qui** (autorisation), **quoi** (saisie contrôlée), **trace** (journal).
* **Hubot** (JavaScript) et **Lita** (Ruby, peu actif aujourd'hui) ont lancé l'idée. Aujourd'hui, GitLab, Slack et Teams proposent des commandes intégrées ; les principes sont les mêmes.

Les outils sont en place. Reste la question des personnes : l'**Activité 2** fait écrire ensemble une évolution et ses conditions d'exploitation.

---

## Critères de Validation (Checklist)

- [ ] `padelbot etat` donne la version des deux environnements.
- [ ] Sous votre nom, le déploiement en production est **refusé** ; sous celui de `hugo`, il **réussit**.
- [ ] `padelbot journal` montre au moins un refus, un échec et une réussite.
- [ ] Vous savez citer les trois garde-fous d'un robot qui a accès à la production.

---

👉 Vous avez terminé les ateliers. Avant de partir, **supprimez votre environnement AWS** : [Atelier 00, « Fin de formation »](../00-Preparer-Environnement/README.md).
