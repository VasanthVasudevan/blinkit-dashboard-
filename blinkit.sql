use blinkit
create view fact_sales as SELECT o.order_id,o.order_date,YEAR(o.order_date) AS year,MONTH(o.order_date) AS month,o.customer_id,
o.store_id,p.product_id,p.product_name,p.category,oi.quantity,oi.unit_price,(oi.quantity * oi.unit_price) AS revenue
FROM blinkit_orders o JOIN blinkit_order_items oi   ON o.order_id = oi.order_id
JOIN blinkit_products p ON oi.product_id = p.product_id;

select sum(revenue) from fact_sales

select month,sum(revenue) as monthly_revenue from fact_sales group by month order by month

select product_name,sum(revenue) from fact_sales group by product_name order by sum(revenue) desc limit 10

select count(distinct order_id) as total_orders from fact_sales

select sum(revenue)/count(distinct order_id) as avg_order_value from fact_sales

select year,month,sum(revenue) as monthly_revenue,lag(sum(revenue)) over (order by year,month) as pre_monthly_revenue,
(sum(revenue)-lag(sum(revenue)) over (order by year,month))/lag(sum(revenue)) over (order by year,month)*100 as growth from fact_sales
group by year,month order by year,month 

SELECT category,SUM(revenue) AS category_revenue,(SUM(revenue) / (SELECT SUM(revenue) FROM fact_sales)) * 100 
AS contribution_percent FROM fact_sales GROUP BY category ORDER BY category_revenue DESC;

SELECT COUNT(CASE WHEN d.actual_time > d.promised_time THEN 1 END) * 100.0 / COUNT(*) AS delayed_percentage
FROM blinkit_delivery_performance d;

select d.delivery_status,sum(f.revenue)from blinkit_delivery_performance as d join fact_sales as f 
on f.order_id=d.order_id group by d.delivery_status

select d.delivery_status,avg(c.rating) from blinkit_delivery_performance as d join blinkit_customer_feedback as c 
on d.order_id=c.order_id group by d.delivery_status
