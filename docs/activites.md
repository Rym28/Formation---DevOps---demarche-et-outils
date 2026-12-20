# Activités

Cinq activités flash pour s'approprier le cours, puis trois activités de groupe, toutes sans terminal. Elles traitent la moitié de DevOps qui ne s'installe pas : la démarche, les personnes, les priorités. Vos réponses restent dans votre navigateur, même si vous fermez la page. Les boutons **Copier** les mettent dans le presse-papiers : collez-les dans le chat.

<div class="admonition tip" markdown>
<p class="admonition-title"><strong>Mélangez les métiers</strong></p>

Formez des groupes qui réunissent des profils différents : développement, architecture, exploitation, pilotage. C'est le sujet même de la formation : ce qui est évident pour l'un ne l'est pas pour l'autre.

</div>

---

## Activités flash : le cours en pratique

Cinq activités courtes, pour manipuler les idées des chapitres 1, 3 et 4 juste après les avoir vues. Répondez d'abord seul ou en binôme, puis cliquez sur **Vérifier** : les bonnes réponses passent en vert, les autres en rouge.

### Flash 1 : DevOps ou pas DevOps ?

**Chapitre 1 · en binôme.**

Voici six situations vues chez Padel365.

**À faire :** pour chacune, dites si elle rapproche ou éloigne de DevOps, et quelle lettre de **CALMS** est en jeu.

<div class="activite" markdown="0">
<table>
<thead><tr><th>Situation</th><th>Cela rapproche ou éloigne de DevOps ?</th><th>Quelle lettre de CALMS ?</th></tr></thead>
<tbody>
<tr><td>1. Après une panne, l'équipe cherche ce qui a rendu l'erreur possible, pas un coupable.</td><td><select data-act="f1-1-sens" data-bon="rapproche" aria-label="Sens, situation 1"><option value="">choisir…</option><option>rapproche</option><option>éloigne</option></select></td><td><select data-act="f1-1-lettre" data-bon="Culture" aria-label="CALMS, situation 1"><option value="">choisir…</option><option>Culture</option><option>Automatisation</option><option>Lean (petits lots)</option><option>Mesure</option><option>Partage</option></select></td></tr>
<tr><td>2. On garde les nouveautés de trois mois pour ne faire qu'une seule mise en production.</td><td><select data-act="f1-2-sens" data-bon="éloigne" aria-label="Sens, situation 2"><option value="">choisir…</option><option>rapproche</option><option>éloigne</option></select></td><td><select data-act="f1-2-lettre" data-bon="Lean (petits lots)" aria-label="CALMS, situation 2"><option value="">choisir…</option><option>Culture</option><option>Automatisation</option><option>Lean (petits lots)</option><option>Mesure</option><option>Partage</option></select></td></tr>
<tr><td>3. À chaque modification, les tests se lancent tout seuls.</td><td><select data-act="f1-3-sens" data-bon="rapproche" aria-label="Sens, situation 3"><option value="">choisir…</option><option>rapproche</option><option>éloigne</option></select></td><td><select data-act="f1-3-lettre" data-bon="Automatisation" aria-label="CALMS, situation 3"><option value="">choisir…</option><option>Culture</option><option>Automatisation</option><option>Lean (petits lots)</option><option>Mesure</option><option>Partage</option></select></td></tr>
<tr><td>4. Personne ne sait combien de temps met une modification pour arriver en production.</td><td><select data-act="f1-4-sens" data-bon="éloigne" aria-label="Sens, situation 4"><option value="">choisir…</option><option>rapproche</option><option>éloigne</option></select></td><td><select data-act="f1-4-lettre" data-bon="Mesure" aria-label="CALMS, situation 4"><option value="">choisir…</option><option>Culture</option><option>Automatisation</option><option>Lean (petits lots)</option><option>Mesure</option><option>Partage</option></select></td></tr>
<tr><td>5. Hugo montre son script d'installation à toute l'équipe et le met à disposition de chacun.</td><td><select data-act="f1-5-sens" data-bon="rapproche" aria-label="Sens, situation 5"><option value="">choisir…</option><option>rapproche</option><option>éloigne</option></select></td><td><select data-act="f1-5-lettre" data-bon="Partage" aria-label="CALMS, situation 5"><option value="">choisir…</option><option>Culture</option><option>Automatisation</option><option>Lean (petits lots)</option><option>Mesure</option><option>Partage</option></select></td></tr>
<tr><td>6. On crée une « équipe DevOps » : les autres lui envoient un ticket et n'y pensent plus.</td><td><select data-act="f1-6-sens" data-bon="éloigne" aria-label="Sens, situation 6"><option value="">choisir…</option><option>rapproche</option><option>éloigne</option></select></td><td><select data-act="f1-6-lettre" data-bon="Culture" aria-label="CALMS, situation 6"><option value="">choisir…</option><option>Culture</option><option>Automatisation</option><option>Lean (petits lots)</option><option>Mesure</option><option>Partage</option></select></td></tr>
</tbody>
</table>
<div class="act-bar">
<button type="button" class="md-button md-button--primary act-check" data-scope="f1">Vérifier</button>
<button type="button" class="md-button act-copy" data-scope="f1">Copier</button>
<span class="act-msg" aria-live="polite"></span>
</div>
</div>

