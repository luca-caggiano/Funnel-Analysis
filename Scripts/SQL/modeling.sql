create schema marts;


-- CALENDAR TABLE
select
    strftime(a.generate_series, '%Y/%-m/%d') as full_date,
    extract(year from a.generate_series)::int as year,
    extract(quarter from a.generate_series)::int as quarter,
    extract(month from a.generate_series)::int as month,
    extract(week from a.generate_series)::int as week,
    extract(isodow from a.generate_series)::int as day,
    strftime(a.generate_series, '%A') as day_name,
    strftime(a.generate_series, '%B') as month_name,
    case
        when extract(isodow from a.generate_series) > 5 then 1
        else 0
    end as is_weekend
from (
    select *
    from generate_series(
            '2019/10/01'::timestamp,
            '2020/02/01'::timestamp,
            interval '1 day'
         )
     )a;


-- CUSTOMER TABLE

