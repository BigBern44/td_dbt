{% docs int_google_analytics_session %}

One row per web session. Rolls up raw GA4 events to the session grain (`user_pseudo_id` +
`ga_session_id`), computing session boundaries, duration (via `TIMESTAMP_DIFF`), activity counts
(events, page views, purchases) and the session's traffic source.

Grain: one row per session (`session_id`).

{% enddocs %}