<details class="success" markdown>
<summary><strong>Réponses commentées</strong></summary>

1. **Rapproche, Culture.** Quand personne n'a peur d'être désigné, les erreurs se disent et se corrigent.
2. **Éloigne, Lean.** Plus le lot est gros, plus la panne est probable et difficile à comprendre.
3. **Rapproche, Automatisation.** Le contrôle ne dépend plus de la mémoire de quelqu'un.
4. **Éloigne, Mesure.** Sans mesure de départ, impossible de prouver un progrès.
5. **Rapproche, Partage.** Le savoir ne repose plus sur une seule personne.
6. **Éloigne, Culture.** Le mur entre deux équipes est devenu deux murs. Une équipe qui fournit des outils et **transmet**, elle, peut aider.

Certaines situations touchent deux lettres : si vous savez défendre votre choix, il est bon.

</details>

### Flash 2 : Le thermomètre CALMS de mon équipe

**Chapitre 1 · seul, puis à deux.**

**À faire :** notez votre équipe de 0 à 4 sur chaque lettre, avec un **fait** à l'appui. Calculez votre bilan, puis comparez avec votre voisin : quelle est votre lettre la plus faible à chacun ?

<div class="activite" markdown="0">
<table>
<thead><tr><th>Dans mon équipe…</th><th>À quelle fréquence ?</th><th>Un exemple qui le montre</th></tr></thead>
<tbody>
<tr><td><strong>Culture</strong> : Après un incident, on cherche la cause, pas un coupable</td><td><select data-act="f2-1-note" aria-label="Note, Culture"><option value="">choisir…</option><option>0 : pas du tout</option><option>1 : rarement</option><option>2 : parfois</option><option>3 : souvent</option><option>4 : toujours</option></select></td><td><input type="text" data-act="f2-1-preuve" aria-label="Exemple, Culture" placeholder="un fait, pas une opinion"></td></tr>
<tr><td><strong>Automatisation</strong> : Tester et installer une version se fait sans geste manuel</td><td><select data-act="f2-2-note" aria-label="Note, Automatisation"><option value="">choisir…</option><option>0 : pas du tout</option><option>1 : rarement</option><option>2 : parfois</option><option>3 : souvent</option><option>4 : toujours</option></select></td><td><input type="text" data-act="f2-2-preuve" aria-label="Exemple, Automatisation" placeholder="un fait, pas une opinion"></td></tr>
<tr><td><strong>Lean (petits lots)</strong> : On livre de petites modifications, souvent</td><td><select data-act="f2-3-note" aria-label="Note, Lean (petits lots)"><option value="">choisir…</option><option>0 : pas du tout</option><option>1 : rarement</option><option>2 : parfois</option><option>3 : souvent</option><option>4 : toujours</option></select></td><td><input type="text" data-act="f2-3-preuve" aria-label="Exemple, Lean (petits lots)" placeholder="un fait, pas une opinion"></td></tr>
<tr><td><strong>Mesure</strong> : On connaît le délai entre le code prêt et la production</td><td><select data-act="f2-4-note" aria-label="Note, Mesure"><option value="">choisir…</option><option>0 : pas du tout</option><option>1 : rarement</option><option>2 : parfois</option><option>3 : souvent</option><option>4 : toujours</option></select></td><td><input type="text" data-act="f2-4-preuve" aria-label="Exemple, Mesure" placeholder="un fait, pas une opinion"></td></tr>
<tr><td><strong>Partage</strong> : Développement, exploitation et métier voient les mêmes informations</td><td><select data-act="f2-5-note" aria-label="Note, Partage"><option value="">choisir…</option><option>0 : pas du tout</option><option>1 : rarement</option><option>2 : parfois</option><option>3 : souvent</option><option>4 : toujours</option></select></td><td><input type="text" data-act="f2-5-preuve" aria-label="Exemple, Partage" placeholder="un fait, pas une opinion"></td></tr>
</tbody>
</table>
<div class="act-bar">
<button type="button" class="md-button md-button--primary act-bilan" data-scope="f2">Calculer mon bilan</button>
<button type="button" class="md-button act-copy" data-scope="f2">Copier</button>
<span class="act-msg" aria-live="polite"></span>
</div>
</div>

