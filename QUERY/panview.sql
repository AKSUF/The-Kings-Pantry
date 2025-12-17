-- order count according to sales channel by week and month
create view view_order_count as
SELECT 
    order_date,
        DATE(order_date) AS order_day,
        COUNT(sales_order_id) AS num_of_orders,
        DATEDIFF(DATE(order_date), 
                 LAG(DATE(order_date)) OVER (ORDER BY DATE(order_date))) AS day_gap,
        MONTHNAME(order_date) AS month_name
    FROM fact_sales_order
    GROUP BY DATE(order_date), MONTHNAME(order_date) ;