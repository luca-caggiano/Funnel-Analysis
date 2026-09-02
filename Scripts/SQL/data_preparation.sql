create materialized view source.cleaned_data as
    with cleaned as(
        select
            event_time,
            event_type,
            product_id,
            category_id,
            category_code,
            brand,
            price,
            user_id,
            user_session
        from(
            select
                *,
                row_number() over (partition by event_time, event_type, product_id, price, user_id, user_session order by event_time) as instance
                -- detect duplicates
            from(
                select * from oct_2019 where price >= 0 and user_session != ''
                union all
                select * from nov_2019 where price >= 0 and user_session != ''
                union all
                select * from dec_2019 where price >= 0 and user_session != ''
                union all
                select * from jan_2020 where price >= 0 and user_session != ''
                union all
                select * from feb_2020 where price >= 0 and user_session != '') as all_months
            ) as duplicates
        where price >= 0 and
              user_session != '' and
              instance = 1)

    select
        event_time,
        trim(lower(event_type)) as event_type,
        product_id,
        category_id,
        coalesce(nullif(trim(lower(category_code)), ''), 'unknown') as category_code,
        coalesce(nullif(trim(lower(brand)),''),'unknown') as brand,
        price::numeric(10,2) as price,
        user_id,
        trim(lower(user_session)) as user_session
    from cleaned;

-- ADDING INDEXES
create index idx_cleaned_session on source.cleaned_data(user_session);
create index idx_cleaned_user on source.cleaned_data(user_id);
create index idx_cleaned_event_time on source.cleaned_data(event_time);
create index idx_cleaned_product on source.cleaned_data(product_id);

