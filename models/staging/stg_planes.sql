select tailnum as tail_number, cast(year as integer) as year_built, manufacturer, model, seats
from {{ source('raw', 'planes') }}