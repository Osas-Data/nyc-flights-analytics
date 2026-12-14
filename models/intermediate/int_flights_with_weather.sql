select
    f.*,
    w.temperature_f,
    w.wind_speed_mph,
    w.precipitation_inches,
    w.visibility_miles
from {{ ref('stg_flights') }} as f
left join {{ ref('stg_weather') }} as w
    on f.origin_code = w.origin_code
    and f.scheduled_hour_utc = w.observed_hour_utc