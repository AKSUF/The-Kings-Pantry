
 

select sales_channel,count(*)  as total_count from fact_sales_order
group by sales_channel;

-- monthly progress of sales order
create view  view_sales_order_month as
SELECT 
    MONTHNAME(order_date) AS month_name,
    COUNT(sales_order_id) AS num_of_orders,
    SUM(COUNT(sales_order_id)) OVER (ORDER BY MONTH(order_date)) AS cumulative_orders
FROM fact_sales_order
GROUP BY MONTH(order_date), MONTHNAME(order_date)
ORDER BY MONTH(order_date);

select stddev_samp(num_of_orders) as far_from_mean  from view_sales_order_month;



-- weekly progress of sales order
create view view_week_num_orders as 
select
 week(order_date) as week_num,
 count(sales_order_id) as num_of_orders,
 sum( count(sales_order_id)) over(order by  week(order_date))as cumulative_week_order
 from fact_sales_order 
 group by week(order_date)
 order by week(order_date);

select stddev_samp(num_of_orders) as far_from_mean  from view_week_num_orders;

-- order count by day gap
SELECT 
    MONTHNAME(order_date) AS month_name,
    SUM(CASE WHEN day_gap = 1 THEN num_of_orders ELSE 0 END) AS one_day_gap_orders,
    SUM(CASE WHEN day_gap = 2 THEN num_of_orders ELSE 0 END) AS two_day_gap_orders,
    SUM(CASE WHEN day_gap = 3 THEN num_of_orders ELSE 0 END) AS three_day_gap_orders
FROM view_order_count
GROUP BY month_name
ORDER BY MONTH(STR_TO_DATE(month_name, '%M'));

-- sales channel order count by month
select 
monthname(order_date) as month_name,
sum(case when sales_channel= 'Court Catering' then 1 else 0 end) as Court_catering,
sum(case when sales_channel= 'Guild Supply' then 1 else 0 end) as Guild_Supply,
sum(case when sales_channel= 'Market Stall' then 1 else 0 end) as Market_Stall,
sum(case when sales_channel= 'Raven Prime' then 1 else 0 end) as Raven_Prime
from fact_sales_order group by monthname(order_date);

-- sales channel order count by month
select 
week(order_date) as week_num,
sum(case when sales_channel= 'Court Catering' then 1 else 0 end) as Court_catering,
sum(case when sales_channel= 'Guild Supply' then 1 else 0 end) as Guild_Supply,
sum(case when sales_channel= 'Market Stall' then 1 else 0 end) as Market_Stall,
sum(case when sales_channel= 'Raven Prime' then 1 else 0 end) as Raven_Prime
from fact_sales_order group by week(order_date);


-- open and close order by month and week
select 
week(order_date)as week_num,
sum(case when order_status = 'Closed' then 1 else 0 end) as closed_order,
sum(case when order_status = 'Open' then 1 else 0 end) as Open_order
from fact_sales_order group by week(order_date);

select 
monthname(order_date)as week_num,
sum(case when order_status = 'Closed' then 1 else 0 end) as closed_order,
sum(case when order_status = 'Open' then 1 else 0 end) as Open_order
from fact_sales_order group by monthname(order_date);

-- payemnt methond over by month and week
select 
monthname(order_date) as month_of_payment,
sum(case when payment_method= 'Credit' then 1 else 0 end) as credit,
sum(case when payment_method= 'Coin' then 1 else 0 end) as Coin 
from fact_sales_order group by monthname(order_date);


select 
week(order_date) as week_of_payment,
sum(case when payment_method= 'Credit' then 1 else 0 end) as credit,
sum(case when payment_method= 'Coin' then 1 else 0 end) as Coin 
from fact_sales_order group by week(order_date);

select 
order_day_of_week,
count(sales_order_id) 
from fact_sales_order group by order_day_of_week;

select 
monthname(order_date) as month_of_order,
sum(case when order_day_of_week='Monday' then 1 else 0 end) as monday,
sum(case when order_day_of_week='Monday' then 1 else 0 end) as monday,
sum(case when order_day_of_week='Tuesday' then 1 else 0 end) as Tuesday,
sum(case when order_day_of_week='Wednesday' then 1 else 0 end) as Wednesday,
sum(case when order_day_of_week='Thursday' then 1 else 0 end) as Thursday,
sum(case when order_day_of_week='Friday' then 1 else 0 end) as Friday,
sum(case when order_day_of_week='Saturday' then 1 else 0 end) as Saturday,
sum(case when order_day_of_week='Sunday' then 1 else 0 end) as Sunday
from fact_sales_order group by monthname(order_date);


-- 
-- Discount Effectiveness by Channel
SELECT 
    sales_channel,
    AVG(discount_pct) AS avg_discount_pct,
    SUM(quantity_ordered) AS total_quantity,
    SUM(net_sales) AS total_net_sales,
    SUM(margin) AS total_profit,
    ROUND(SUM(margin) / SUM(net_sales) * 100, 2) AS channel_margin_pct
