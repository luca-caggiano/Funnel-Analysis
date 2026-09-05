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

select 
    user_id,
    min(event_time) as first_seen_date,
    strftime(min(event_time), '%Y-%m') as acquisition_cohort,
    min(event_time) filter (where event_type = 'purchase') as first_purchase_date,
    strftime(min(case when event_type = 'purchase' then event_time end), '%Y-%m') as purchase_cohort,
    count(*) filter (where event_type = 'purchase') as lifetime_purchases,
    coalesce(sum(price) filter (where event_type = 'purchase'),0) as lifetime_revenue
from source.cleaned_data
group by user_id;


-- PRODUCT TABLE
select
    product_id,
    category_id,
    category_code,
    category,
    sub_category,
    item_type,
    brand,
    lowest_price,
    highest_price,
    price as last_price
from(
    select
        product_id,
        category_id,
        category_code,
        split_part(category_code, '.', 1) as category,
        nullif(split_part(category_code, '.', 2), '') as sub_category,
        nullif(split_part(category_code, '.', 3), '') as item_type,
        brand,
        price,
        min(price)  over(partition by product_id) as lowest_price,
        max(price) over(partition by product_id) as highest_price,
        row_number() over(partition by product_id order by event_time desc) as rnk
    from source.cleaned_data
    where user_id % 1000 = 4)t
where rnk = 1


