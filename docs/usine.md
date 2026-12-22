# L'usine logicielle de la session

L'usine est **partagée** par tout le groupe : un seul GitLab, un seul registre d'images, un seul exécuteur de pipelines (*runner*). Vos serveurs, eux, sont dans **votre** compte AWS Academy (Atelier 00).

<!-- pdf -->
[:material-file-pdf-box: Fiche usine du stagiaire, PDF (adresses, compte, jeton, dépannage)](assets/MG708_usine_stagiaires.pdf){ .md-button download }
<!-- /pdf -->

## Les adresses

| Service | Adresse | Sert à |
| :--- | :--- | :--- |
| GitLab | <https://gitlab.98-88-225-220.sslip.io> | dépôt `padel365/padel365`, pipelines (Ateliers 00, Git, 02, 03 et 04) |
| Registre d'images | `registry.98-88-225-220.sslip.io` | images `api` et `web` de Padel365 (Ateliers 01, 02, 05 à 07) |

GitLab s'ouvre dans le navigateur de votre poste. Le registre sert aux commandes `docker` : il ne s'ouvre pas dans un navigateur. Sur `bootstrap`, les adresses sont déjà dans des variables :

```bash
# Affiche les adresses de l'usine
echo $GITLAB_URL $REGISTRE
```

## Votre compte

| Ce qu'il vous faut | Où le trouver |
| :--- | :--- |
| Votre identifiant | votre prénom, en minuscules et sans accent |
| Votre mot de passe GitLab | remis par le formateur, en message privé |
| Votre jeton d'accès (pour `git` et le registre) | créé par vous-même, [Atelier 00](labs/00-preparer-environnement.md) |

<div class="admonition warning" markdown>
<p class="admonition-title"><strong>Vos secrets restent privés</strong></p>

Ne collez ni mot de passe ni jeton dans un canal commun ou dans un fichier du dépôt. Mot de passe perdu : demandez au formateur de le réinitialiser. Jeton perdu ou montré par erreur : supprimez-le dans GitLab et créez-en un autre.

</div>

## L'usine ne répond pas ?

| Symptôme | Que faire |
| :--- | :--- |
| Adresse introuvable, ou erreur `502` | l'usine démarre (environ 5 minutes) : prévenez le formateur, puis réessayez |
| `401`, ou « mot de passe incorrect » | vérifiez l'identifiant : votre prénom, en minuscules |
| `docker login` refusé | utilisez votre **jeton**, pas votre mot de passe |
| Pipeline longtemps `pending` | le runner sert toute la salle : patientez une à deux minutes |
