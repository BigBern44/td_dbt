# CLAUDE.md

Contexte projet pour Claude Code. Projet **Analytics Engineering** : modélisation de données d'entreprise avec **dbt** sur **BigQuery**, à partir de trois sources (une interne, deux externes).

## Objectif métier

Transformer des données brutes en modèles exploitables par le business (dashboards des équipes métier), en suivant les conventions dbt : `sources` -> `staging` -> `intermediate` -> `mart`.

## Stack

- **dbt** (dbt Cloud)
- **BigQuery** comme data warehouse (fonctions SQL BigQuery : `TIMESTAMP_DIFF`, `DATE()`, `SAFE_CAST`, `ROW_NUMBER() OVER (...)`, etc.)

## Sources de données

Déclarées dans `models/sources.yml` :

- **sales_database** (interne) — 7 tables, dont `order`, `order_item`, `user`, `feedback`, `product`.
- **google_sheets** (externe) — `account_manager_region_mapping`.
- **google_analytics_4** (externe) — événements bruts (table `event`).

## Structure du projet

```
models/
├── sources.yml
├── staging/
│   ├── sales_database/        # stg_sales_database__<table>.sql (1 par table source)
│   ├── google_analytics/      # stg_google_analytics__event.sql
│   └── google_sheets/         # stg_google_sheets__account_manager_region_mapping.sql
├── intermediate/
│   ├── sales_database/        # int_sales_database__order.sql, int_sales_database__user.sql
│   └── google_analytics/      # int_google_analytics__session.sql
└── mart/                      # mrt_order_daily_report.sql
tests/                         # tests singular (.sql)
```

## Conventions de nommage

- **staging** : `stg_<source>__<table>` (double underscore entre source et table). Ex : `stg_sales_database__order_item`.
- **intermediate** : `int_<source>__<objet>`. Ex : `int_sales_database__order`.
- **mart** : `mrt_<objet>`. Ex : `mrt_order_daily_report`.
- SQL en minuscules, modèles structurés en CTE nommées.

## Conventions de modélisation par couche

**staging** (matérialisé en `view`) — nettoyage uniquement, un modèle par table source :
- Référencer la source via `{{ source('<source>', '<table>') }}`.
- **Expliciter toutes les colonnes**, jamais de `SELECT *`.
- Renommer les colonnes non explicites.
- Caster les types incorrects (ex. string -> date/timestamp ; convertir `event_timestamp` GA4 en timestamp lisible).
- Si pas de clé primaire naturelle : **créer une PK surrogate** en concaténant plusieurs colonnes (cas `order_item`, `event`).
- Dédupliquer les lignes.

**intermediate** (matérialisé en `view`) — premières transformations métier spécifiques à une source, **jointures clés** entre modèles staging. Toujours `{{ ref('stg_...') }}`, jamais de table en dur.

**mart** (matérialisé en `table`) — modèles finaux reliant plusieurs sources, consommables par les dashboards.

## Modèles existants

| Modèle | Grain | S'appuie sur |
|--------|-------|--------------|
| `int_sales_database__order` | 1 ligne / commande | stg order, order_item (agg), feedback (agg), user |
| `int_sales_database__user` | 1 ligne / client | stg order, order_item, user |
| `int_google_analytics__session` | 1 ligne / session | stg event (agrégé par session) |
| `mrt_order_daily_report` | jour x état x account manager | int_sales_database__order + stg account_manager_region_mapping |

## Relations clés (FK -> PK)

- `order.user_id` -> `user.user_id`
- `order_item.order_id` -> `order.order_id`
- `order_item.product_id` -> `product.product_id`
- `feedback.order_id` -> `order.order_id`
- `user.user_state` <-> `account_manager_region_mapping.state` (jointure du mart)

## Commandes utiles

```bash
dbt deps
dbt run                                       # tous les modèles
dbt run --select staging                      # une couche
dbt run --select +mrt_order_daily_report      # un modèle et ses dépendances amont
dbt build                                     # run + tests
dbt test                                      # tests uniquement
dbt docs generate && dbt docs serve           # documentation
dbt compile --select <model>                  # voir le SQL compilé
```

## Documentation & tests (convention projet)

- **Un fichier par modèle**, même nom que le modèle, même dossier : `<model>.yml` (config/tests/doc des colonnes) et, pour intermediate/mart, `<model>.md` avec un bloc `{% docs <model> %} ... {% enddocs %}` référencé via `description: "{{ doc('<model>') }}"`.
- Descriptions rédigées **en anglais**.
- Tests génériques : `unique` + `not_null` sur les PK, `accepted_values` sur les colonnes à valeurs contraintes, `relationships` sur les FK. Nommer les tests via `name:`.
- Tests singular dans `tests/` (la requête doit renvoyer 0 ligne pour réussir).
- Clé de tests : `data_tests:` (dbt 1.8+ / Fusion) ; utiliser `tests:` sur les versions plus anciennes.

## Points de vigilance

- Les **noms de colonnes finaux dépendent du renommage fait en staging** — vérifier les `.sql` réels avant d'écrire doc/tests (incohérences connues : `total_order_item_amount` vs `price`/`quantity`, `user_city`/`user_state` vs `customer_city`).
- 3 des 7 tables `sales_database` ne sont pas encore référencées dans les modèles intermediate/mart.
- Dans `sources.yml`, `database` = Project ID GCP, `schema` = dataset.
