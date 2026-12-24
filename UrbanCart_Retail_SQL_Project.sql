-- create the database for the urbancart sales project

create database if not exists urbancart_dw_practice;

use urbancart_dw_practice;

--  create the five raw tables to store data from each source system

drop table if exists raw_store_billing;
create table raw_store_billing (
    bill_id varchar(30) not null primary key,
    bill_date_text varchar(20) not null,
    store_id varchar(20) not null,
    customer_id varchar(30) null,
    product_id varchar(30) not null,
    quantity_sold int not null,
    unit_price_text varchar(30) not null,
    discount_text varchar(30) not null,
    bill_status varchar(20) not null
);

drop table if exists raw_website_orders;
create table raw_website_orders (
    row_id int auto_increment primary key,
    order_id varchar(30) not null,
    order_datetime varchar(30) not null,
    customer_id varchar(30) null,
    product_id varchar(30) not null,
    quantity_sold int not null,
    unit_price_paise bigint not null,
    discount_paise bigint not null,
    loaded_at datetime not null default current_timestamp
);

drop table if exists raw_mobile_app_sales;
create table raw_mobile_app_sales (
    order_id varchar(30) not null primary key,
    order_epoch bigint not null,
    customer_id varchar(30) null,
    customer_city varchar(50) null,
    product_id varchar(30) not null,
    quantity_sold int not null,
    unit_price decimal(12,2) not null,
    discount_percent varchar(10) null
);

drop table if exists raw_partner_marketplace;
create table raw_partner_marketplace (
    order_id varchar(30) not null primary key,
    order_date_text varchar(25) not null,
    customer_id varchar(30) null,
    product_id varchar(30) not null,
    quantity_text varchar(15) not null,
    unit_price_text varchar(25) not null,
    discount_text varchar(25) not null,
    order_status varchar(20) not null
);

drop table if exists raw_corporate_bulk_orders;
create table raw_corporate_bulk_orders (
    order_id varchar(30) not null primary key,
    order_date date not null,
    customer_id varchar(30) null,
    product_id varchar(30) not null,
    quantity_sold int not null,
    total_amount decimal(14,2) not null
);

use urbancart_dw_practice;




--  insert sample data into the five raw source tables

insert into raw_store_billing values
('POS-101','15-11-2026','  store-01 ','CUST-101','  prod-01 ',1,'₹54,999.00','₹2,000.00','COMPLETED'),
('POS-102','15-11-2026','STORE-02','CUST-102','PROD-03',2,'₹2,499.00','₹0.00','COMPLETED'),
('POS-103','15-11-2026','STORE-01','CUST-103','PROD-02',1,'₹18,500.00','₹500.00','CANCELLED');

insert into raw_website_orders
(order_id,order_datetime,customer_id,product_id,quantity_sold,unit_price_paise,discount_paise,loaded_at) values
('WEB-201','2026/11/15 09:15:00','cust-102','prod-02',1,1850000,150000,'2026-11-15 09:20:00'),
('WEB-201','2026/11/15 09:15:00','cust-102','prod-02',1,1850000,150000,'2026-11-15 09:25:00'),
('WEB-202','2026/11/15 14:40:00',null,'prod-04',2,129900,0,'2026-11-15 14:45:00');

insert into raw_mobile_app_sales values
('APP-301',1794735000,'CUST-103','bEnGaLuRu','PROD-05',1,4999.00,'10%'),
('APP-302',1794742200,'CUST-104','  mumbai ','PROD-04',3,1299.00,null);

insert into raw_partner_marketplace values
('MKT-401','Nov 15, 2026','CUST-104','PROD-03','2','2499.00','200.00','DELIVERED'),
('MKT-402','Nov 15, 2026','CUST-101','PROD-05','1','4999.00','0.00','RETURNED');

insert into raw_corporate_bulk_orders values
('B2B-501','2026-11-15','CUST-201','PROD-01',10,490000.00),
('B2B-502','2026-11-15','','PROD-02',5,85000.00);

select * from raw_store_billing;
select * from raw_website_orders;
select * from raw_mobile_app_sales;
select * from raw_partner_marketplace;
select * from raw_corporate_bulk_orders;


