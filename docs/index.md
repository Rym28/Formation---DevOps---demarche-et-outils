# DevOps : démarche et outils

Bienvenue sur le portail des ateliers pratiques de la formation ib Cegos **DevOps : démarche et outils** (réf. MG708, 2 jours).
Vous suivez une même application, **Padel365**, de l'idée à la production : à chaque étape, un problème concret, un outil pour le régler, et ce que cela change pour l'équipe qui décide.

---

## Le fil rouge : Padel365

Padel365 gère les joueurs, les matchs et le classement d'un club de padel. Elle est volontairement simple : on étudie la façon de la livrer, pas son code.

```text
web (React + Nginx) ──/api──> api (Spring Boot, Java 21) ──> PostgreSQL 17
```

L'équipe : **Nora** demande, au nom des joueurs ; **Léa** développe ; **Hugo** exploite. Aujourd'hui, une petite modification met trois semaines à atteindre les joueurs. À la fin des deux jours, la même livraison prend quelques minutes, et l'équipe sait revenir en arrière.

---

## Le parcours

```mermaid
flowchart TB
    subgraph J1["Jour 1 : un livrable standard, des serveurs en code"]
        direction LR
        A1["Activité 1<br/>Où part le temps ?"] --> L1["01 · Environnements<br/>Vagrant, Docker"] --> L2["02 · Usine<br/>GitLab CI, Trivy"] --> L3["03 · Cloud<br/>Terraform"]
    end
    subgraph J2["Jour 2 : une livraison sans stress"]
        direction LR
        L4["04 · Serveurs<br/>Ansible"] --> L5["05 · Déployer<br/>Liquibase"] --> L6["06 · Comprendre<br/>ELK"] --> L7["07 · Partager<br/>ChatOps"] --> A3["Activités 2 et 3<br/>Équipes, feuille de route"]
    end
    J1 --> J2
```

[:octicons-arrow-right-24: Voir le détail des ateliers](labs/index.md){ .md-button .md-button--primary }

---

## Chacun son angle

Le groupe réunit des métiers différents : c'est un atout. Tout le monde fait les mêmes ateliers ; ce que vous y cherchez peut changer.

| Vous êtes plutôt… | Regardez surtout | Si vous avez de l'avance ou un doute |
| :--- | :--- | :--- |
| **Développement** | les étapes à écrire soi-même, l'Atelier 02 (pipeline) | les parties facultatives, les bonus |
| **Architecture** | les comparaisons, les limites de chaque outil, le fil sécurité | les exercices facultatifs de l'Atelier 01, partie 3, et les questions ouvertes |
| **Pilotage, décision** | les encadrés **« Côté décision »** (délai, coût, risque) et les activités | les réponses repliées : ouvrez-les sans attendre, l'important est de comprendre ce qui se joue |

Un mot inconnu ? Le [glossaire](glossaire.md) les explique en une phrase.

---

## L'environnement

Tout se passe dans le navigateur, sur **AWS Academy** :

* **votre** poste de travail `bootstrap` et **vos** serveurs, créés en une commande ;
* l'**usine partagée** du formateur : GitLab, son registre d'images et son exécuteur de pipelines.

Commencez par l'[Atelier 00](labs/00-preparer-environnement.md).
