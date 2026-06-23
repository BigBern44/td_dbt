with

users as (

    select * from {{ ref('stg_sales_database_user') }}

),

orders as (

    select * from {{ ref('stg_sales_database_order') }}

),

order_items as (

    select * from {{ ref('stg_sales_database_order_item') }}

),

-- montant par commande (lignes + frais de port)
order_amounts as (

    select
        order_id,
        sum(item_price * quantity) + sum(shipping_cost) as order_amount
    from order_items
    group by order_id

),

-- agrégation des commandes à la maille client
orders_agg as (

    select
        o.customer_id,
        count(distinct o.order_id)          as total_orders,
        min(o.ordered_at)                   as first_order_at,
        max(o.ordered_at)                   as last_order_at,
        sum(coalesce(oa.order_amount, 0))   as total_spent
    from orders as o
    left join order_amounts as oa on o.order_id = oa.order_id
    group by o.customer_id

),

final as (

    select
        -- clé
        u.customer_id,

        -- attributs client
        u.customer_city,
        u.customer_state,
        u.customer_zip_code,

        -- mesures commandes
        coalesce(o.total_orders, 0)         as total_orders,
        coalesce(o.total_spent, 0)          as total_spent,
        o.first_order_at,
        o.last_order_at

    from users as u
    left join orders_agg as o on u.customer_id = o.customer_id

)

select * from final