<div class="admonition info" markdown>
<p class="admonition-title"><strong>Ce n'est pas un examen</strong></p>

Il n'y a pas de bonne note. Vos réponses restent dans votre navigateur ; n'y écrivez aucun nom de personne ni de client. Gardez votre lettre la plus faible : elle vous servira pour la feuille de route de l'activité 3.

</div>

### Flash 3 : Les indicateurs DORA de Padel365

**Chapitre 1 · en binôme.**

Voici toutes les mises en production d'un mois.

| Version | Code prêt | En production | Incident ? | Service rétabli en |
| :--- | :---: | :---: | :---: | :---: |
| 1.1.0 | 2 mars | 12 mars | non | – |
| 1.2.0 | 5 mars | 19 mars | **oui** | 6 heures |
| 1.2.1 | 19 mars | 20 mars | non | – |
| 1.3.0 | 10 mars | 27 mars | **oui** | 2 heures |

**À faire :** retrouvez les quatre indicateurs DORA, et dites ce que chacun mesure : le débit ou la stabilité.

<div class="activite" markdown="0">
<table>
<thead><tr><th>Indicateur</th><th>Valeur chez Padel365</th><th>Débit ou stabilité ?</th></tr></thead>
<tbody>
<tr><td>1. Fréquence de déploiement</td><td><select data-act="f3-1-valeur" data-bon="une fois par semaine" aria-label="Fréquence de déploiement"><option value="">choisir…</option><option>une fois par jour</option><option>une fois par semaine</option><option>une fois par mois</option></select></td><td><select data-act="f3-1-famille" data-bon="débit" aria-label="Famille, Fréquence de déploiement"><option value="">choisir…</option><option>débit</option><option>stabilité</option></select></td></tr>
<tr><td>2. Délai moyen, du code prêt à la production</td><td><select data-act="f3-2-valeur" data-bon="environ 10 jours" aria-label="Délai moyen, du code prêt à la production"><option value="">choisir…</option><option>1 jour</option><option>environ 10 jours</option><option>17 jours</option></select></td><td><select data-act="f3-2-famille" data-bon="débit" aria-label="Famille, Délai moyen, du code prêt à la production"><option value="">choisir…</option><option>débit</option><option>stabilité</option></select></td></tr>
<tr><td>3. Taux d'échec des changements</td><td><select data-act="f3-3-valeur" data-bon="50 %" aria-label="Taux d'échec des changements"><option value="">choisir…</option><option>25 %</option><option>50 %</option><option>75 %</option></select></td><td><select data-act="f3-3-famille" data-bon="stabilité" aria-label="Famille, Taux d'échec des changements"><option value="">choisir…</option><option>débit</option><option>stabilité</option></select></td></tr>
<tr><td>4. Temps moyen de rétablissement</td><td><select data-act="f3-4-valeur" data-bon="4 heures" aria-label="Temps moyen de rétablissement"><option value="">choisir…</option><option>2 heures</option><option>4 heures</option><option>6 heures</option></select></td><td><select data-act="f3-4-famille" data-bon="stabilité" aria-label="Famille, Temps moyen de rétablissement"><option value="">choisir…</option><option>débit</option><option>stabilité</option></select></td></tr>
</tbody>
</table>
<div class="act-bar">
<button type="button" class="md-button md-button--primary act-check" data-scope="f3">Vérifier</button>
<button type="button" class="md-button act-copy" data-scope="f3">Copier</button>
<span class="act-msg" aria-live="polite"></span>
</div>
</div>

