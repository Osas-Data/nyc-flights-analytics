select
    origin as origin_code,
    cast(time_hour as timestamptz) as observed_hour_utc,
    temp as temperature_f,
    wind_speed as wind_speed_mph,
    precip as precipitation_inches,
    visib as visibility_miles
from {{ source('raw', 'weather') }}
qualify row_number() over (partition by origin, time_hour order by temp) = 1