-- quantity of order by top 10 num of order
select quantity_ordered ,count(*)as num_of_order 
from fact_sales_order_detail
group by quantity_ordered
order by count(*) desc limit 10;

-- num of order by top 10 quantity of order
select quantity_ordered ,count(*)as num_of_order 
from fact_sales_order_detail
group by quantity_ordered
order by quantity_ordered desc limit 10;

-- revenue contribution
select product_id, 
sum(unit_price * quantity_ordered) as gross_revenue
from fact_sales_order_detail
group by product_id
order by sum(unit_price * quantity_ordered) desc limit 10;

-- discount effectives
select 
discount_pct,
avg(net_sales) as avg_sales,
avg(margin) as avg_margin
from fact_sales_order_detail
group by discount_pct
order by discount_pct;

with unit_price as(
SELECT 

    CASE
        WHEN unit_price = 0 THEN '0 unit price'
        WHEN unit_price BETWEEN 1 AND 5 THEN '1 - 5 unit price'
        WHEN unit_price BETWEEN 6 AND 10 THEN '6 - 10 unit price'
        WHEN unit_price BETWEEN 11 AND 15 THEN '11 - 15 unit price'
        ELSE 'Above 15 unit price'
    END AS unit_price_range
FROM fact_sales_order_detail
)
select 


show tables;
select * from fact_sales_order_detail;
select * from dim_products;