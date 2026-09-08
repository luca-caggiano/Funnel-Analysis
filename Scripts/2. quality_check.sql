create or replace table source.all_months as(
        select * from source.oct_2019
        union all
        select * from source.nov_2019
        union all
        select * from source.dec_2019
        union all
        select * from source.jan_2020
        union all
        select * from source.feb_2020);


-- 131 ROWS WITH NEGATIVE PRICE
select count(1)
from source.V_all_months
where price < 0;

-- 98% and 42% blanks for category code and brand, 0.02% for user_session
select round(
               (select count(1) from source.V_all_months where nullif(event_time::varchar, '') is null) /
               (select count(1) from source.V_all_months)::numeric * 100
           , 2) as event_time,
       round(
               (select count(1) from source.V_all_months where nullif(event_type, '') is null) /
               (select count(1) from source.V_all_months)::numeric * 100
           , 2) as event_type,
       round(
               (select count(1) from source.V_all_months where nullif(product_id::varchar, '') is null) /
               (select count(1) from source.V_all_months)::numeric * 100
           , 2) as product_id,
       round(
               (select count(1) from source.V_all_months where nullif(category_id::varchar, '') is null) /
               (select count(1) from source.V_all_months)::numeric * 100
           , 2) as category_id,
       round(
               (select count(1) from source.V_all_months where nullif(category_code, '') is null) /
               (select count(1) from source.V_all_months)::numeric * 100
           , 2) as category_code,
       round(
               (select count(1) from source.V_all_months where nullif(brand, '') is null) /
               (select count(1) from source.V_all_months)::numeric * 100
           , 2) as brand,
       round(
               (select count(1) from source.V_all_months where nullif(price::varchar, '') is null) /
               (select count(1) from source.V_all_months)::numeric * 100
           , 2) as price,
       round(
               (select count(1) from source.V_all_months where nullif(user_id::varchar, '') is null) /
               (select count(1) from source.V_all_months)::numeric * 100
           , 2) as user_id,
       round(
               (select count(1) from source.V_all_months where nullif(user_session, '') is null) /
               (select count(1) from source.V_all_months)::numeric * 100
           , 2) as user_session;

--CHECK EMPTY USER SESSIONS
select count(1)
from source.V_all_months
where user_session = '';


-- IDENTIFY DUPLICATES AND COMPUTE PERCENTAGE
select round(count(1) / (select count(1) from source.V_all_months)::numeric * 100,2) as duplicate_perc
from(
select *,
       row_number() over (partition by event_time, event_type, product_id, price, user_id, user_session order by event_time) as idx
from source.V_all_months)t
where idx > 1;


drop table source.all_months