<details class="success" markdown>
<summary><strong>Réponses commentées</strong></summary>

1. **Une fois par semaine**, débit : quatre mises en production en un mois.
2. **Environ 10 jours**, débit : (10 + 14 + 1 + 17) ÷ 4 = 10,5 jours.
3. **50 %**, stabilité : deux mises en production sur quatre ont causé un incident.
4. **4 heures**, stabilité : (6 + 2) ÷ 2.

La version 1.2.1, petite et livrée en un jour, n'a rien cassé. Les deux versions qui ont attendu le plus longtemps sont celles qui ont échoué. Quatre lignes ne prouvent rien, mais c'est la bonne question à poser à vos propres chiffres.

</details>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À discuter ensemble</strong></p>

1. Si vous ne pouviez montrer qu'**un** de ces chiffres à votre direction, lequel choisiriez-vous ?
2. Que se passerait-il si l'on récompensait seulement la fréquence de déploiement ?

</div>

### Flash 4 : Quel poste de l'usine manquait ?

**Chapitre 3 · en binôme.**

**À faire :** reliez chaque problème au poste de l'usine logicielle qui l'aurait évité. Chaque poste sert une seule fois.

<div class="activite" markdown="0">
<table>
<thead><tr><th>Le problème chez Padel365</th><th>Le poste de l'usine qui l'aurait évité</th></tr></thead>
<tbody>
<tr><td>1. Léa a écrasé, sans le savoir, le travail d'un collègue.</td><td><select data-act="f4-1-poste" data-bon="Dépôt de code" aria-label="Poste, problème 1"><option value="">choisir…</option><option>Dépôt de code</option><option>Pipeline</option><option>Contrôles</option><option>Registre</option><option>Déploiement</option><option>Surveillance</option></select></td></tr>
<tr><td>2. Une erreur de calcul du classement est arrivée jusqu'aux joueurs.</td><td><select data-act="f4-2-poste" data-bon="Contrôles" aria-label="Poste, problème 2"><option value="">choisir…</option><option>Dépôt de code</option><option>Pipeline</option><option>Contrôles</option><option>Registre</option><option>Déploiement</option><option>Surveillance</option></select></td></tr>
<tr><td>3. L'application est fabriquée sur le PC de Léa ; quand elle est en congé, personne ne sait faire.</td><td><select data-act="f4-3-poste" data-bon="Pipeline" aria-label="Poste, problème 3"><option value="">choisir…</option><option>Dépôt de code</option><option>Pipeline</option><option>Contrôles</option><option>Registre</option><option>Déploiement</option><option>Surveillance</option></select></td></tr>
<tr><td>4. On voudrait remettre la version d'il y a deux mois, mais on ne la retrouve pas.</td><td><select data-act="f4-4-poste" data-bon="Registre" aria-label="Poste, problème 4"><option value="">choisir…</option><option>Dépôt de code</option><option>Pipeline</option><option>Contrôles</option><option>Registre</option><option>Déploiement</option><option>Surveillance</option></select></td></tr>
<tr><td>5. En installant en production, Hugo a oublié une étape.</td><td><select data-act="f4-5-poste" data-bon="Déploiement" aria-label="Poste, problème 5"><option value="">choisir…</option><option>Dépôt de code</option><option>Pipeline</option><option>Contrôles</option><option>Registre</option><option>Déploiement</option><option>Surveillance</option></select></td></tr>
<tr><td>6. Ce sont les joueurs qui signalent les pannes.</td><td><select data-act="f4-6-poste" data-bon="Surveillance" aria-label="Poste, problème 6"><option value="">choisir…</option><option>Dépôt de code</option><option>Pipeline</option><option>Contrôles</option><option>Registre</option><option>Déploiement</option><option>Surveillance</option></select></td></tr>
</tbody>
</table>
<div class="act-bar">
<button type="button" class="md-button md-button--primary act-check" data-scope="f4">Vérifier</button>
<button type="button" class="md-button act-copy" data-scope="f4">Copier</button>
<span class="act-msg" aria-live="polite"></span>
</div>
</div>