use urbancart_dw_practice;




-- create the dimension, staging, fact, and etl log tables

drop table if exists fact_sales_summary;
drop table if exists stg_enriched_orders;
drop table if exists stg_cleaned_orders;
drop table if exists dim_customers;
drop table if exists dim_products;
drop table if exists dim_stores;
drop table if exists etl_run_log;

create table dim_customers (
    customer_id varchar(30) not null primary key,
    customer_name varchar(100) not null,
    customer_email varchar(120) not null,
    customer_city varchar(50) not null,
    customer_segment varchar(30) not null
);

create table dim_products (
    product_id varchar(30) not null primary key,
    product_name varchar(120) not null,
    product_category varchar(50) not null,
    unit_cost decimal(12,2) not null
);

create table dim_stores (
    store_id varchar(20) not null primary key,
    store_name varchar(80) not null,
    sales_channel varchar(30) not null,
    store_city varchar(50) not null
);

create table stg_cleaned_orders (
    batch_id varchar(20) not null,
    source_system varchar(30) not null,
    order_id varchar(30) not null,
    order_date date not null,
    customer_id varchar(30) not null,
    product_id varchar(30) not null,
    store_id varchar(20) not null,
    quantity_sold int not null,
    unit_price decimal(12,2) not null,
    discount_amount decimal(12,2) not null,
    total_amount decimal(14,2) not null,
    order_status varchar(20) not null,
    primary key (batch_id, source_system, order_id)
);

create table stg_enriched_orders (
    batch_id varchar(20) not null,
    source_system varchar(30) not null,
    order_id varchar(30) not null,
    order_date date not null,
    customer_id varchar(30) not null,
    customer_name varchar(100) not null,
    customer_city varchar(50) not null,
    product_id varchar(30) not null,
    product_name varchar(120) not null,
    product_category varchar(50) not null,
    store_id varchar(20) not null,
    store_name varchar(80) not null,
    sales_channel varchar(30) not null,
    quantity_sold int not null,
    unit_price decimal(12,2) not null,
    discount_amount decimal(12,2) not null,
    total_amount decimal(14,2) not null,
    unit_cost decimal(12,2) not null,
    total_cost decimal(14,2) not null,
    profit_amount decimal(14,2) not null,
    order_status varchar(20) not null,
    primary key (batch_id, source_system, order_id)
);

create table fact_sales_summary (
    sales_id bigint auto_increment not null primary key,
    source_system varchar(30) not null,
    order_id varchar(30) not null,
    order_date date not null,
    customer_id varchar(30) not null,
    customer_name varchar(100) not null,
    customer_city varchar(50) not null,
    product_id varchar(30) not null,
    product_name varchar(120) not null,
    product_category varchar(50) not null,
    store_id varchar(20) not null,
    store_name varchar(80) not null,
    sales_channel varchar(30) not null,
    quantity_sold int not null,
    unit_price decimal(12,2) not null,
    discount_amount decimal(12,2) not null,
    total_amount decimal(14,2) not null,
    total_cost decimal(14,2) not null,
    profit_amount decimal(14,2) not null,
    order_status varchar(20) not null,
    batch_id varchar(20) not null,
    loaded_at datetime not null default current_timestamp on update current_timestamp,
    constraint uq_source_order unique (source_system, order_id),
    constraint fk_sales_customer foreign key (customer_id) references dim_customers(customer_id),
    constraint fk_sales_product foreign key (product_id) references dim_products(product_id),
    constraint fk_sales_store foreign key (store_id) references dim_stores(store_id)
);

create table etl_run_log (
    log_id bigint auto_increment not null primary key,
    batch_id varchar(20) not null,
    procedure_name varchar(80) not null,
    step_description varchar(120) not null,
    rows_processed int not null default 0,
    run_status varchar(20) not null,
    started_at datetime not null default current_timestamp,
    finished_at datetime null,
    error_message text null
);





-- insert reference data into the customer, product, and store dimensions

