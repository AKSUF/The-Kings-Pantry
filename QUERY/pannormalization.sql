alter table brand rename to dim_brand;
alter table vendors rename to dim_vendors;
alter table customers rename to dim_customers;
alter table products rename to dim_products;

alter table sales_channel_dim rename dim_sales_channel;
alter table customer_type_dim rename dim_customer_type;
ALTER TABLE category_distribution RENAME TO ref_category_distribution;
ALTER TABLE discount_behavior RENAME TO ref_discount_behavior;
ALTER TABLE tax_category RENAME TO ref_tax_category;

alter table sales_order rename to fact_sales_order;
alter table sales_order_detail rename to fact_sales_order_detail;
drop table dim_categorytax_1;
drop table dim_categorytax_2;

create table dim_categorytax_1 (
categorytax1_id int primary key auto_increment,
item_taxonomy_1 varchar(100)
);

insert into dim_categorytax_1(item_taxonomy_1)
select distinct item_taxonomy_1 from dim_products;

create table dim_categorytax_2 (
categorytax2_id int primary key auto_increment,
item_taxonomy_2 varchar(100)
);

insert into dim_categorytax_2(item_taxonomy_2)
select distinct item_taxonomy_2 from dim_products;

select * from ref_category_distribution;
select * from dim_categorytax_1;
select * from dim_categorytax_2;

show tables;
create table dim_category(
category_id int primary key,
item_taxonimy_1 varchar(100),
item_taxonomy_2 varchar(100),
catgory_level int, 
parent_category_id int
);

insert into dim_category(category_name,item_taxonomy_1,item_taxonomy_2)
select distinct 
item_taxonomy_1, 
item_taxonomy_2 
from products 
where item_taxonomy_1 is not null 
order by item_taxonomy_1 ,item_taxonomy_2;

alter table ref_category_distribution 
add column cate_id int;

UPDATE ref_category_distribution rd
JOIN dim_categorytax_1 tx 
  ON TRIM(LOWER(rd.category)) = TRIM(LOWER(tx.item_taxonomy_1))
SET rd.cate_id = tx.categorytax1_id;


alter table ref_category_distribution
drop column cate_id;

select * from dim_products;

alter table dim_products
add column item_taxonomy1_id int;
alter table dim_products
add column item_taxonomy2_id int;


update dim_products dp
join dim_categorytax_2 dc 
on trim(lower(dp.item_taxonomy_1)) = trim(lower(dc.item_taxonomy_2))
set dp.item_taxonomy2_id = dc.categorytax2_id;

update dim_products dp
join dim_categorytax_2 dc 
on trim(lower(dp.item_taxonomy_2)) = trim(lower(dc.item_taxonomy_2))
set dp.item_taxonomy2_id = dc.categorytax2_id;

show tables;

alter table dim_products
drop column item_taxcat1_id;

alter table dim_products
drop column item_taxcat2_id;

create table dim_geography(
geography_id int primary key auto_increment,
realm varchar(100),
holdfast_name varchar(100),
manor_or_quarter varchar(100),
town_or_keep varchar(100),
region_level varchar(50),
is_active tinyint default 1,
created_date timestamp default current_timestamp
);

insert into dim_geography(realm,holdfast_name,manor_or_quarter,town_or_keep)
select distinct
realm,
holdfast_name,
manor_or_quarter,
town_or_keep
from dim_customers
where realm is not null;

select * from dim_geography;
select * from dim_customers;
alter table dim_geography
drop column is_active;

show tables;

select * from dim_brand;
select * from dim_categorytax_1;
select * from dim_categorytax_2;
select * from dim_customers;
select * from dim_geography;
select * from dim_products;
select * from dim_sales_channel;
select * from dim_vendors;
select * from fact_sales_order_detail;
select * from fact_sales_order;
select * from ref_category_distribution;
select * from ref_discount_behavior;
select * from ref_tax_category;

ALTER TABLE dim_products
ADD CONSTRAINT fk_products_brand
FOREIGN KEY (brand_id) REFERENCES dim_brand(brand_id);

ALTER TABLE fact_sales_order_detail 
ADD CONSTRAINT fk_products_detail 
FOREIGN KEY (product_id) REFERENCES dim_products(product_id);

DELETE FROM dim_customers 
WHERE customer_id = 9002 
LIMIT 1;

SET FOREIGN_KEY_CHECKS = 0;
SET FOREIGN_KEY_CHECKS = 1;
ALTER TABLE dim_customers ADD PRIMARY KEY (customer_id);

DELETE FROM dim_customers
WHERE customer_id IN (
  SELECT customer_id
  FROM (
    SELECT customer_id,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY customer_id) AS rn
    FROM dim_customers
  ) t
  WHERE rn > 1
);

ALTER TABLE fact_sales_order
ADD CONSTRAINT fk_salesdetail_customer
FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id);


