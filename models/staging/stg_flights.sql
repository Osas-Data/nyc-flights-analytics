select
    md5(concat_ws('|', year, month, day, carrier, flight, origin)) as flight_id,
    make_date(year, month, day) as flight_date,
    cast(time_hour as timestamptz) as scheduled_hour_utc,
    hour as scheduled_departure_hour,
    carrier as carrier_code,
    flight as flight_number,
    tailnum as tail_number,
    origin as origin_code,
    dest as destination_code,
    cast(dep_delay as integer) as departure_delay_minutes,
    cast(arr_delay as integer) as arrival_delay_minutes,
    air_time as air_time_minutes,
    distance as distance_miles,
    dep_time is null as is_cancelled
from {{ source('raw', 'flights') }}