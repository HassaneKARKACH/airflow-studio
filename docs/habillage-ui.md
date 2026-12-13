# L'habillage de l'UI d'Airflow

> *Reconnaître une instance au premier coup d'œil.*

Cette page montre comment l'UI d'**Airflow 3** s'habille avec trois fonctions natives, versionnées
dans le dépôt et portées par l'**image custom** et le chart Helm.

| Airflow par défaut | airflow-studio |
| --- | --- |
| ![Accueil d'Airflow par défaut : le titre « Bienvenue » et l'icône d'Airflow](img/ui-accueil-reference.png) | ![Accueil habillé en thème sombre : quatre alertes, le nom d'instance en titre, le logo HK et le filet bleu](img/ui-accueil-sombre.png) |

## Trois fonctions natives

| Fonction | Ce qu'elle change à l'écran | Où elle se règle |
| --- | --- | --- |
| **Nom d'instance** | Le titre de l'accueil : « airflow-studio » remplace « Bienvenue » | [deploy/theme.yaml](../deploy/theme.yaml) |
| **Thème** | Les couleurs, la police, le filet et le logo | [deploy/theme.yaml](../deploy/theme.yaml), [hk-light.svg](../image/ui/hk-light.svg) et [hk-dark.svg](../image/ui/hk-dark.svg) |
| **Alertes** | Les bandeaux en haut de l'accueil | [deploy/alerts.yaml](../deploy/alerts.yaml) |

## Le thème

Le thème est un JSON que le chart transmet à l'api-server. Il tient dans un seul fichier du dépôt.

- **Couleurs** : deux échelles de onze nuances, `brand` et `gray`, complétées par `black` et
  `white` et écrites en **OKLCH**. Une seule palette sert les deux thèmes : fond bleu ciel en
  clair, bleu nuit en sombre. Les états des tâches et les liens gardent les couleurs d'Airflow.
- **Police** : une pile à chasse fixe pour les titres et le texte, qui commence par
  **Cascadia Code**, affichée si le poste l'a. Les graphiques gardent la leur.
- **Filet** : une ligne de 2 px en haut de l'écran, au bleu de marque `#5b9afb`.
- **Logo** : les initiales HK, dans un anneau qui fait un tour au chargement. Deux SVG animés, un
  par thème, sont copiés dans l'image par le [Dockerfile](../image/Dockerfile) et affichés en 44 px
  par le CSS du thème.

L'échelle de marque, dans [deploy/theme.yaml](../deploy/theme.yaml) :

```json
              "brand": {
                "50": { "value": "oklch(0.98 0.009 258.8)" },
                "100": { "value": "oklch(0.962 0.017 258.8)" },
                "200": { "value": "oklch(0.923 0.035 258.8)" },
                "300": { "value": "oklch(0.865 0.062 258.8)" },
                "400": { "value": "oklch(0.689 0.158 258.8)" },
                "500": { "value": "oklch(0.61 0.14 258.8)" },
                "600": { "value": "oklch(0.53 0.121 258.8)" },
                "700": { "value": "oklch(0.399 0.092 258.8)" },
                "800": { "value": "oklch(0.324 0.074 258.8)" },
                "900": { "value": "oklch(0.259 0.059 258.8)" },
                "950": { "value": "oklch(0.179 0.041 258.8)" }
              },
```

| Grille par défaut | Grille, thème sombre |
| --- | --- |
| ![Vue grille d'un DAG avec l'habillage par défaut d'Airflow](img/ui-grille-reference.png) | ![Vue grille du même DAG en thème sombre : quatre états de tâche distincts sur fond bleu nuit](img/ui-grille-sombre.png) |

| Accueil, thème clair | Grille, thème clair |
| --- | --- |
| ![Accueil habillé en thème clair, sur fond bleu ciel](img/ui-accueil-clair.png) | ![Vue grille en thème clair : les mêmes couleurs d'état sur fond bleu ciel](img/ui-grille-clair.png) |

| Logo, thème sombre | Logo, thème clair |
| --- | --- |
| ![Logo HK en bleu de marque et blanc cassé, sur la barre de navigation sombre](img/ui-logo-sombre.png) | ![Logo HK dans des bleus plus foncés, pour le fond clair](img/ui-logo-clair.png) |

## Les alertes

Les messages de l'accueil sont une simple liste. Chacun a une **catégorie**, `info`, `warning` ou
`error`, qui lui donne sa couleur, et s'écrit en **Markdown**.

```yaml
- message: "Bienvenue sur **airflow-studio**."
  category: info
- message: "Maintenance prévue demain à 10 h : l'instance sera coupée dix minutes."
  category: warning
```

Le code et les messages sont séparés :

- le **code** est dans l'image : la classe `Alerts` de
  [airflow_local_settings.py](../image/airflow_local_settings.py) rouvre le fichier à chaque lecture de la liste ;
- les **messages** sont dans un ConfigMap, créé depuis
  [deploy/alerts.yaml](../deploy/alerts.yaml) et monté sur l'api-server par
  [deploy/values.yaml](../deploy/values.yaml).

Un message se change donc **sans reconstruire l'image ni redémarrer un pod**. Une entrée mal formée
est ignorée, les autres s'affichent.

## Changer l'habillage

```console
$ make alerts   # applique deploy/alerts.yaml, sans aucun redémarrage
$ make apply    # applique un réglage modifié de deploy/ et attend les pods redémarrés
$ make reload   # reconstruit l'image (logos, DAGs, classe d'alertes), la charge et redémarre les pods d'Airflow
```
