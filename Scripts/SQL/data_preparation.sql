create or replace table source.cleaned_data as
    select * exclude(instance)
    from(select -- Step 3: identifying and removing duplicates
            *,
            row_number() over(partition by event_time, event_type, product_id, user_id, price, user_session) as instance
        from (select -- Step 2: handling inconsistencies and type casting
                event_time::timestamp as event_time,
                trim(lower(event_type)) as event_type,
                product_id,
                category_id,
                coalesce(nullif(trim(lower(category_code)),''),'unknown') as category_code,
                coalesce(nullif(trim(lower(brand)), ''), 'unknown') as brand,
                round(price::numeric(10,2),2) as price,
                user_id,
                trim(lower(user_session)) as user_session
                from (select * from source.oct_2019 -- Step 1: appending all months and filtering
                      union all
                      select * from source.nov_2019
                      union all
                      select * from source.dec_2019
                      union all
                      select * from source.jan_2020
                      union all
                      select * from source.feb_2020) as all_months
                where
                    price >= 0
                    and trim(user_session) != ''
                    and user_session is not null
                ) as normalized
    ) as deduplicated
    where instance = 1;