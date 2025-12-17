alter table dim_customers
add column total_orders int default 0,
add column total_spent decimal(12,2) default 0,
add column avg_order_value decimal(10,2)default 0,
add column first_order_date date,
add column last_order_date date,
add column customer_tenure_days int,
add column recency_days int,
add column is_repeat_customer tinyint default 0;

update dim_customers c
set total_orders = (
select count(distinct so.sales_order_id) 
from fact_sales_order so 
where so.customer_id = c.customer_id
),
total_spent =(
select coalesce(sum(so.order_total),0)
from fact_sales_order so 
where so.customer_id = c.customer_id
),
first_order_date = (
select min(so.order_date)
from fact_sales_order so 
where so.customer_id = c.customer_id
),
last_order_date = (
select max(so.order_date)
from fact_sales_order so 
where so.customer_id = c.customer_id
);

update dim_customers
set
avg_order_value = case
when total_orders >0  then total_spent /total_orders
else 0 
end,
customer_tenure_days = datediff(last_order_date,first_order_date),
recency_days =datediff(curdate(), last_order_date),
is_repeat_customer = 
case
when total_orders >1 then 1
else 0
end;



-- addd rfm

alter table dim_customers
add column rfm_recency_score int,
add column rfm_frequency_score int,
add column rfm_monetary_score int,
add column rfm_score varchar(3),
add column rfm_segment varchar(50);

update dim_customers set
rfm_recency_score = case 
when recency_days <= 30 then 5
when recency_days <= 60 then 4
when recency_days <= 90 then 3
when recency_days <= 180 then 2
else 1
end,
rfm_frequency_score = case 
when total_orders >= 20 then 5
when total_orders >= 10 then 4
when total_orders>= 5 then 3
when total_orders >= 3 then 2
else 1
end,
rfm_monetary_score =case 
when total_spent >= 5000 then 5
when total_spent >= 2000 then 4
when total_spent >= 1000 then 3
when total_spent >= 500 then 2
else 1
end;

update dim_customers
set rfm_score = concat(rfm_recency_score,rfm_frequency_score,rfm_monetary_score);

UPDATE dim_customers
SET rfm_segment = CASE 
    WHEN rfm_recency_score >= 4 AND rfm_frequency_score >= 4 AND rfm_monetary_score >= 4 
        THEN 'Champions'
    WHEN rfm_recency_score >= 3 AND rfm_frequency_score >= 3 AND rfm_monetary_score >= 3 
        THEN 'Loyal Customers'
    WHEN rfm_recency_score >= 4 AND rfm_frequency_score <= 2 AND rfm_monetary_score >= 3 
        THEN 'Big Spenders'
    WHEN rfm_recency_score >= 3 AND rfm_frequency_score <= 2 
        THEN 'Potential Loyalists'
    WHEN rfm_recency_score <= 2 AND rfm_frequency_score >= 3 
        THEN 'At Risk'
    WHEN rfm_recency_score <= 2 AND rfm_frequency_score <= 2 AND rfm_monetary_score >= 3 
        THEN 'Hibernating'
    WHEN rfm_recency_score <= 2 AND rfm_frequency_score <= 2 AND rfm_monetary_score <= 2 
        THEN 'Lost Customers'
    ELSE 'New Customers'
END;


-- add customer value tier
alter table dim_customers
add column customer_value_tier varchar(20);

update dim_customers 
set customer_value_tier =
case 
when total_spent >= 10000 then 'Platinum'
when total_spent >= 5000 then 'Gold'
when total_spent >=2000 then 'Silver'
when total_spent >= 500 then 'Bronze'
else 'Standard'
end;

-- add customer behavior features
alter table dim_customers
add column avg_days_between_orders decimal(8,2),
add column purchase_frequency_category varchar(30);


UPDATE dim_customers c
SET avg_days_between_orders = CASE 
    WHEN total_orders > 1 
    THEN customer_tenure_days / (total_orders - 1)
    ELSE NULL
END;

-- classify purchase frequnc
update dim_customers
set purchase_frequency_category =
case
when avg_days_between_orders is null then 'One-Time Buyer'
when avg_days_between_orders <= 7 then 'Weekly Buyer'
when avg_days_between_orders <= 30 then 'Monthly Buyer'
when avg_days_between_orders <=90 then 'Quarterly buyer'
else 'Occasional Buyer'
end;




