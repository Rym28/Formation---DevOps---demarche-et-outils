# Évaluation des Acquis

Comme le prévoit le programme **MG708 « DevOps : démarche et outils »**, vos acquis sont évalués par des QCM, des mises en situation et des travaux pratiques :

| Moment | Support |
| :--- | :--- |
| Avant la formation | questionnaire de positionnement, envoyé par le formateur |
| Chapitres 1, 3 et 4 | les [activités flash](activites.md), corrigées tout de suite |
| Chaque atelier | critères de validation en fin d'énoncé, questions « À vous de répondre » |
| Trois mises en situation | les [activités](activites.md) : chaîne de valeur, collaboration, feuille de route |
| Fin du jour 2 | QCM ci-dessous, puis le même questionnaire de positionnement, pour mesurer votre progression |

---

## QCM de fin de formation

Une seule bonne réponse par question. Le formateur donne la correction en séance.

1. Chez Padel365, une modification demande trois jours de travail et met trois semaines à arriver en production. Que faut-il regarder en premier ?
    a) la vitesse des développeurs · b) le langage utilisé · c) les attentes entre les étapes · d) le nombre de serveurs
2. D'où vient le conflit classique entre développement et exploitation ?
    a) d'un manque de compétences · b) d'objectifs opposés : changer d'un côté, rester stable de l'autre · c) des outils utilisés · d) de l'Agilité
3. Quel ensemble forme les indicateurs DORA ?
    a) fréquence de déploiement, délai de livraison, taux d'échec, temps de rétablissement · b) nombre de lignes, de tests, de bugs et de commits · c) coût, marge, chiffre d'affaires, effectif · d) processeur, mémoire, disque, réseau
4. Pourquoi déployer en production l'image testée en recette, sans la reconstruire ?
    a) pour gagner de la place · b) parce que le registre l'impose · c) pour éviter de payer deux fois · d) pour être sûr que ce qui tourne est ce qui a été testé
5. Dans un pipeline, un test échoue. Que doit-il se passer ?
    a) l'image est publiée avec un avertissement · b) le pipeline s'arrête, aucune image n'est publiée · c) le test est relancé jusqu'à ce qu'il passe · d) le chef de projet est prévenu par courrier
6. Vous louez une machine virtuelle et gérez tout ce qui tourne dessus. C'est :
    a) du SaaS · b) du PaaS · c) de l'IaaS · d) du serverless
7. Que fait `terraform plan` ?
    a) il montre ce qui serait créé, modifié ou détruit, sans rien changer · b) il crée les serveurs · c) il calcule le budget annuel · d) il configure les paquets
8. Qu'est-ce qui distingue un conteneur d'une machine virtuelle ?
    a) il a son propre noyau · b) il ne peut pas aller sur le réseau · c) il est toujours plus sûr · d) il partage le noyau de la machine hôte
9. À quoi sert un `Vagrantfile` ?
    a) à déployer en production · b) à décrire un environnement de développement que chacun recrée à l'identique · c) à stocker les mots de passe · d) à analyser les journaux
10. Vous relancez un playbook Ansible et lisez `changed=0`. Cela veut dire :
    a) que le playbook a échoué · b) que les serveurs sont éteints · c) que les serveurs sont déjà dans l'état voulu · d) qu'il faut le relancer avec plus de droits
11. Quel outil appartient à la même famille qu'Ansible ?
    a) Puppet · b) Kibana · c) Hubot · d) Trivy
12. Où ranger le mot de passe de la base nécessaire au déploiement ?
    a) dans le playbook · b) dans un commentaire du code · c) dans la messagerie de l'équipe · d) dans un coffre chiffré, dont la clé ne va pas dans Git
13. Comment Liquibase sait-il quelles évolutions appliquer ?
    a) il compare les dates des fichiers · b) il lit le registre des évolutions déjà passées, gardé dans la base · c) il interroge Git · d) il les applique toutes à chaque fois
14. Une évolution déjà passée en production contient une erreur. Que faire ?
    a) corriger son texte dans le changelog · b) modifier la base à la main · c) ajouter une nouvelle évolution qui corrige · d) supprimer la table de suivi
15. Dans ELK, quel composant découpe une ligne de journal en champs ?
    a) Logstash · b) Kibana · c) Elasticsearch · d) Nginx
16. Quelle alerte est la plus utile à l'astreinte ?
    a) « processeur à 70 % » · b) « une erreur dans les journaux » · c) « disque utilisé à moitié » · d) « 5 % des requêtes échouent depuis 5 minutes »
17. Qu'est-ce qu'une user story de production ?
    a) le récit d'un incident · b) un besoin d'exploitation, écrit dans le même backlog que les besoins du métier · c) la documentation d'un serveur · d) le planning des astreintes
18. Un robot ChatOps peut déployer en production. Quelle précaution est indispensable ?
    a) lui donner un nom amusant · b) le limiter aux heures de bureau · c) vérifier qui demande, contrôler la saisie et garder une trace · d) l'arrêter le week-end
19. « DevSecOps » veut dire surtout :
    a) vérifier la sécurité à chaque étape, dès le début · b) confier la sécurité à une équipe séparée, à la fin · c) acheter un pare-feu · d) interdire les déploiements
20. Par quoi commencer une transformation DevOps ?
    a) acheter tous les outils en une fois · b) créer une équipe DevOps isolée · c) réorganiser toute la DSI · d) une application, une mesure de départ, une première amélioration visible