SELECT DISTINCT f.customer_id
FROM fact_sales_order_detail f
LEFT JOIN dim_customers d ON f.customer_id = d.customer_id
WHERE d.customer_id IS NULL;

SELECT DISTINCT f.customer_id
FROM fact_sales_order f
LEFT JOIN dim_customers d ON f.customer_id = d.customer_id
WHERE d.customer_id IS NULL;

INSERT INTO dim_customers (customer_id)
SELECT DISTINCT f.customer_id
FROM fact_sales_order f
LEFT JOIN dim_customers d ON f.customer_id = d.customer_id
WHERE d.customer_id IS NULL;

select * from dim_customers;
select * from dim_geography;
alter table dim_customers
add column geo_id int;

UPDATE dim_customers dc
JOIN dim_geography dg
  ON TRIM(LOWER(dg.realm)) = TRIM(LOWER(dc.realm))
 AND TRIM(LOWER(dg.holdfast_name)) = TRIM(LOWER(dc.holdfast_name))
 AND TRIM(LOWER(dg.manor_or_quarter)) = TRIM(LOWER(dc.manor_or_quarter))
 AND TRIM(LOWER(dg.town_or_keep)) = TRIM(LOWER(dc.town_or_keep))
SET dc.geo_id = dg.geography_id;

ALTER TABLE fact_sales_order
ADD CONSTRAINT fk_salesdetail_customer
FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id);

alter table dim_products
add constraint fk_categorytax1_products
foreign key(item_taxonomy1_id) references dim_categorytax_1(categorytax1_id);

alter table dim_products
add constraint fk_categorytax2_products
foreign key(item_taxonomy2_id) references dim_categorytax_2(categorytax2_id);

select * from dim_products;
select * from dim_categorytax_1;
select * from dim_categorytax_2;

select * from fact_sales_order_detail;
select * from fact_sales_order;

ALTER TABLE fact_sales_order
MODIFY COLUMN sales_order_id VARCHAR(20) NOT NULL;


ALTER TABLE fact_sales_order_detail 
MODIFY COLUMN sales_order_id VARCHAR(20) NOT NULL;


alter table fact_sales_order_detail
add constraint fk_sales_order_detail 
foreign key(sales_order_id) references fact_sales_order(sales_order_id);

ALTER TABLE fact_sales_order
ADD PRIMARY KEY (sales_order_id);

show tables;

alter table ref_category_distribution
add constraint fk_category_distribution
foreign key(cate_id) references dim_categorytax_1(categorytax1_id);

alter table fact_sales_order 
add constraint fk_sales_channel_behave
foreign key(sales_channel) references ref_discount_behavior(channel);

select * from ref_discount_behavior;
select * from fact_sales_order;
select * from ref_tax_category ;
select * from fact_sales_order_detail ;
select * from dim_customers;
select * from dim_vendors;
select * from dim_categorytax_1;
select * from dim_categorytax_2;


ALTER TABLE fact_sales_order_detail
ADD CONSTRAINT fk_sales_detail_discount
FOREIGN KEY (discount_behavior_id) REFERENCES ref_discount_behavior(discount_behavior_id);

ALTER TABLE ref_discount_behavior
ADD PRIMARY KEY (channel);
ALTER TABLE ref_discount_behavior
MODIFY COLUMN channel VARCHAR(100) NOT NULL;

ALTER TABLE ref_discount_behavior
ADD PRIMARY KEY (channel);

ALTER TABLE dim_sales_business_channel
MODIFY COLUMN sales_channel VARCHAR(50) NOT NULL;

ALTER TABLE fact_sales_order
MODIFY COLUMN sales_channel VARCHAR(50) NOT NULL;

drop table dim_sales_business_channel;

alter table dim_sales_business_channel rename dim_sales_customer_type ;
CREATE TABLE dim_sales_business_channel (
    channel_name     VARCHAR(100) PRIMARY KEY ,
    type             VARCHAR(50) NOT NULL,
    definition       VARCHAR(255),
    approx_pct       DECIMAL(5,2),
    notes            VARCHAR(255)
);
INSERT INTO dim_sales_business_channel (channel_name, type, definition, approx_pct, notes)
VALUES
('Raven Prime',   'Consumer (B2C)', 'Individuals & loyalty shoppers', 0.75, 'End consumers'),
('Market Stall',  'Consumer (B2C)', 'Individuals & loyalty shoppers', 0.75, 'End consumers'),
('Guild Supply',  'Business (B2B)', 'Inns, Taverns, Guilds, Catering', 0.25, 'Higher volume, terms'),
('Court Catering','Business (B2B)', 'Inns, Taverns, Guilds, Catering', 0.25, 'Higher volume, terms');

alter table dim_customers 
add constraint fk_customer_georaphy
foreign key(geo_id) references dim_geography(geography_id);