<details class="success" markdown>
<summary><strong>Réponses commentées</strong></summary>

1. **Dépôt de code** : il garde toutes les versions et signale les modifications qui se contredisent.
2. **Contrôles** : un test du calcul aurait arrêté la livraison.
3. **Pipeline** : la fabrication est écrite dans un fichier et tourne sur une machine commune.
4. **Registre** : chaque version y est rangée, avec son numéro.
5. **Déploiement** automatisé : les mêmes étapes, dans le même ordre, à chaque fois.
6. **Surveillance** : l'équipe est prévenue avant les joueurs.

</details>

### Flash 5 : Qui gère quoi ?

**Chapitre 4 · en binôme.**

**À faire :** retrouvez le modèle de cloud de chaque situation.

<div class="activite" markdown="0">
<table>
<thead><tr><th>La situation</th><th>Le modèle</th></tr></thead>
<tbody>
<tr><td>1. Vous louez une machine virtuelle et vous y installez PostgreSQL vous-même.</td><td><select data-act="f5-1-modele" data-bon="IaaS" aria-label="Modèle, situation 1"><option value="">choisir…</option><option>IaaS</option><option>CaaS</option><option>PaaS</option><option>FaaS</option><option>SaaS</option></select></td></tr>
<tr><td>2. Votre messagerie s'ouvre dans le navigateur ; vous ne gérez que les comptes.</td><td><select data-act="f5-2-modele" data-bon="SaaS" aria-label="Modèle, situation 2"><option value="">choisir…</option><option>IaaS</option><option>CaaS</option><option>PaaS</option><option>FaaS</option><option>SaaS</option></select></td></tr>
<tr><td>3. Vous déposez votre code ; la plateforme le fait tourner en continu et met à jour le système.</td><td><select data-act="f5-3-modele" data-bon="PaaS" aria-label="Modèle, situation 3"><option value="">choisir…</option><option>IaaS</option><option>CaaS</option><option>PaaS</option><option>FaaS</option><option>SaaS</option></select></td></tr>
<tr><td>4. Vous fournissez une image de conteneur ; la plateforme trouve où la faire tourner.</td><td><select data-act="f5-4-modele" data-bon="CaaS" aria-label="Modèle, situation 4"><option value="">choisir…</option><option>IaaS</option><option>CaaS</option><option>PaaS</option><option>FaaS</option><option>SaaS</option></select></td></tr>
<tr><td>5. Un petit traitement se lance à chaque photo envoyée ; vous payez à l'exécution.</td><td><select data-act="f5-5-modele" data-bon="FaaS" aria-label="Modèle, situation 5"><option value="">choisir…</option><option>IaaS</option><option>CaaS</option><option>PaaS</option><option>FaaS</option><option>SaaS</option></select></td></tr>
<tr><td>6. Une faille touche le système d'exploitation de votre machine IaaS. Qui la corrige ?</td><td><select data-act="f5-6-qui" data-bon="vous" aria-label="Qui corrige"><option value="">choisir…</option><option>vous</option><option>le fournisseur</option></select></td></tr>
</tbody>
</table>
<div class="act-bar">
<button type="button" class="md-button md-button--primary act-check" data-scope="f5">Vérifier</button>
<button type="button" class="md-button act-copy" data-scope="f5">Copier</button>
<span class="act-msg" aria-live="polite"></span>
</div>
</div>

<details class="success" markdown>
<summary><strong>Réponses commentées</strong></summary>

