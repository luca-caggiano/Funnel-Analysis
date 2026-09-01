create schema if not exists source;

create table source.Oct_2019(
    event_time     TIMESTAMP, 
    event_type     VARCHAR,     
    product_id     INT,    
    category_id    INT,
    category_code  VARCHAR,    
    brand          VARCHAR,    
    price          REAL,     
    user_id        INT,     
    user_session  VARCHAR
);

create table source.Nov_2019(
    event_time     TIMESTAMP, 
    event_type     VARCHAR,     
    product_id     INT,    
    category_id    INT,
    category_code  VARCHAR,    
    brand          VARCHAR,    
    price          REAL,     
    user_id        INT,     
    user_session  VARCHAR
);

create table source.Dec_2019(
    event_time     TIMESTAMP, 
    event_type     VARCHAR,     
    product_id     INT,    
    category_id    INT,
    category_code  VARCHAR,    
    brand          VARCHAR,    
    price          REAL,     
    user_id        INT,     
    user_session  VARCHAR
);

create table source.Jan_2020(
    event_time     TIMESTAMP, 
    event_type     VARCHAR,     
    product_id     INT,    
    category_id    INT,
    category_code  VARCHAR,    
    brand          VARCHAR,    
    price          REAL,     
    user_id        INT,     
    user_session  VARCHAR
);

create table source.Feb_2020(
    event_time     TIMESTAMP, 
    event_type     VARCHAR,     
    product_id     INT,    
    category_id    INT,
    category_code  VARCHAR,    
    brand          VARCHAR,    
    price          REAL,     
    user_id        INT,     
    user_session  VARCHAR
);