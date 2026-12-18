# Vue d'Ensemble des Travaux Pratiques

<div class="admonition note" markdown>
<p class="admonition-title"><strong>Un parcours construit sur le programme officiel</strong></p>

Les ateliers et les activités couvrent les **9 chapitres** du programme MG708. Chaque atelier règle un problème laissé par le précédent, et se termine par un encadré **« Côté décision »** : délai, coût, risque.

</div>

<div class="admonition tip" markdown>
<p class="admonition-title"><strong>Des ateliers indépendants</strong></p>

Chaque atelier commence par la commande `atelier <numéro>`, qui prépare tout ce dont il a besoin. Vous pouvez en reprendre un sans avoir terminé le précédent.

</div>

---

## Le fil conducteur

| | Le problème de départ | Ce que vous faites | Le problème qu'il laisse |
| :---: | :--- | :--- | :--- |
| **[00](00-preparer-environnement.md)** | Pas d'environnement | créer votre poste `bootstrap`, vous connecter à l'usine | où perd-on du temps, au juste ? |
| **[Activité 1](../activites.md)** | Trois semaines pour une petite modification | mesurer la chaîne de valeur, trouver la plus longue attente | la recette manque de serveurs |
| **[01](01-cloud-terraform.md)** | Des serveurs que personne ne sait refaire | les créer dans le cloud, en code (Terraform) | faut-il un serveur par développeur ? |
| **02** | « Chez moi, ça marche » | un poste identique pour tous : [Vagrant](02-1-vagrant.md), puis [Docker Compose](02-2-docker-compose.md) | qui construit les images ? |
| **[03](03-usine-logicielle-ci.md)** | Des versions construites à la main, sans tests | tester, construire, analyser à chaque modification (GitLab CI, Trivy), proposer une Merge Request | où faire tourner ce livrable ? |
| **[04](04-provisioning-ansible.md)** | Des serveurs vides, configurés un par un | un socle commun, rejouable (Ansible) | la mise en production reste une soirée |
| **[05](05-deploiement-liquibase.md)** | Livrer fait peur, la base encore plus | déployer, faire évoluer la base, revenir en arrière (Ansible, Liquibase) | que se passe-t-il après la livraison ? |
| **[06](06-logs-elk.md)** | Une panne « une fois sur trois » | centraliser les journaux, enquêter, écrire un plan de monitoring (ELK) | l'information reste chez les experts |
| **[07](07-chatops-hubot.md)** | Personne ne sait ce qui tourne, ni qui a déployé | un robot dans la messagerie (Hubot) | et les équipes ? |
| **[Activités 2 et 3](../activites.md)** | Deux équipes, deux objectifs | une user story de production, une feuille de route | la vôtre, lundi |

**Facultatifs :** [02, partie 3 : construire les images Docker](02-3-images-docker.md), pour les groupes en avance ; [03 bis : remise à niveau Git](03-bis-git-remise-a-niveau.md), si vous découvrez Git.

---

## Couverture du programme

| Chapitre du programme | En pratique |
| :--- | :--- |
| **1 · La problématique DevOps** : métiers, écarts, conflits | Activités flash 1 à 3, Activité 1 |
| **2 · Industrialisation des déploiements** : standardiser les livrables, usine logicielle, intégration continue | Atelier 03 |
| **3 · Le Cloud et la virtualisation** : IaaS, PaaS, nouveaux outils | Atelier 01 |
| **4 · La virtualisation des environnements** : Vagrant, Docker | Atelier 02 |
| **5 · Automatisation du provisioning** : Dockerfile, Ansible | Ateliers 02 et 04 |
| **6 · Automatisation des déploiements applicatifs** : Ansible, Liquibase | Atelier 05 |
| **7 · Monitoring applicatif** : ELK, plan de monitoring | Atelier 06 |
| **8 · Collaboration entre les équipes** : organisation, user stories de production, cérémonies, ChatOps | Atelier 07, Activité 2 |
| **9 · Bilan et conclusion** : sécurité, DevSecFinOps, transformation | Activité 3 ; sécurité présente dans les Ateliers 03, 05, 06 et 07 |

L'Atelier 03 vient après les Ateliers 01 et 02 : on construit plus facilement un livrable quand on sait où il va tourner.

---

## Comment utiliser les encadrés ?

* **« À vous de répondre »** : les questions, reprises en fin d'atelier.
* **« Indice »** et **« Réponse »** sont repliés. Ouvrez-les dès que vous bloquez : l'objectif est de comprendre, pas de deviner.
* **« Côté décision »** : ce que l'outil change pour celui qui arbitre, avec une question à poser à votre équipe.
* Les fichiers à compléter contiennent des `???`.

Un navigateur suffit : tout se passe sur AWS Academy.