FROM fact_sales_order AS o
JOIN fact_sales_order_detail AS d ON o.sales_order_id = d.sales_order_id
GROUP BY sales_channel
ORDER BY total_profit DESC;

-- Monthly Profit & Margin
SELECT 
    MONTHNAME(order_date) AS month_name,
    SUM(subtotal) AS total_revenue,
    SUM(cost) AS total_cost,
    SUM(margin) AS total_profit,
    ROUND(SUM(margin) / SUM(net_sales) * 100, 2) AS gross_margin_pct,
    SUM(discount_total) AS total_discount,
    SUM(tax_total) AS total_tax
FROM fact_sales_order AS o
JOIN fact_sales_order_detail AS d ON o.sales_order_id = d.sales_order_id
GROUP BY  MONTH(order_date), MONTHNAME(order_date)
ORDER BY  MONTH(order_date);

-- weekly
SELECT 
    week(order_date) AS week_num,
    SUM(subtotal) AS total_revenue,
    SUM(cost) AS total_cost,
    SUM(margin) AS total_profit,
    ROUND(SUM(margin) / SUM(net_sales) * 100, 2) AS gross_margin_pct,
    SUM(discount_total) AS total_discount,
    SUM(tax_total) AS total_tax
FROM fact_sales_order AS o
JOIN fact_sales_order_detail AS d ON o.sales_order_id = d.sales_order_id
GROUP BY    week(order_date),   week(order_date)
ORDER BY    week(order_date);

-- which customer order most 
select
c.customer_id,
c.first_name,
c.last_name,
c.customer_type,
c.realm,
count(distinct o.sales_order_id)as total_orders,
sum(d.quantity_ordered)as total_items_ordered,
sum(o.subtotal) as total_revenue,
sum(d.margin) as total_proit
from dim_customers c 
join fact_sales_order o on c.customer_id = o.customer_id
join fact_sales_order_detail d on o.sales_order_id = d.sales_order_id
group by c.customer_id,c.first_name,c.last_name,c.customer_type,c.realm
order by total_orders desc
limit 10;

-- which customer revenue most 
select
c.customer_id,
c.first_name,
c.last_name,
c.customer_type,
c.realm,
count(distinct o.sales_order_id)as total_orders,
sum(d.quantity_ordered)as total_items_ordered,
sum(o.subtotal) as total_revenue,
sum(d.margin) as total_proit
from dim_customers c 
join fact_sales_order o on c.customer_id = o.customer_id
join fact_sales_order_detail d on o.sales_order_id = d.sales_order_id
group by c.customer_id,c.first_name,c.last_name,c.customer_type,c.realm
order by sum(o.subtotal)  desc
limit 10;

--  orders frequency analysis(day gaps between orders)
WITH customer_order_dates AS (
    SELECT 
        customer_id,
        DATE(order_date) AS order_date_clean,
        LAG(DATE(order_date)) OVER (PARTITION BY customer_id ORDER BY DATE(order_date)) AS previous_order_date
    FROM fact_sales_order
    WHERE order_status = 'Closed'  -- Only completed orders
),
order_gaps AS (
    SELECT 
        customer_id,
        DATEDIFF(order_date_clean, previous_order_date) AS days_between_orders
    FROM customer_order_dates
    WHERE previous_order_date IS NOT NULL
)
SELECT 
    c.first_name as name,
    -- Count of orders with specific gaps
    COUNT(CASE WHEN og.days_between_orders = 1 THEN 1 END) AS 1_day_gap_orders,
    COUNT(CASE WHEN og.days_between_orders = 2 THEN 1 END) AS 2_day_gap_orders,
    COUNT(CASE WHEN og.days_between_orders = 3 THEN 1 END) AS 3_day_gap_orders,
    COUNT(CASE WHEN og.days_between_orders BETWEEN 4 AND 7 THEN 1 END) AS 4_to_7_day_gap_orders,
    COUNT(CASE WHEN og.days_between_orders > 7 THEN 1 END) AS 7_plus_day_gap_orders,
    -- Most frequent gap
    ROUND(AVG(og.days_between_orders), 1) AS avg_days_between_orders,
    COUNT(DISTINCT o.sales_order_id) AS total_orders
FROM dim_customers c
JOIN fact_sales_order o ON c.customer_id = o.customer_id
LEFT JOIN order_gaps og ON c.customer_id = og.customer_id
WHERE c.customer_id IN (
    SELECT customer_id 
    FROM fact_sales_order 
    GROUP BY customer_id 
    HAVING COUNT(*) >= 2  -- Only customers with at least 2 orders
)
GROUP BY c.customer_id
ORDER BY total_orders DESC, avg_days_between_orders ASC
LIMIT 10;


select order_day_of_week from fact_sales_order group by order_day_of_week;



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

SELECT 
    product_id,
    SUM(net_sales - cost) AS total_profit,
    AVG(margin) AS avg_margin
FROM fact_sales_order_detail
GROUP BY product_id
ORDER BY total_profit DESC;


select * from view_order_count;
select * from fact_sales_order;
show tables;
select * from fact_sales_order_detail;