# Glossaire

Une phrase par mot, sans jargon. Utile pendant les ateliers, et après, en réunion.

## La démarche

| Mot | En une phrase |
| :--- | :--- |
| **DevOps** | une façon de travailler où ceux qui développent et ceux qui exploitent partagent le même objectif : livrer souvent, sans casser |
| **Chaîne de valeur** | toutes les étapes, et toutes les attentes, entre une idée et son usage par le client |
| **CALMS** | les cinq piliers de DevOps : culture, automatisation, Lean, mesure, partage |
| **Indicateurs DORA** | fréquence de déploiement, délai de livraison, taux d'échec des changements, temps de rétablissement |
| **User story de production** | un besoin de l'exploitation (voir, arrêter, rétablir) écrit dans le même backlog que les besoins du métier |
| **Revue d'incident sans coupable** | on cherche ce qui, dans le système, a permis l'erreur, pas qui l'a faite |
| **ChatOps** | lancer et suivre les opérations depuis la messagerie de l'équipe |
| **DevSecOps** | la sécurité vérifiée à chaque étape, et non à la fin |
| **FinOps** | rendre les dépenses du cloud visibles à ceux qui les déclenchent, pour qu'ils décident mieux |

## Les environnements

| Mot | En une phrase |
| :--- | :--- |
| **Recette** (*staging*) | l'environnement où l'on essaie avant la production ; il doit lui ressembler |
| **Provisioning** | créer et préparer une machine pour qu'elle soit prête à recevoir une application |
| **Machine virtuelle** | un ordinateur complet simulé dans un autre, avec son propre système |
| **Conteneur** | une application et ses dépendances, isolées, qui partagent le système de la machine |
| **Image** | le modèle figé à partir duquel on démarre des conteneurs |
| **IaaS** | louer des machines ; on gère tout ce qu'il y a dessus |
| **PaaS** | livrer son application ; le fournisseur gère les machines |
| **SaaS** | utiliser un logiciel prêt à l'emploi |
| **Infrastructure as Code** | décrire serveurs et réseaux dans des fichiers relus et versionnés |
| **Idempotent** | relancer l'action ne change rien si tout est déjà en place |
| **Dérive** | l'écart entre ce que dit le code et ce qui existe réellement |

## L'usine et la livraison

| Mot | En une phrase |
| :--- | :--- |
| **Usine logicielle** | l'ensemble des outils qui transforment le code en version livrable, automatiquement |
| **Intégration continue (CI)** | chaque modification est construite et testée aussitôt |
| **Livraison continue (CD)** | chaque version validée peut partir en production à tout moment |
| **Pipeline** | la suite d'étapes automatiques lancée par une modification |
| **Runner** | la machine qui exécute les étapes du pipeline |
| **Artefact, livrable** | ce que produit le pipeline et que l'on déploie tel quel |
| **Registre** | le magasin où l'on range les images, par version |
| **Commit** | un enregistrement du code, avec son auteur et sa raison |
| **Merge Request** | la demande d'intégrer une modification, après relecture |
| **CVE** | l'identifiant public d'une faille de sécurité connue |
| **Coffre** (*vault*) | un endroit chiffré pour les mots de passe et les clés |
| **Migration de base** | une évolution de la structure des données, écrite et rejouable |
| **Retour arrière** (*rollback*) | remettre en service la version précédente |

## Les outils de la formation

| Outil | À quoi il sert ici | Atelier |
| :--- | :--- | :---: |
| **Terraform** | créer des serveurs chez AWS | 03 |
| **Vagrant** | créer un poste de développement identique pour tous | 01 |
| **Docker** | fabriquer une image, la lancer dans un conteneur | 01 |
| **Docker Compose** | lancer Padel365 complète en une commande | 01 |
| **GitLab CI** | tester, construire, publier à chaque modification | 02 |
| **Trivy** | chercher les failles connues dans une image | 02 |
| **Ansible** | configurer les serveurs et déployer | 04, 05 |
| **Liquibase** | faire évoluer la base de données | 05 |
| **Elasticsearch, Logstash, Kibana (ELK)** | stocker, transformer et montrer les journaux | 06 |
| **Filebeat** | envoyer les journaux des serveurs vers Logstash | 06 |
| **Hubot** | exécuter des commandes depuis la messagerie | 07 |

## Cités dans le cours

| Outil | Famille |
| :--- | :--- |
| **Puppet, Chef, Salt** | gestion de configuration, comme Ansible |
| **Capistrano, Fabric** | déploiement par scripts, en Ruby et en Python |
| **Flyway** | évolutions de base de données, comme Liquibase |
| **Jenkins, GitHub Actions** | intégration continue, comme GitLab CI |
| **Lita** | robot de messagerie, comme Hubot |