-- product perfomance analytics
alter table dim_products
add column total_quantity_sold int default 0,
add column total_revenue decimal (12,2) default 0,
add column total_cost decimal(12,2)default 0,
add column total_profit decimal(12,2) default 0,
add column avg_profit_margin decimal(5,2),
add column times_ordered int default 0,
add column avg_quantity_per_order decimal(8,2);

update dim_products p
set 
total_quantity_sold = (
select coalesce(sum(sod.quantity_ordered),0) from fact_sales_order_detail sod
where sod.product_id = p.product_id
),
total_revenue = (
select coalesce(sum(sod.net_sales),0) from fact_sales_order_detail sod
where sod.product_id = p.product_id
),
total_cost = (
select coalesce(sum(sod.net_sales),0) from fact_sales_order_detail sod 
where sod.product_id = p.product_id
);

update dim_products 
set
total_profit = total_revenue - total_cost,
avg_profit_margin = case
when total_revenue >0
then ((total_revenue - total_cost)/total_revenue) *100
else 0
end,
avg_quantity_per_order =
case
when times_ordered >0 then total_quantity_sold /times_ordered
else 0
end;

alter table dim_products
add column product_performance_tier varchar(20),
add column is_top_seller tinyint default 0,
add column is_slow_mover tinyint default 0;

WITH product_revenue_rank AS (
    SELECT 
        product_id,
        total_revenue,
        NTILE(5) OVER (ORDER BY total_revenue DESC) AS revenue_quintile
    FROM dim_products
)
UPDATE dim_products p
INNER JOIN product_revenue_rank prr ON p.product_id = prr.product_id
SET 
    p.product_performance_tier = CASE 
        WHEN prr.revenue_quintile = 1 THEN 'Top Performer'
        WHEN prr.revenue_quintile = 2 THEN 'High Performer'
        WHEN prr.revenue_quintile = 3 THEN 'Medium Performer'
        WHEN prr.revenue_quintile = 4 THEN 'Low Performer'
        ELSE 'Underperformer'
    END,
    p.is_top_seller = CASE WHEN prr.revenue_quintile = 1 THEN 1 ELSE 0 END,
    p.is_slow_mover = CASE WHEN prr.revenue_quintile = 5 THEN 1 ELSE 0 END;

select * from dim_products;
ALTER TABLE dim_products
ADD COLUMN abc_classification VARCHAR(10);

alter table dim_products
modify abc_classification varchar(50);

WITH product_revenue_cumulative AS (
    SELECT 
        product_id,
        total_revenue,
        SUM(total_revenue) OVER (ORDER BY total_revenue DESC) / 
            SUM(total_revenue) OVER () * 100 AS cumulative_revenue_pct
    FROM dim_products
)
UPDATE dim_products p
INNER JOIN product_revenue_cumulative prc ON p.product_id = prc.product_id
SET p.abc_classification = CASE 
    WHEN prc.cumulative_revenue_pct <= 80 THEN 'A - Critical'
    WHEN prc.cumulative_revenue_pct <= 95 THEN 'B - Important'
    ELSE 'C - Regular'
END;



-- add price pint analysis
alter table dim_products
add column price_category varchar(20),
add column discount_rate_avg decimal(5,1);

update dim_products p
set discount_rate_avg = (
select avg(sod.discount_pct)
from fact_sales_order_detail sod
where sod.product_id = p.product_id
);

update dim_products 
set price_category= 
case
when base_price >= 100 then  'Premium'
when base_price >= 50 then 'Mid-Range'
when base_price >=20 then 'Standard'
else 'Economy'
end;


-- order-level analystics

alter table fact_sales_order
add column order_siz_category varchar(20),
add column discount_percentage decimal(5,2),
add column profit_margain_pct decimal(5,2),
add column is_high_value_order tinyint default 0,
add column line_item_count int;

update fact_sales_order
set discount_percentage =
case when subtotal >0 then (discount_total / subtotal) * 100
else 0
end;

