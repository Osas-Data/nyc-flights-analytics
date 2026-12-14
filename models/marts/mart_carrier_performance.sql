select
    a.carrier_code,
    a.airline_name,
    count(*) as scheduled_flights,
    round(100.0 * count(*) filter (where f.arrival_status = 'on time')
        / nullif(count(*) filter (where f.arrival_status in ('on time', 'late')), 0), 1) as on_time_pct,
    round(100.0 * count(*) filter (where f.is_cancelled) / count(*), 1) as cancelled_pct
from {{ ref('fct_flights') }} as f
inner join {{ ref('dim_airlines') }} as a using (carrier_code)
group by all