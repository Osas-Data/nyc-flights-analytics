select *
from (
    select
        (select count(*) from {{ source('raw', 'flights') }}) as raw_rows,
        (select count(*) from {{ ref('fct_flights') }}) as fact_rows
)
where raw_rows != fact_rows