1. **IaaS** : le fournisseur s'arrête à la machine virtuelle.
2. **SaaS** : vous utilisez une application finie.
3. **PaaS** : vous apportez le code et les données, rien d'autre.
4. **CaaS** : vous apportez un conteneur.
5. **FaaS** : vous apportez une fonction, lancée par un événement.
6. **Vous.** En IaaS, le système d'exploitation est de votre côté. C'est l'une des surprises les plus fréquentes : « c'est dans le cloud » ne veut pas dire « quelqu'un s'en occupe ».

</details>

---

## Activité 1 : Où part le temps ?

**Chapitre 1 · en groupe.**

Les joueurs demandent une petite modification : **afficher si un terrain est couvert**. Voici son trajet chez Padel365, de la demande à la production.

| Étape | Qui | Travail | Attente **après** l'étape | Pourquoi cette attente |
| :--- | :--- | ---: | ---: | :--- |
| 1. Demander | Nora (métier) | 2 h | 5 jours | la demande attend la prochaine réunion de priorités |
| 2. Développer | Léa (développement) | 8 h | 1 jour | Léa attend qu'un collègue relise |
| 3. Construire et tester | Léa (développement) | 4 h | 3 jours | le serveur de recette est occupé par une autre version |
| 4. Installer en recette | Hugo (exploitation) | 4 h | 4 jours | Nora n'est pas prévenue que c'est prêt |
| 5. Valider | Nora (métier) | 2 h | 5 jours | prochaine fenêtre de mise en production |
| 6. Mettre en production | Hugo (exploitation) | 4 h | – | une soirée, à la main |

**À faire :** calculez, choisissez, proposez. Une journée de travail compte 8 heures.

<div class="activite" markdown="0">
<table>
<thead><tr><th>Question</th><th>Notre réponse</th></tr></thead>
<tbody>
<tr><td>1. Temps de travail total</td><td><input type="text" data-act="a1-1-travail" aria-label="Temps de travail total" placeholder="en jours de 8 h"></td></tr>
<tr><td>2. Temps d'attente total</td><td><input type="text" data-act="a1-2-attente" aria-label="Temps d'attente total" placeholder="en jours"></td></tr>
<tr><td>3. Part du travail dans le délai total</td><td><input type="text" data-act="a1-3-part" aria-label="Part du travail" placeholder="travail ÷ (travail + attente)"></td></tr>
<tr><td>4. L'attente à réduire en premier</td><td><select data-act="a1-4-cible" aria-label="Attente à réduire"><option value="">choisir…</option><option>après Demander</option><option>après Développer</option><option>après Construire et tester</option><option>après Installer en recette</option><option>après Valider</option></select></td></tr>
<tr><td>5. Ce que nous changerions</td><td><input type="text" data-act="a1-5-idee" aria-label="Ce que nous changerions" placeholder="en une phrase"></td></tr>
<tr><td>6. Ce que l'exploitation craint dans cette idée</td><td><input type="text" data-act="a1-6-crainte" aria-label="Crainte de l'exploitation" placeholder="en une phrase"></td></tr>
</tbody>
</table>
<div class="act-bar">
<button type="button" class="md-button md-button--primary act-copy" data-scope="a1">Copier nos réponses (activité 1)</button>
<span class="act-msg" aria-live="polite"></span>
</div>
</div>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À discuter ensemble</strong></p>

1. Le développement est jugé sur les nouveautés livrées, l'exploitation sur l'absence de panne. Qu'est-ce que cela produit à l'étape 5 ?
2. Doubler la vitesse de Léa ferait gagner combien de temps sur le total ?
3. Et chez vous : quelle est la plus longue attente entre une idée et la production ?

</div>

---

## Activité 2 : Une évolution, écrite à deux voix

**Chapitre 8 · en binôme : une personne joue le développement, l'autre l'exploitation.**

Padel365 ouvre la **réservation de terrains en ligne**. Le samedi matin, tout le monde réservera en même temps. La user story du métier dit : « En tant que joueur, je veux réserver un terrain afin de jouer samedi. » Rien sur la charge, les journaux, la panne ou la sécurité.

