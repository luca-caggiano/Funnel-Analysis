create schema if not exists marts;


-- CALENDAR
create or replace table marts.dim_date as
    select
        strftime(a.generate_series, '%Y/%m/%d') as date,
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


-- CUSTOMER
create or replace table marts.dim_customers as
    select
        user_id,
        min(strftime(event_time, '%Y/%m/%d')) as first_seen_date,
        strftime(min(event_time), '%Y%m') as acquisition_cohort,
        min(strftime(event_time, '%Y/%m/%d')) filter (where event_type = 'purchase') as first_purchase_date,
        strftime(min(case when event_type = 'purchase' then event_time end), '%Y-%m') as purchase_cohort,
        count(distinct user_session) as total_sessions,
        count(*) filter (where event_type = 'view') as total_views,
        count(*) filter (where event_type = 'cart') as total_carts,
        count(*) filter (where event_type = 'purchase') as total_purchases,
        coalesce(sum(price) filter (where event_type = 'purchase'),0) as total_revenue
    from source.cleaned_data
    group by user_id;


-- PRODUCTS
create or replace table marts.dim_products as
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
        from source.cleaned_data)t
    where rnk = 1;

--- FACT SESSION
create or replace table marts.sessions as
    select
        user_session,
        min(user_id) as user_id,
        min(event_time) as session_start,
        max(event_time) as session_end,
        max(event_time) - min(event_time) as duration,
        extract(hour from min(event_time)) as start_hour,
        extract(second from max(event_time) - min(event_time)) +
            extract(minute from max(event_time) - min(event_time))*60 +
            extract(hour from max(event_time) - min(event_time))*60 +
            extract(day from max(event_time) - min(event_time))*86400 as duration_seconds,
        max(case when event_type = 'view' then 1 else 0 end) as has_view,
        max(case when event_type = 'cart' then 1 else 0 end) as has_cart,
        max(case when event_type = 'purchase' then 1 else 0 end) as has_purchase,
        count(event_type) as total_events,
        count(distinct product_id) filter(where event_type = 'view') as total_products_viewed,
        count(distinct product_id) filter(where event_type = 'purchase') as total_products_purchased,
        coalesce(sum(price) filter(where event_type = 'purchase'), 0) as session_revenue,
        strftime(min(event_time), '%Y-%m-%d') as start_date,
        strftime(max(event_time), '%Y-%m-%d') as end_date,
    from source.cleaned_data
    group by 1;


--FACT PRODUCT DAILY
create or replace table marts.products_daily as
    select
        product_id,
        strftime(date_trunc('day', event_time), '%Y-%m-%d') as date,
        count(*) filter(where event_type = 'view') as views_count,
        count(*) filter(where event_type = 'cart') as carts_count,
        count(*) filter(where event_type = 'purchase') as purchase_count,
        coalesce(sum(price) filter(where event_type = 'purchase'),0) as total_revenue,
        count(distinct user_session) as interacting_sessions,
        count(distinct user_id) as interacting_users
    from source.cleaned_data
    group by 1, date_trunc('day', event_time);


-- DEFINE KEYS
alter table marts.dim_date
    add primary key(date);

alter table marts.dim_customers
    add primary key(user_id);

alter table marts.dim_products
    add primary key(product_id);

alter table marts.sessions
    add primary key(user_session);
