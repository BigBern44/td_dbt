{% docs int_sales_database_user %}

One row per customer. Enriches each customer from the sales database with their purchasing
behaviour: number of orders, total amount spent (computed from order lines and shipping), and
first/last order timestamps.

Grain: one row per `customer_id`.

{% enddocs %}
