# DevOps : démarche et outils (MG708)

> **Formatrice :** Rym Regaieg · **Durée :** 2 jours
> **Application fil rouge :** *Padel365* (React + Nginx, Spring Boot / Java 21, PostgreSQL 17)

## Support en ligne

Tout le contenu de la formation est publié sur le site :
**<https://rym28.github.io/Formation---DevOps---demarche-et-outils/>**

* support de cours, en lecture seule ou en PDF ;
* ateliers pas à pas, réalisés sur AWS Academy depuis un navigateur ;
* cinq activités flash et trois activités de groupe, un glossaire et le QCM de fin.

## Les ateliers

| # | Atelier | Outils |
| :---: | :--- | :--- |
| 00 | Préparer l'environnement | AWS CloudShell, GitLab |
| 01 | Virtualiser les environnements | Vagrant, Docker, Docker Compose |
| Git | Les gestes de base | Git, GitLab |
| 02 | L'usine logicielle : tester, construire, analyser | GitLab CI, Trivy |
| 03 | Créer des serveurs dans le cloud | Terraform |
| 04 | Préparer les serveurs | Ansible |
| 05 | Déployer l'application et sa base | Ansible, Liquibase |
| 06 | Comprendre un incident | ELK |
| 07 | Déployer depuis la messagerie | Hubot |

Facultatif : 01, partie 4 (le vrai Dockerfile de l'API).

## Contenu du dépôt

| Dossier | Contenu |
| :--- | :--- |
| `labs/` | énoncés (`README.md`), fichiers de départ et scripts de l'environnement |
| `docs/` | sources du site (MkDocs) ; `docs/labs/` est généré à partir de `labs/` |

## Consulter le site en local (facultatif)

```bash
pip install mkdocs-material pymdown-extensions
python -m mkdocs serve   # http://127.0.0.1:8000
```