insert into dim_customers values
('UNKNOWN','Unknown Customer','unregistered@urbancart.in','Not Provided','Guest'),
('CUST-101','Aarav Sharma','aarav.sharma@email.com','Bengaluru','Premium'),
('CUST-102','Meera Nair','meera.nair@email.com','Mumbai','Regular'),
('CUST-103','Rohan Verma','rohan.verma@email.com','Bengaluru','Regular'),
('CUST-104','Ananya Iyer','ananya.iyer@email.com','Chennai','Premium'),
('CUST-201','Vertex IT Solutions','procurement@vertexit.in','Hyderabad','Corporate');

insert into dim_products values
('UNKNOWN','Unmapped Catalog Product','General',0.00),
('PROD-01','AeroBook 14 Laptop','Laptops',41000.00),
('PROD-02','UltraView 27" Monitor','Monitors',13000.00),
('PROD-03','MechType Wireless Keyboard','Accessories',1500.00),
('PROD-04','SwiftClick Ergonomic Mouse','Accessories',700.00),
('PROD-05','SoundWave ANC Headphones','Audio',3200.00);

insert into dim_stores values
('UNKNOWN','Unassigned Store','Other','National'),
('STORE-01','Bengaluru Indiranagar Store','In-Store POS','Bengaluru'),
('STORE-02','Mumbai Bandra Store','In-Store POS','Mumbai'),
('WEB-01','UrbanCart Online Store','Website','National'),
('APP-01','UrbanCart Mobile App','Mobile App','National'),
('MKT-01','Partner Marketplace Portal','Marketplace','National'),
('B2B-01','Corporate Bulk Sales Desk','B2B Direct','National');

select * from dim_customers;
select * from dim_products;
select * from dim_stores;




-- create the procedure to clean store pos data



delimiter //

drop procedure if exists sp_clean_store_billing//

create procedure sp_clean_store_billing(in p_batch_id varchar(20))
begin
    delete from stg_cleaned_orders
    where batch_id = p_batch_id
    and source_system = 'STORE_POS';

    insert into stg_cleaned_orders (
        batch_id, source_system, order_id, order_date, customer_id, product_id,
        store_id, quantity_sold, unit_price, discount_amount, total_amount, order_status
    )
    select
        p_batch_id,
        'STORE_POS',
        upper(trim(bill_id)),
        str_to_date(trim(bill_date_text), '%d-%m-%Y'),
        coalesce(nullif(upper(trim(customer_id)), ''), 'UNKNOWN'),
        upper(trim(product_id)),
        upper(trim(store_id)),
        quantity_sold,
        cast(replace(replace(unit_price_text, '₹', ''), ',', '') as decimal(12,2)),
        cast(replace(replace(discount_text, '₹', ''), ',', '') as decimal(12,2)),
        (quantity_sold * cast(replace(replace(unit_price_text, '₹', ''), ',', '') as decimal(12,2)))
        - cast(replace(replace(discount_text, '₹', ''), ',', '') as decimal(12,2)),
        upper(trim(bill_status))
    from raw_store_billing
    where upper(trim(bill_status)) <> 'CANCELLED';
end//

delimiter ;



-- create the procedure to clean website orders and remove duplicates

delimiter //

drop procedure if exists sp_clean_website_orders//

create procedure sp_clean_website_orders(in p_batch_id varchar(20))
begin
    delete from stg_cleaned_orders
    where batch_id = p_batch_id
    and source_system = 'WEBSITE';

    insert into stg_cleaned_orders (
        batch_id, source_system, order_id, order_date, customer_id, product_id,
        store_id, quantity_sold, unit_price, discount_amount, total_amount, order_status
    )
    with deduplicated_web as (
        select
            order_id,
            order_datetime,
            customer_id,
            product_id,
            quantity_sold,
            unit_price_paise,
            discount_paise,
            row_number() over (
                partition by upper(trim(order_id))
                order by loaded_at desc, row_id desc
            ) as row_num
        from raw_website_orders
    )
    select
        p_batch_id,
        'WEBSITE',
        upper(trim(order_id)),
        date(str_to_date(trim(order_datetime), '%Y/%m/%d %H:%i:%s')),
        coalesce(nullif(upper(trim(customer_id)), ''), 'UNKNOWN'),
        upper(trim(product_id)),
        'WEB-01',
        quantity_sold,
        round(unit_price_paise / 100.0, 2),
        round(discount_paise / 100.0, 2),
        round((quantity_sold * unit_price_paise - discount_paise) / 100.0, 2),
        'COMPLETED'
    from deduplicated_web
    where row_num = 1;
