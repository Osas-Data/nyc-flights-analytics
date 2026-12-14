with flagged as (
    select
        arrival_status,
        is_cancelled,
        case
            when precipitation_inches is null or visibility_miles is null then 'no weather data'
            when visibility_miles < 3 then 'low visibility'
            when precipitation_inches > 0 then 'rain or snow'
            else 'dry and clear'
        end as weather_condition
    from {{ ref('fct_flights') }}
)
select
    weather_condition,
    count(*) as scheduled_flights,
    round(100.0 * count(*) filter (where arrival_status = 'late')
        / nullif(count(*) filter (where arrival_status in ('on time', 'late')), 0), 1) as late_pct,
    round(100.0 * count(*) filter (where is_cancelled) / count(*), 1) as cancelled_pct
from flagged
group by all