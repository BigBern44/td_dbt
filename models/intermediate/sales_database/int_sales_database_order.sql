with

orders as (

    select * from {{ ref('stg_sales_database_order') }}

),

order_items as (

    select * from {{ ref('stg_sales_database_order_item') }}

),

feedbacks as (

    select * from {{ ref('stg_sales_database_feedback') }}

),

users as (

    select * from {{ ref('stg_sales_database_user') }}

),

-- agrégation des lignes de commande à la maille commande
order_items_agg as (

    select
        order_id,
        count(*)                            as item_count,
        sum(quantity)                       as total_quantity,
        sum(item_price * quantity)          as total_items_amount,
        sum(shipping_cost)                  as total_shipping_cost
    from order_items
    group by order_id

),

-- agrégation des avis à la maille commande
feedback_agg as (

    select
        order_id,
        count(*)                            as feedback_count,
        avg(feedback_score)                 as avg_feedback_score
    from feedbacks
    group by order_id

),

final as (

    select
        -- clés
        o.order_id,
        o.customer_id,

        -- attributs commande
        o.order_status,
        o.ordered_at,
        o.approved_at,
        o.picked_up_at,
        o.delivered_at,
        o.estimated_delivery_at,
        date(o.ordered_at)                                  as order_date,

        -- délai de livraison réel (en jours)
        timestamp_diff(o.delivered_at, o.ordered_at, day)   as delivery_days,

        -- localisation client (sert au rattachement account manager dans le mart)
        u.customer_city,
        u.customer_state,

        -- mesures lignes de commande
        coalesce(oi.item_count, 0)                          as item_count,
        coalesce(oi.total_quantity, 0)                      as total_quantity,
        coalesce(oi.total_items_amount, 0)                  as total_items_amount,
        coalesce(oi.total_shipping_cost, 0)                 as total_shipping_cost,
        coalesce(oi.total_items_amount, 0)
            + coalesce(oi.total_shipping_cost, 0)           as total_order_amount,

        -- mesures avis
        coalesce(f.feedback_count, 0)                       as feedback_count,
        f.avg_feedback_score

    from orders as o
    left join order_items_agg as oi on o.order_id = oi.order_id
    left join feedback_agg as f on o.order_id = f.order_id
    left join users as u on o.customer_id = u.customer_id

)

select * from final
