with

events as (

    select * from {{ ref('stg_google_analytics_event') }}

),

-- agrégation des événements bruts à la maille session
session_agg as (

    select
        -- une session GA4 est unique par (user_pseudo_id, ga_session_id)
        {{ dbt_utils.generate_surrogate_key([
            'user_pseudo_id',
            'ga_session_id'
        ]) }}                                                   as session_id,

        user_pseudo_id,
        ga_session_id,

        -- bornes de la session
        min(event_at)                                           as session_start_at,
        max(event_at)                                           as session_end_at,
        timestamp_diff(max(event_at), min(event_at), second)    as session_duration_seconds,

        -- activité
        count(*)                                                as event_count,
        countif(event_name = 'page_view')                       as page_view_count,
        countif(event_name = 'purchase')                        as purchase_count,

        -- contexte (constant au sein d'une session)
        any_value(browser)                                      as browser,
        any_value(traffic_source_medium)                        as traffic_source_medium,
        any_value(traffic_source_source)                        as traffic_source_source,
        any_value(traffic_source_name)                          as traffic_source_name

    from events
    group by user_pseudo_id, ga_session_id

)

select * from session_agg