**À faire :** écrivez une **user story de production** : ce dont l'exploitation a besoin pour que cette évolution vive bien. Exemple : « En tant qu'exploitant, je veux voir le taux d'erreurs des réservations afin d'agir avant les joueurs. »

<div class="activite" markdown="0">
<table>
<thead><tr><th>Élément</th><th>Notre réponse</th></tr></thead>
<tbody>
<tr><td>1. La user story</td><td><textarea data-act="a2-1-story" rows="2" aria-label="User story" placeholder="En tant que… je veux… afin de…"></textarea></td></tr>
<tr><td>2. On saura que ça marche en production quand…</td><td><input type="text" data-act="a2-2-mesure" aria-label="Mesure en production" placeholder="une mesure, un seuil"></td></tr>
<tr><td>3. Les journaux doivent permettre de…</td><td><input type="text" data-act="a2-3-journaux" aria-label="Journaux" placeholder="en une phrase"></td></tr>
<tr><td>4. Si ça se passe mal, on…</td><td><input type="text" data-act="a2-4-retour" aria-label="Retour arrière" placeholder="en une phrase"></td></tr>
<tr><td>5. Côté sécurité, il faut…</td><td><input type="text" data-act="a2-5-securite" aria-label="Sécurité" placeholder="en une phrase"></td></tr>
<tr><td>6. La cérémonie commune à créer</td><td><select data-act="a2-6-ceremonie" aria-label="Cérémonie"><option value="">choisir…</option><option>Préparation commune du backlog</option><option>Démonstration avec l'exploitation</option><option>Revue d'incident sans coupable</option><option>Point quotidien commun</option><option>Planification des mises en production</option></select></td></tr>
<tr><td>7. Pourquoi celle-là</td><td><input type="text" data-act="a2-7-pourquoi" aria-label="Pourquoi" placeholder="en une phrase"></td></tr>
</tbody>
</table>
<div class="act-bar">
<button type="button" class="md-button md-button--primary act-copy" data-scope="a2">Copier nos réponses (activité 2)</button>
<span class="act-msg" aria-live="polite"></span>
</div>
</div>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À discuter ensemble</strong></p>

1. Qui porte cette user story dans le backlog ? Que se passe-t-il si elle passe toujours « au prochain sprint » ?
2. Une « équipe DevOps » à part, entre les deux, résout-elle le problème ou crée-t-elle un troisième mur ?
3. Quels choix techniques l'équipe de développement peut-elle faire seule, et lesquels doivent être communs ?

</div>

---

## Activité 3 : La feuille de route

**Chapitre 9 · en groupe, puis chacun pour son entreprise.**

Padel365 compte six personnes et ne peut pas tout faire en même temps. Vous avez essayé chacun de ces chantiers pendant les ateliers : vous savez ce qu'ils apportent et ce qu'ils demandent.

**À faire :** placez les huit chantiers dans le temps (**trois** au plus dans « Maintenant »), puis écrivez **votre** première action. Servez-vous des encadrés « Côté décision » des ateliers.

