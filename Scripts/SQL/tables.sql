create schema source;

create table source.oct_2019(
    event_time     TIMESTAMP, 
    event_type     VARCHAR,     
    product_id     BIGINT,    
    category_id    BIGINT,
    category_code  VARCHAR,    
    brand          VARCHAR,    
    price          REAL,     
    user_id        BIGINT,     
    user_session  VARCHAR
);

create table source.nov_2019(
    event_time     TIMESTAMP, 
    event_type     VARCHAR,     
    product_id     BIGINT,    
    category_id    BIGINT,
    category_code  VARCHAR,    
    brand          VARCHAR,    
    price          REAL,     
    user_id        BIGINT,     
    user_session  VARCHAR
);

create table source.dec_2019(
    event_time     TIMESTAMP, 
    event_type     VARCHAR,     
    product_id     BIGINT,    
    category_id    BIGINT,
    category_code  VARCHAR,    
    brand          VARCHAR,    
    price          REAL,     
    user_id        BIGINT,     
    user_session  VARCHAR
);

create table source.jan_2020(
    event_time     TIMESTAMP, 
    event_type     VARCHAR,     
    product_id     BIGINT,    
    category_id    BIGINT,
    category_code  VARCHAR,    
    brand          VARCHAR,    
    price          REAL,     
    user_id        BIGINT,     
    user_session  VARCHAR
);

create table source.feb_2020(
    event_time     TIMESTAMP, 
    event_type     VARCHAR,     
    product_id     BIGINT,    
    category_id    BIGINT,
    category_code  VARCHAR,    
    brand          VARCHAR,    
    price          REAL,     
    user_id        BIGINT,     
    user_session  VARCHAR
);