end//

delimiter ;




-- create the procedure to clean mobile app sales


delimiter //

drop procedure if exists sp_clean_mobile_app_sales//

create procedure sp_clean_mobile_app_sales(in p_batch_id varchar(20))
begin
    delete from stg_cleaned_orders
    where batch_id = p_batch_id
    and source_system = 'MOBILE_APP';

    insert into stg_cleaned_orders (
        batch_id, source_system, order_id, order_date, customer_id, product_id,
        store_id, quantity_sold, unit_price, discount_amount, total_amount, order_status
    )
    select
        p_batch_id,
        'MOBILE_APP',
        upper(trim(order_id)),
        date(from_unixtime(order_epoch)),
        coalesce(nullif(upper(trim(customer_id)), ''), 'UNKNOWN'),
        upper(trim(product_id)),
        'APP-01',
        quantity_sold,
        unit_price,
        round((quantity_sold * unit_price) * (coalesce(cast(replace(discount_percent, '%', '') as decimal(5,2)), 0) / 100), 2),
        round((quantity_sold * unit_price) * (1 - coalesce(cast(replace(discount_percent, '%', '') as decimal(5,2)), 0) / 100), 2),
        'COMPLETED'
    from raw_mobile_app_sales;
end//

delimiter ;




-- create the procedure to clean marketplace orders and handle returns

delimiter //

drop procedure if exists sp_clean_partner_marketplace//

create procedure sp_clean_partner_marketplace(in p_batch_id varchar(20))
begin
    delete from stg_cleaned_orders
    where batch_id = p_batch_id
    and source_system = 'MARKETPLACE';

    insert into stg_cleaned_orders (
        batch_id, source_system, order_id, order_date, customer_id, product_id,
        store_id, quantity_sold, unit_price, discount_amount, total_amount, order_status
    )
    select
        p_batch_id,
        'MARKETPLACE',
        upper(trim(order_id)),
        str_to_date(trim(order_date_text), '%b %d, %Y'),
        coalesce(nullif(upper(trim(customer_id)), ''), 'UNKNOWN'),
        upper(trim(product_id)),
        'MKT-01',
        case when upper(trim(order_status)) = 'RETURNED'
            then -abs(cast(trim(quantity_text) as signed))
            else cast(trim(quantity_text) as signed)
        end,
        cast(trim(unit_price_text) as decimal(12,2)),
        cast(trim(discount_text) as decimal(12,2)),
        case when upper(trim(order_status)) = 'RETURNED'
            then -abs((cast(trim(quantity_text) as signed) * cast(trim(unit_price_text) as decimal(12,2)))
            - cast(trim(discount_text) as decimal(12,2)))
            else (cast(trim(quantity_text) as signed) * cast(trim(unit_price_text) as decimal(12,2)))
            - cast(trim(discount_text) as decimal(12,2))
        end,
        upper(trim(order_status))
    from raw_partner_marketplace;
end//

delimiter ;



-- create the procedure to clean corporate b2b orders

delimiter //


drop procedure if exists sp_clean_corporate_orders//

create procedure sp_clean_corporate_orders(in p_batch_id varchar(20))
begin
    delete from stg_cleaned_orders
    where batch_id = p_batch_id
    and source_system = 'CORPORATE_B2B';

    insert into stg_cleaned_orders (
        batch_id, source_system, order_id, order_date, customer_id, product_id,
        store_id, quantity_sold, unit_price, discount_amount, total_amount, order_status
    )
    select
        p_batch_id,
        'CORPORATE_B2B',
        upper(trim(order_id)),
        order_date,
        coalesce(nullif(upper(trim(customer_id)), ''), 'UNKNOWN'),
        upper(trim(product_id)),
        'B2B-01',
        quantity_sold,
        round(total_amount / quantity_sold, 2),
        0,
        total_amount,
        'COMPLETED'
    from raw_corporate_bulk_orders;
