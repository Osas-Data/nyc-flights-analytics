-- Grain: one row per scheduled departure.
select
    *,
    case
        when is_cancelled then 'cancelled'
        when arrival_delay_minutes is null then 'no arrival record'
        when arrival_delay_minutes < 15 then 'on time'
        else 'late'
    end as arrival_status
from {{ ref('int_flights_with_weather') }}