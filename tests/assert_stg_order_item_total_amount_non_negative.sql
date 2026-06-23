-- TD9 - Exercice 2, Partie 2 (1)
-- Sur stg_sales_database_order_item : aucune commande ne doit avoir un montant total négatif.
-- Le montant total d'une commande = somme, sur ses lignes, de (item_price * quantity) + shipping_cost.
-- Le test passe si la requête ne renvoie aucune ligne.

select
    order_id,
    sum(item_price * quantity) + sum(shipping_cost) as order_total_amount
from {{ ref('stg_sales_database_order_item') }}
group by order_id
having sum(item_price * quantity) + sum(shipping_cost) < 0
