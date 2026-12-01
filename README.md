# <picture><source media="(prefers-color-scheme: dark)" srcset="image/ui/hk-dark.svg"><img src="image/ui/hk-light.svg" width="44" align="absmiddle" alt="Le logo HK : les deux initiales dans un anneau de trois arcs et trois points"></picture> airflow-studio

**airflow-studio** est un projet de démo qui illustre comment essayer les nouveautés d'Airflow 3
une à une, sur un Airflow local construit à partir d'une **image custom**.

<a href="docs/habillage-ui.md">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/img/ui-accueil-sombre.png">
    <img src="docs/img/ui-accueil-clair.png" alt="L'accueil d'Airflow habillé : le logo HK, le nom airflow-studio et quatre alertes de couleur">
  </picture>
</a>

*Un avant-goût de l'[habillage de l'UI](docs/habillage-ui.md)*

## La démarche

```
nouveauté ──► annoncé ──► réglé ──► observé ──► verdict
```

1. Choisir une **nouveauté** et relever ce que la documentation d'Airflow **annonce**.
2. La **régler** dans le dépôt : l'image et la configuration sont versionnées, rien n'est posé à
   la main sur l'instance.
3. **Observer** le résultat sur l'Airflow local.
4. Rendre un **verdict** : l'annoncé face à l'observé.

## Ce que montre le projet

| Nouveauté | Ce qu'on y voit |
| --- | --- |
| [L'habillage de l'UI](docs/habillage-ui.md) | Une instance reconnaissable au premier coup d'œil : son nom, son thème et ses alertes, réglés dans le dépôt |

## Le socle

Airflow tourne sur **kind**, un cluster Kubernetes local, avec le chart Helm officiel.

![Le dépôt décrit l'image et le déploiement ; make up construit l'image custom et installe Airflow sur un cluster kind](docs/img/socle.svg)

| Brique | Choix |
| --- | --- |
| Image | Custom, construite sur `apache/airflow:3.4.0` |
| Cluster | kind, sur Docker Engine dans Ubuntu (WSL) |
| Déploiement | Chart Helm officiel d'Airflow 1.22.0 |
| Airflow | 3.4.0, LocalExecutor |

Les commandes se lancent depuis Ubuntu (WSL), à la racine du dépôt :

```console
$ make up      # construit l'image, crée le cluster, installe Airflow et attend qu'il soit prêt
$ make ui      # ouvre l'UI sur http://localhost:8080 (identifiants admin / admin)
$ make status  # liste les pods
$ make resume  # relance le cluster après la réouverture du terminal
$ make down    # supprime le cluster
```
