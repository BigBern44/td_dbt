-- TD9 - Exercice 2, Partie 2 (2) : test singular supplémentaire.
-- Cohérence chronologique : une commande ne peut pas être livrée avant d'avoir été passée.
-- On ne contrôle que les commandes effectivement livrées (delivered_at non nul).
-- Le test passe si la requête ne renvoie aucune ligne.

select
    order_id,
    ordered_at,
    delivered_at
from {{ ref('stg_sales_database_order') }}
where delivered_at is not null
  and delivered_at < ordered_at
