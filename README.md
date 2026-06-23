# td_dbt — Analytics Engineering (dbt + BigQuery)

Modélisation des données d'entreprise (jeu de données type Olist marketplace) avec **dbt** sur
**BigQuery**, à partir de trois sources. Pipeline : `sources` → `staging` → `intermediate` → `mart`.

> Conventions et couche staging alignées sur le projet de référence `td_ynov_dbt`.
> **Nommage à underscore simple** : `stg_<source>_<table>`, `int_<source>_<objet>`, `mrt_<objet>`.

## Sources

| Source (dataset BigQuery) | Type | Tables |
|---------------------------|------|--------|
| `sales_database` (`td2_ynov`) | interne | `order`, `order_item`, `payment`, `product`, `seller`, `user`, `feedback` |
| `google_analytics_4` (`td4_ynov`) | externe | `event_flattened` |
| `google_sheets` (`td5_ynov`) | externe | `account_manager_region` |

## Structure

```
models/
├── staging/                         # stg_<source>_<table>  (view, nettoyage)
│   ├── sales_database/   (+ _sales_database_sources.yml)
│   ├── google_analytics/(+ _google_analytics_sources.yml)
│   └── google_sheets/   (+ _google_sheets_sources.yml)
├── intermediate/                    # int_<source>_<objet>  (view)
│   ├── sales_database/   int_sales_database_order, int_sales_database_user
│   └── google_analytics/int_google_analytics_session
└── mart/                            # mrt_order_daily_report (table)
tests/                               # tests singular (.sql, doivent renvoyer 0 ligne)
```

## Modèles

| Modèle | Grain | S'appuie sur |
|--------|-------|--------------|
| `int_sales_database_order` | 1 ligne / commande | stg order, order_item (agg), feedback (agg), user |
| `int_sales_database_user`  | 1 ligne / client   | stg user, order, order_item |
| `int_google_analytics_session` | 1 ligne / session | stg event (agrégé par session) |
| `mrt_order_daily_report` | jour × statut × account manager | int_sales_database_order + stg account_manager_region |

> Le mapping `account_manager_region` ne contient que `state` → `account_manager` (pas de colonne
> `region`) : le mart est donc agrégé par jour × statut × account manager.

## Démarrage

Connexion BigQuery via dbt Cloud, ou `~/.dbt/profiles.yml` pour un run local (la clé doit
correspondre à `profile: 'default'` de `dbt_project.yml`) :

```yaml
default:
  target: dev
  outputs:
    dev:
      type: bigquery
      method: oauth
      project: <gcp-project-id>
      dataset: dbt_dev
      location: EU
      threads: 4
```

```bash
dbt deps                                     # installe dbt_utils
dbt build                                    # run + tests
dbt run --select staging                     # une couche
dbt run --select +mrt_order_daily_report     # un modèle et ses dépendances amont
dbt docs generate && dbt docs serve          # documentation
```
