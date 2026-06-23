# TD9 - Documentation & tests - Assumptions to verify

These files were generated from TD6 (staging) and TD7 (intermediate + mart).
Column names of the staging models were INFERRED from the joins used in TD7,
because TD6 asked you to rename columns and the staging .sql were not provided.
Check each point below against your actual staging models and adjust.

## Names to verify
- Primary keys: order_id, order_item_id, user_id, feedback_id, product_id, event_pk, state.
  -> order_item_id and event_pk are surrogate keys (concatenation). Use your real column name.
- order_item amount column: assumed `total_order_item_amount` (TD7 also shows `price` / `quantity`).
- user columns: assumed `user_city` / `user_state` (the TD7 user query also uses `customer_city`).

## accepted_values to confirm
- stg_sales_database__order.order_status: Olist-style values
  (created, approved, invoiced, processing, shipped, delivered, unavailable, canceled).
- stg_sales_database__feedback.feedback_score: 1..5.
- stg_google_analytics__event.event_name: add an accepted_values test once you know
  the exact set of event names in your data (e.g. page_view, session_start, ...).

## Relationships tests (referential integrity)
A `relationships` test checks that every foreign-key value in the child model
exists in the referenced primary-key column of the parent model (no orphan rows).
Implemented:
- order.user_id            -> user.user_id
- order_item.order_id      -> order.order_id
- order_item.product_id    -> product.product_id
- feedback.order_id        -> order.order_id

## Missing models
The sales_database source has 7 tables. Only order, order_item, user, feedback
and product are referenced in TD7. Add .yml files for the remaining staging
models following the same pattern.

## dbt version note
Files use the `data_tests:` key (dbt 1.8+ / Fusion). On older dbt versions,
rename `data_tests:` to `tests:`.