end//

delimiter ;




-- combine the cleaned sources and add customer, product, and store details

delimiter //

drop procedure if exists sp_combine_and_enrich_orders//

create procedure sp_combine_and_enrich_orders(in p_batch_id varchar(20))
begin
    delete from stg_enriched_orders
    where batch_id = p_batch_id;

    insert into stg_enriched_orders (
        batch_id, source_system, order_id, order_date,
        customer_id, customer_name, customer_city,
        product_id, product_name, product_category,
        store_id, store_name, sales_channel,
        quantity_sold, unit_price, discount_amount, total_amount,
        unit_cost, total_cost, profit_amount, order_status
    )
    with all_cleaned_sources as (
        select * from stg_cleaned_orders where batch_id = p_batch_id and source_system = 'STORE_POS'
        union all
        select * from stg_cleaned_orders where batch_id = p_batch_id and source_system = 'WEBSITE'
        union all
        select * from stg_cleaned_orders where batch_id = p_batch_id and source_system = 'MOBILE_APP'
        union all
        select * from stg_cleaned_orders where batch_id = p_batch_id and source_system = 'MARKETPLACE'
        union all
        select * from stg_cleaned_orders where batch_id = p_batch_id and source_system = 'CORPORATE_B2B'
    )
    select
        o.batch_id,
        o.source_system,
        o.order_id,
        o.order_date,
        coalesce(c.customer_id, 'UNKNOWN'),
        coalesce(c.customer_name, 'Unknown Customer'),
        coalesce(c.customer_city, 'Not Provided'),
        coalesce(p.product_id, 'UNKNOWN'),
        coalesce(p.product_name, 'Unmapped Catalog Product'),
        coalesce(p.product_category, 'General'),
        coalesce(s.store_id, 'UNKNOWN'),
        coalesce(s.store_name, 'Unassigned Store'),
        coalesce(s.sales_channel, 'Other'),
        o.quantity_sold,
        o.unit_price,
        o.discount_amount,
        o.total_amount,
        coalesce(p.unit_cost, 0.00),
        round(o.quantity_sold * coalesce(p.unit_cost, 0.00), 2),
        round(o.total_amount - (o.quantity_sold * coalesce(p.unit_cost, 0.00)), 2),
        o.order_status
    from all_cleaned_sources o
    left join dim_customers c on o.customer_id = c.customer_id
    left join dim_products p on o.product_id = p.product_id
    left join dim_stores s on o.store_id = s.store_id;
end//

delimiter ;



-- create the procedure to load enriched data into the final fact table

delimiter //

drop procedure if exists sp_load_fact_sales//

create procedure sp_load_fact_sales(
    in p_batch_id varchar(20),
    out p_rows_processed int
)
begin
    insert into fact_sales_summary (
        source_system, order_id, order_date,
        customer_id, customer_name, customer_city,
        product_id, product_name, product_category,
        store_id, store_name, sales_channel,
        quantity_sold, unit_price, discount_amount, total_amount,
        total_cost, profit_amount, order_status, batch_id
    )
    select
        source_system, order_id, order_date,
        customer_id, customer_name, customer_city,
        product_id, product_name, product_category,
        store_id, store_name, sales_channel,
        quantity_sold, unit_price, discount_amount, total_amount,
        total_cost, profit_amount, order_status, batch_id
    from stg_enriched_orders
    where batch_id = p_batch_id
    on duplicate key update
        order_date = values(order_date),
        customer_id = values(customer_id),
        customer_name = values(customer_name),
        customer_city = values(customer_city),
        product_id = values(product_id),
        product_name = values(product_name),
        product_category = values(product_category),
        store_id = values(store_id),
        store_name = values(store_name),
        sales_channel = values(sales_channel),
        quantity_sold = values(quantity_sold),
        unit_price = values(unit_price),
        discount_amount = values(discount_amount),
        total_amount = values(total_amount),
        total_cost = values(total_cost),
        profit_amount = values(profit_amount),
        order_status = values(order_status),
        batch_id = values(batch_id);

    set p_rows_processed = row_count();