update fact_sales_order so
set profit_margain_pct = (
select 
case 
when sum(sod.net_sales) >0 
then (sum(sod.margin)/sum(sod.net_sales)) * 100 
else 0 
end
from fact_sales_order_detail sod
where sod.sales_order_id = so.sales_order_id
);

-- count line items perorder

update fact_sales_order so
set line_item_count = (
select count(*)  from fact_sales_order_detail sod
where sod.sales_order_id = so.sales_order_id
);

-- classiy order size
update fact_sales_order
set order_siz_category =
case
when order_total >= 1000 then 'Large'
when order_total >= 500 then 'Medium'
when order_total >= 100 then 'Small'
else 'Micro'
end;

update fact_sales_order
set is_high_value_order= 
case 
when order_total >= 1000 then 1
else 0 
end;


-- add temporal featres
alter table fact_sales_order
add column order_day_of_week varchar(20),
add column order_month_name varchar(20),
add column order_quarter int,
add column is_weekend_order tinyint,
add column week_of_year int;

update fact_sales_order
set 
order_day_of_week = dayname(order_date),
order_month_name = monthname(order_date),
order_quarter = quarter(order_date),
is_weekend_order = 
case
when dayofweek(order_date)in (1,7) then 1
else 0 
end,
week_of_year =week(order_date,3);


-- add line level proitablity metrics

alter table fact_sales_order_detail 
add column margin_percentage decimal(5,2),
add column profit_per_unit decimal(10,2),
add column is_proitable_line tinyint,
add column revenue_contribution_pct decimal(5,2);

update fact_sales_order_detail
set margin_percentage = case 
when net_sales > 0 then (margin / net_sales) * 100
else 0
end;

update fact_sales_order_detail
set profit_per_unit = case 
when quantity_ordered >0 
then margin/quantity_ordered
else 0
end;

-- flag profitablelines
update fact_sales_order_detail
set is_profitable_line =
case 
when margin >0 then 1 
else 0
end;


-- add cohort features to dim_customers
alter table dim_customers
add column cohort_month varchar(7),
add column cohort_quarter varchar(7),
add column cohort_year int;


update dim_customers
set 
cohort_month = date_format(first_order_date,'%Y-%m'),
cohort_quarter = concat(year(first_order_date), '-Q' ,QUARTER(first_order_date)),
cohort_year = YEAR(first_order_date);

-- cohort retntin analuysis
select 
cohort_month,
count(distinct customer_id) as cohort_size,
sum(case when recency_days <= 30 then 1 else 0 end) as active_in_last_30_Days,
sum(case when recency_days <=30 then 1 else 0 end) * 100.0 /count(*) as retention_rate
from dim_customers
group by cohort_month
order by cohort_month;



alter table dim_customers
add column channels_used int default 0,
add column primary_channel varchar(50),
add column is_multi_channel tinyint default 0;

update dim_customers c
set channels_used = (
select count(distinct so.sales_channel) 
from fact_sales_order so
where so.customer_id = c.customer_id
);

-- identiy primary channel
update dim_customers c
set primary_channel =(
select so.sales_channel
from fact_sales_order so
where so.customer_id = c.customer_id
group by so.sales_channel
order by count(*) desc
limit 1
);

-- flag mlti channel customers
update dim_customers 
set is_multi_channel =case
when channels_used > 1 then 1
else 0
end;


-- add regional analytics to dim_geography
alter table dim_geography
add column customer_count int default 0,
add column total_orders int default 0,
add column total_revenue decimal(12,2) default 0,
add column avg_order_value decimal(10,2);

select * from dim_geography;
update dim_geography g
set 
customer_count = (
select count(distinct c.customer_id) from dim_customers c 
where c.geo_id = g.geography_id
),
total_orders = (
select count(so.sales_order_id) from fact_sales_order so 
inner join dim_customers c on so.customer_id = c.customer_id
where c.geo_id = g.geography_id
),
total_revenue = (
select coalesce(sum(so.order_total),0) from fact_sales_order so 
inner join dim_customers c on so.customer_id = c.customer_id
where c.geo_id = g.geography_id
);

update dim_geography
set avg_order_value =
case 
when total_orders >-0
then total_revenue /total_orders 
else 0
end;
