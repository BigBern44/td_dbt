{% docs mrt_order_daily_report %}

Daily order report consumed by the business dashboards. Combines orders (sales database) with the
account-manager mapping (Google Sheets) by joining on the customer state, then aggregates orders
by day, order status and account manager.

Measures: number of orders, total revenue (items + shipping) and average customer feedback score.
Orders whose state has no mapping are reported under the `unassigned` account manager.

Grain: one row per (`order_date`, `order_status`, `account_manager`).

{% enddocs %}
