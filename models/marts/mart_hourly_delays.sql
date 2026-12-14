select
    scheduled_departure_hour,
    count(*) as scheduled_flights,
    round(100.0 * count(*) filter (where arrival_status = 'late')
        / nullif(count(*) filter (where arrival_status in ('on time', 'late')), 0), 1) as late_pct
from {{ ref('fct_flights') }}
group by all
having count(*) >= 100