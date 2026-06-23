{% docs int_sales_database_order %}

One row per order. Enriches each order from the sales database with measures aggregated from its
order lines (item count, quantity, items amount, shipping cost, total amount) and its customer
feedback (feedback count, average score), and joins customer location (city, state) used
downstream to attach the account manager.

Grain: one row per `order_id`.

{% enddocs %}
