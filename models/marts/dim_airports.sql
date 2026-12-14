with codes as (
    select airport_code from {{ ref('stg_airports') }}
    union
    select origin_code from {{ ref('stg_flights') }}
    union
    select destination_code from {{ ref('stg_flights') }}
)
select
    c.airport_code,
    coalesce(a.airport_name, 'Unknown airport') as airport_name,
    a.latitude,
    a.longitude,
    a.time_zone,
    a.airport_code is not null as is_in_reference_data
from codes as c
left join {{ ref('stg_airports') }} as a using (airport_code)