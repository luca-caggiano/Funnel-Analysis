create schema marts;
set search_path  to marts;

-- CALENDAR TABLE
select
    to_char(a.generate_series, 'YYYY-MM-DD')::date as full_date,
    extract(year from a.generate_series)::int as year,
    extract(quarter from a.generate_series)::int as quarter,
    extract(month from a.generate_series)::int as month,
    extract(week from a.generate_series)::int as week,
    extract(isodow from a.generate_series)::int as day,
    to_char(a.generate_series, 'Day') as day_name,
    to_char(a.generate_series, 'Month') as month_name,
    case
        when extract(isodow from a.generate_series) > 5 then 1
        else 0
    end as is_weekend
from (
    select *
    from generate_series(
            '2019-10-01'::timestamp,
            '2020-02-01',
            '1 day'
         )
     )a;