end//

delimiter ;



-- create the master procedure to run the full pipeline and record its status


delimiter //

drop procedure if exists sp_run_full_sales_pipeline//

create procedure sp_run_full_sales_pipeline(in p_batch_id varchar(20))
begin
    declare v_log_id bigint default 0;
    declare v_rows_processed int default 0;
    declare v_error_text text;

    declare exit handler for sqlexception
    begin
        get diagnostics condition 1 v_error_text = message_text;
        rollback;

        if v_log_id > 0 then
            update etl_run_log
            set run_status = 'FAILED',
                finished_at = current_timestamp,
                error_message = v_error_text
            where log_id = v_log_id;
        end if;

        resignal;
    end;

    insert into etl_run_log (batch_id, procedure_name, step_description, run_status)
    values (p_batch_id, 'sp_run_full_sales_pipeline', 'End-to-End 5-Source Sales Consolidation', 'RUNNING');

    set v_log_id = last_insert_id();

    start transaction;

        call sp_clean_store_billing(p_batch_id);
        call sp_clean_website_orders(p_batch_id);
        call sp_clean_mobile_app_sales(p_batch_id);
        call sp_clean_partner_marketplace(p_batch_id);
        call sp_clean_corporate_orders(p_batch_id);

        call sp_combine_and_enrich_orders(p_batch_id);

        call sp_load_fact_sales(p_batch_id, v_rows_processed);

    commit;

    update etl_run_log
    set run_status = 'SUCCESS',
        rows_processed = v_rows_processed,
        finished_at = current_timestamp
    where log_id = v_log_id;
end//

delimiter ;



-- run the complete sales pipeline

-- run the complete sales pipeline for the first time

call sp_run_full_sales_pipeline('BATCH-2026-11-15');



-- view the records loaded into the final fact table

select * from fact_sales_summary;


-- view the pipeline execution log

select * from etl_run_log;




-- check the batch status, processed rows, execution time, and errors


select batch_id, run_status, rows_processed, started_at, finished_at, error_message
from etl_run_log;




--  summarize revenue, cost, and profit for each source system


select
    source_system,
    count(*) as total_orders,
    sum(total_amount) as total_revenue,
    sum(total_cost) as total_cost,
    sum(profit_amount) as total_profit
from fact_sales_summary
group by source_system;




-- run the same batch again to test duplicate protection

call sp_run_full_sales_pipeline('BATCH-2026-11-15');




-- check the fact table record count after the second run

select count(*) from fact_sales_summary;




--  check the execution log after the second run

select batch_id, run_status, rows_processed
from etl_run_log;




-- check the total number of records in the fact table


select count(*) as total_records
from fact_sales_summary;




-- summarize orders, units, revenue, cost, and profit by sales channel

select
    sales_channel,
    count(*) as total_orders,
    sum(quantity_sold) as net_units_sold,
    sum(total_amount) as net_revenue_inr,
    sum(total_cost) as total_cost_inr,
    sum(profit_amount) as net_profit_inr
from fact_sales_summary
group by sales_channel
order by net_revenue_inr desc;





--  check whether the fact table contains duplicate orders

select
    source_system,
    order_id,
    count(*) as duplicate_count
from fact_sales_summary
group by source_system, order_id
having count(*) > 1;




-- check whether any customer ids are missing


select *
from fact_sales_summary
where customer_id is null
or trim(customer_id) = '';





--  check whether any records have zero quantity

select *
from fact_sales_summary
where quantity_sold = 0;





--  check returned transactions with negative quantities and amounts

select source_system, order_id, quantity_sold, total_amount, order_status
from fact_sales_summary
where total_amount < 0;




--  verify that profit equals revenue minus cost

select *
from fact_sales_summary
where profit_amount <> total_amount - total_cost;




-- check that all five source systems are present in the fact table


select source_system, count(*) as total_records
from fact_sales_summary
group by source_system
order by source_system;


select count(*) as total_records
from fact_sales_summary;




-- review the latest pipeline execution log


select *
from etl_run_log
order by log_id desc;



select count(*) as total_records
from fact_sales_summary;