<div class="activite" markdown="0">
<table>
<thead><tr><th>Chantier</th><th>Quand ?</th><th>Pourquoi à ce moment-là</th></tr></thead>
<tbody>
<tr><td>1. Tests automatiques et pipeline CI</td><td><select data-act="a3-1-quand" aria-label="Quand, Tests automatiques et pipeline CI"><option value="">choisir…</option><option>Maintenant</option><option>Dans 3 mois</option><option>Dans 6 à 12 mois</option><option>Pas pour nous</option></select></td><td><input type="text" data-act="a3-1-pourquoi" aria-label="Pourquoi, Tests automatiques et pipeline CI" placeholder="en une phrase"></td></tr>
<tr><td>2. Analyse des failles dans le pipeline</td><td><select data-act="a3-2-quand" aria-label="Quand, Analyse des failles dans le pipeline"><option value="">choisir…</option><option>Maintenant</option><option>Dans 3 mois</option><option>Dans 6 à 12 mois</option><option>Pas pour nous</option></select></td><td><input type="text" data-act="a3-2-pourquoi" aria-label="Pourquoi, Analyse des failles dans le pipeline" placeholder="en une phrase"></td></tr>
<tr><td>3. Déploiement par un playbook, en recette et en production</td><td><select data-act="a3-3-quand" aria-label="Quand, Déploiement par un playbook, en recette et en production"><option value="">choisir…</option><option>Maintenant</option><option>Dans 3 mois</option><option>Dans 6 à 12 mois</option><option>Pas pour nous</option></select></td><td><input type="text" data-act="a3-3-pourquoi" aria-label="Pourquoi, Déploiement par un playbook, en recette et en production" placeholder="en une phrase"></td></tr>
<tr><td>4. Changelog de base de données</td><td><select data-act="a3-4-quand" aria-label="Quand, Changelog de base de données"><option value="">choisir…</option><option>Maintenant</option><option>Dans 3 mois</option><option>Dans 6 à 12 mois</option><option>Pas pour nous</option></select></td><td><input type="text" data-act="a3-4-pourquoi" aria-label="Pourquoi, Changelog de base de données" placeholder="en une phrase"></td></tr>
<tr><td>5. Journaux centralisés</td><td><select data-act="a3-5-quand" aria-label="Quand, Journaux centralisés"><option value="">choisir…</option><option>Maintenant</option><option>Dans 3 mois</option><option>Dans 6 à 12 mois</option><option>Pas pour nous</option></select></td><td><input type="text" data-act="a3-5-pourquoi" aria-label="Pourquoi, Journaux centralisés" placeholder="en une phrase"></td></tr>
<tr><td>6. Serveurs décrits en code</td><td><select data-act="a3-6-quand" aria-label="Quand, Serveurs décrits en code"><option value="">choisir…</option><option>Maintenant</option><option>Dans 3 mois</option><option>Dans 6 à 12 mois</option><option>Pas pour nous</option></select></td><td><input type="text" data-act="a3-6-pourquoi" aria-label="Pourquoi, Serveurs décrits en code" placeholder="en une phrase"></td></tr>
<tr><td>7. Étiquettes de coût et arrêt automatique la nuit</td><td><select data-act="a3-7-quand" aria-label="Quand, Étiquettes de coût et arrêt automatique la nuit"><option value="">choisir…</option><option>Maintenant</option><option>Dans 3 mois</option><option>Dans 6 à 12 mois</option><option>Pas pour nous</option></select></td><td><input type="text" data-act="a3-7-pourquoi" aria-label="Pourquoi, Étiquettes de coût et arrêt automatique la nuit" placeholder="en une phrase"></td></tr>
<tr><td>8. Robot ChatOps</td><td><select data-act="a3-8-quand" aria-label="Quand, Robot ChatOps"><option value="">choisir…</option><option>Maintenant</option><option>Dans 3 mois</option><option>Dans 6 à 12 mois</option><option>Pas pour nous</option></select></td><td><input type="text" data-act="a3-8-pourquoi" aria-label="Pourquoi, Robot ChatOps" placeholder="en une phrase"></td></tr>
<tr><td>9. Chez moi, ma première action</td><td>cette semaine</td><td><input type="text" data-act="a3-9-action" aria-label="Ma première action" placeholder="une action, une personne, une date"></td></tr>
<tr><td>10. La mesure qui dira si ça marche</td><td>avant / après</td><td><input type="text" data-act="a3-10-mesure" aria-label="Ma mesure" placeholder="par exemple : délai entre le code prêt et la production"></td></tr>
</tbody>
</table>
<div class="act-bar">
<button type="button" class="md-button md-button--primary act-copy" data-scope="a3">Copier notre feuille de route</button>
<span class="act-msg" aria-live="polite"></span>
</div>
</div>

<div class="admonition question" markdown>
<p class="admonition-title"><strong>À discuter ensemble</strong></p>

1. **Sécurité :** quel chantier réduit le plus le risque pour un petit effort ?
2. **Coûts :** lequel se rembourse le plus vite ? Comment le montrer ?
3. Quel chantier ne sert à rien si un autre n'est pas fait avant lui ?
4. Qui, dans votre entreprise, faut-il convaincre en premier, et avec quel chiffre ?

</div>
