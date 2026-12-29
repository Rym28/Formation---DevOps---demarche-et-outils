# Vue d'Ensemble des Travaux Pratiques

[:material-file-pdf-box: Télécharger tous les ateliers en PDF](../assets/MG708_DevOps_demarche_et_outils_ateliers.pdf){ .md-button download }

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
| **[Activité 1](../activites.md)** | Trois semaines pour une petite modification | mesurer la chaîne de valeur, trouver la plus longue attente | chacun travaille sur un poste différent |
| **01** | « Chez moi, ça marche » | un poste identique pour tous avec [Vagrant](01-1-vagrant.md), [une première image](01-2-premiere-image.md) avec Docker, [le Dockerfile de l'API](01-3-dockerfile-api.md) à lire, puis l'application complète avec [Docker Compose](01-4-docker-compose.md) | qui reconstruit et teste les images, à chaque modification ? |
| **[Git](02-0-git.md)** | Du code échangé par messagerie | récupérer le code, ouvrir une branche, enregistrer, envoyer à GitLab | comment vérifier chaque envoi ? |
| **[02](02-usine-logicielle-ci.md)** | Des versions construites à la main, sans tests | tester, construire, analyser à chaque modification (GitLab CI, Trivy) | où faire tourner ce livrable ? |
| **[03](03-cloud-terraform.md)** | Des serveurs que personne ne sait refaire | les créer dans le cloud, en code (Terraform) | ces serveurs sont vides |
| **[04](04-provisioning-ansible.md)** | Des serveurs configurés un par un | un socle commun, rejouable (Ansible) | la mise en production reste une soirée |
| **[05](05-deploiement-liquibase.md)** | Livrer fait peur, la base encore plus | déployer, faire évoluer la base, revenir en arrière (Ansible, Liquibase) | que se passe-t-il après la livraison ? |
| **[06](06-logs-elk.md)** | Une panne « une fois sur trois » | centraliser les journaux, enquêter, écrire un plan de monitoring (ELK) | l'information reste chez les experts |
| **[07](07-chatops-hubot.md)** | Personne ne sait ce qui tourne, ni qui a déployé | un robot dans la messagerie (Hubot) | et les équipes ? |
| **[Activités 2 et 3](../activites.md)** | Deux équipes, deux objectifs | une user story de production, une feuille de route | la vôtre, lundi |

L'ordre suit la vie d'une application : le **poste** du développeur, l'**usine** qui fabrique la version, les **serveurs** qui l'accueillent, le **déploiement**, la **surveillance**, puis le **travail en équipe**.

**Facultatifs :** les exercices 2 à 4 de l'[Atelier 01, partie 3](01-3-dockerfile-api.md) (construire et publier l'image de l'API), s'il reste du temps.

---

## Les objectifs de la formation, atelier par atelier

| Objectif officiel | Où on l'atteint |
| :--- | :--- |
| **1.** Comprendre les principes et les bénéfices de DevOps | Activités flash, Activité 1, Atelier 07 |
| **2.** Mesurer les enjeux de la démarche | Activité 1, Ateliers 03 et 06, encadrés « Côté décision » |
| **3.** Connaître les composants d'une usine logicielle | Ateliers 00, Git et 02 |
| **4.** Connaître les outils de gestion de configuration | Ateliers 03 et 04 |
| **5.** Identifier les étapes de mise en œuvre et les risques | Ateliers 05, 06 et 07, Activité 3 |
| **6.** Standardiser les livrables | Ateliers 01, 02 et 05 |

---

## Couverture du programme

Les chapitres du [support de cours](../cours.md) suivent l'ordre des ateliers : on voit d'abord ce qu'est un conteneur, puis l'usine qui le fabrique, puis les serveurs qui l'accueillent. Les chapitres 2, 3 et 4 du programme officiel sont donc présentés dans un autre ordre ; leur contenu est complet.

| Chapitre du support | Programme officiel | En pratique |
| :--- | :---: | :--- |
| **1 · La problématique DevOps** : métiers, écarts, conflits | 1 | Activités flash 1 à 3, Activité 1 |
| **2 · La virtualisation des environnements** : Vagrant, Docker | 4 | Atelier 01 |
| **3 · Industrialisation des déploiements** : standardiser les livrables, usine logicielle, intégration continue | 2 | Atelier Git, Atelier 02, Activité flash 4 |
| **4 · Le cloud et la virtualisation** : IaaS, PaaS, nouveaux outils | 3 | Atelier 03, Activité flash 5 |
| **5 · Automatisation du provisioning** : Ansible, Dockerfile (vu dès le chapitre 2) | 5 | Atelier 01 (parties 2 et 3), Atelier 04 |
| **6 · Automatisation des déploiements applicatifs** : Ansible, Liquibase | 6 | Atelier 05 |
| **7 · Monitoring applicatif** : ELK, plan de monitoring | 7 | Atelier 06 |
| **8 · Collaboration entre les équipes** : organisation, user stories de production, cérémonies, ChatOps | 8 | Atelier 07, Activité 2 |
| **9 · Bilan et conclusion** : sécurité, DevSecFinOps, transformation | 9 | Activité 3 ; sécurité présente dans les Ateliers 02, 05, 06 et 07 |

---

## Comment utiliser les encadrés ?

* **« À vous de répondre »** : les questions, reprises en fin d'atelier.
* **« Indice »** et **« Réponse »** sont repliés. Ouvrez-les dès que vous bloquez : l'objectif est de comprendre, pas de deviner.
* **« Côté décision »** : ce que l'outil change pour celui qui arbitre, avec une question à poser à votre équipe.
* Les fichiers à compléter contiennent des `???`.

Un navigateur suffit : tout se passe sur AWS Academy.
