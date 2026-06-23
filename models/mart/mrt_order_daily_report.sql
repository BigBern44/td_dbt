with

orders as (

    select * from {{ ref('int_sales_database_order') }}

),

region_mapping as (

    select * from {{ ref('stg_account_manager_region_mapping') }}

),

-- rattachement de l'account manager via l'État du client
orders_enriched as (

    select
        o.order_date,
        o.order_status,
        coalesce(m.account_manager, 'unassigned')   as account_manager,
        o.total_order_amount,
        o.avg_feedback_score
    from orders as o
    left join region_mapping as m on o.customer_state = m.state

),

daily_report as (

    select
        -- dimensions
        order_date,
        order_status,
        account_manager,

        -- mesures
        count(*)                        as order_count,
        sum(total_order_amount)         as total_revenue,
        avg(avg_feedback_score)         as avg_feedback_score
    from orders_enriched
    group by order_date, order_status, account_manager

),

final as (

    select
        -- clé surrogate à la maille du rapport
        {{ dbt_utils.generate_surrogate_key([
            'order_date',
            'order_status',
            'account_manager'
        ]) }}                           as order_daily_report_id,

        order_date,
        order_status,
        account_manager,
        order_count,
        total_revenue,
        avg_feedback_score

    from daily_report

)

select * from final
