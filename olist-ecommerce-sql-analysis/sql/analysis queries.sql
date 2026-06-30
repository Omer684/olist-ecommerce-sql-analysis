-- 1. Total sales by month
-- Show total revenue grouped by year and month, for delivered orders only.

select 
year(o.order_purchase_timestamp) as order_year,
month(o.order_purchase_timestamp) as prder_month,
sum(a.price) as total_revenue
from olist_orders_dataset as o
inner join olist_order_items_dataset as a
on o.order_id=a.order_id
where o.order_status='delivered'
group by 
year(o.order_purchase_timestamp),
month(o.order_purchase_timestamp);
-- 2. Top 10 customers by total spend
-- Show the unique customer ID, total amount spent, and total number of orders
-- for the top 10 highest-spending customers (delivered orders only).
select
c.customer_unique_id,
count(distinct o.order_id) as total_orders,
sum(i.price) as total_amount_spent
from olist_customers_dataset as c
inner join olist_orders_dataset as o
on c.customer_id = o.customer_id
inner join olist_order_items_dataset as i
on o.order_id = i.order_id
where o.order_status = 'delivered'
group by c.customer_unique_id
order by total_amount_spent desc
limit 10;

-- 3. Top 10 product categories by revenue
-- Show product category, total revenue, and total number of orders
-- for the top 10 categories by revenue (delivered orders only).
select
p.product_category_name,
count(distinct o.order_id) as total_orders,
sum(o.price) as total_revenue 
from olist_products_dataset as p
inner join olist_order_items_dataset as o
on p.product_id=o.product_id
inner join olist_orders_dataset as od
on o.order_id=od.order_id
where od.order_status='delivered'
group by p.product_category_name
order by total_revenue desc
limit 10;


-- 4. Average order value by customer state
-- Show each customer state and the average order value (payment amount)
-- for delivered orders, ordered highest to lowest.
select 
c.customer_state,
avg(p.payment_value) as avg_order_value 
from olist_customers_dataset as c
inner join olist_orders_dataset as o
on c.customer_id=o.customer_id
inner join olist_order_payments_dataset as p
on o.order_id=p.order_id
where o.order_status='delivered'
group by c.customer_state
order by avg_order_value asc;


-- 5. Order count and revenue by payment type
-- Show each payment type, the number of distinct orders using it,
-- and total revenue from that payment type (delivered orders only).
select
p.payment_type,
count(distinct p.order_id)as total_orders,
sum(p.payment_value) as total_revenue
from olist_order_payments_dataset as p
inner join olist_orders_dataset as o
on p.order_id=o.order_id
where o.order_status='delivered'
group by p.payment_type
order by total_revenue desc;


-- 6. % of orders delivered late vs on-time, by month
-- For each year/month, show how many orders were delivered after their
-- estimated delivery date, total orders, and the late percentage.
select
year(o.order_purchase_timestamp) as est_order_year,
month(o.order_purchase_timestamp)as est_order_month,
sum(case when o.order_delivered_customer_date>o.order_estimated_delivery_date then 1 else 0 end) as late_orders,
count(*) as total_orders,
round(100.0 * sum(case when o.order_delivered_customer_date>o.order_estimated_delivery_date then 1 else 0 end)/ count(*),2) as perc_late
from olist_orders_dataset as o
where o.order_status ='delivered' and o.order_delivered_customer_date is not null
group by 
	year(o.order_purchase_timestamp),
	month(o.order_purchase_timestamp)
order by est_order_year,est_order_month;

    
-- 7. Average review score by seller (sellers with more than 10 orders)
-- Show seller ID, seller state, total orders, and average review score,
-- only for sellers with more than 10 orders, sorted worst to best.
select
s.seller_id,
s.seller_state,
count(distinct ot.order_id) as total_orders,
avg(ord.review_score) as avg_review_score
from olist_sellers_dataset as s
inner join olist_order_items_dataset as ot
on s.seller_id=ot.seller_id
inner join olist_order_reviews_dataset as ord
on ot.order_id=ord.order_id
group by s.seller_id,s.seller_state
having count(distinct ot.order_id) >10
order by  avg_review_score;


-- 8. New vs repeat customers — revenue split
-- Classify customers as "New" (1 order) or "Repeat" (2+ orders),
-- then show how many customers fall into each group and their combined revenue.
select
case when total_orders=1 then 'new customer' else 'repeat customer' end as customer_type,
count(*) as num_customers,
sum(c_total_revenue)as total_revenue
from 
(select 
c.customer_unique_id,
count(distinct o.order_id) as total_orders,
sum(p.payment_value) as c_total_revenue
from olist_customers_dataset as c
inner join olist_orders_dataset as o
on c.customer_id=o.customer_id
inner join olist_order_payments_dataset as p
on o.order_id=p.order_id
where o.order_status='delivered'
group by c.customer_unique_id)as customer_summary
group by case when total_orders=1 then 'new customer' else 'repeat customer' end;

-- 9. Month-over-month revenue growth %
with monthly_revenue as (
select
year(o.order_purchase_timestamp) as yr,
month(o.order_purchase_timestamp) as mo,
sum(i.price) as total_revenue
from olist_orders_dataset as o
inner join olist_order_items_dataset as i
on o.order_id = i.order_id
where o.order_status = 'delivered'
group by year(o.order_purchase_timestamp), month(o.order_purchase_timestamp)
)
select
yr, mo, total_revenue,
lag(total_revenue) over (order by yr, mo) as prev_month_revenue,
round(100.0 * (total_revenue - lag(total_revenue) over (order by yr, mo))
/ lag(total_revenue) over (order by yr, mo), 2) as pct_growth
from monthly_revenue
order by yr, mo;


-- 10. Running total of revenue by month
with monthly_revenue as (
select
year(o.order_purchase_timestamp) as yr,
month(o.order_purchase_timestamp) as mo,
sum(i.price) as total_revenue
from olist_orders_dataset as o
inner join olist_order_items_dataset as i
on o.order_id = i.order_id
where o.order_status = 'delivered'
group by year(o.order_purchase_timestamp), month(o.order_purchase_timestamp)
)
select
yr, mo, total_revenue,
sum(total_revenue) over (order by yr, mo) as running_total
from monthly_revenue
order by yr, mo;


-- 11. Rank products within category by revenue
with product_revenue as (
select
p.product_category_name,
i.product_id,
sum(i.price) as total_revenue
from olist_order_items_dataset as i
inner join olist_products_dataset as p
on i.product_id = p.product_id
inner join olist_orders_dataset as o
on i.order_id = o.order_id
where o.order_status = 'delivered'
group by p.product_category_name, i.product_id
)
select
product_category_name,
product_id,
total_revenue,
rank() over (partition by product_category_name order by total_revenue desc) as revenue_rank
from product_revenue
order by product_category_name, revenue_rank;


-- 12. Cohort retention: % of customers active in month X+1, X+2, X+3
with first_purchase as (
select
c.customer_unique_id,
min(date_format(o.order_purchase_timestamp, '%Y-%m-01')) as cohort_month
from olist_orders_dataset as o
inner join olist_customers_dataset as c
on o.customer_id = c.customer_id
where o.order_status = 'delivered'
group by c.customer_unique_id
),
orders_with_cohort as (
select
c.customer_unique_id,
f.cohort_month,
date_format(o.order_purchase_timestamp, '%Y-%m-01') as order_month
from olist_orders_dataset as o
inner join olist_customers_dataset as c
on o.customer_id = c.customer_id
inner join first_purchase as f
on c.customer_unique_id = f.customer_unique_id
where o.order_status = 'delivered'
)
select
cohort_month,
timestampdiff(month, cohort_month, order_month) as months_since_first_purchase,
count(distinct customer_unique_id) as active_customers
from orders_with_cohort
group by cohort_month, timestampdiff(month, cohort_month, order_month)
order by cohort_month, months_since_first_purchase;


-- 13. RFM segmentation (Recency, Frequency, Monetary)
with customer_rfm as (
    select
        c.customer_unique_id,
        datediff(
            (select max(order_purchase_timestamp) from olist_orders_dataset),
            max(o.order_purchase_timestamp)
        ) as recency_days,
        count(distinct o.order_id) as frequency,
        sum(p.payment_value) as monetary
    from olist_orders_dataset as o
    inner join olist_customers_dataset as c
        on o.customer_id = c.customer_id
    inner join olist_order_payments_dataset as p
        on o.order_id = p.order_id
    where o.order_status = 'delivered'
    group by c.customer_unique_id
),
rfm_scored as (
    select
customer_unique_id,
recency_days,
frequency,
monetary,
ntile(4) over (order by recency_days desc) as r_score,
ntile(4) over (order by frequency asc) as f_score,
ntile(4) over (order by monetary asc) as m_score
from customer_rfm
)
select
customer_unique_id,
recency_days,
frequency,
monetary,
r_score, f_score, m_score,
case
when r_score >= 3 and f_score >= 3 and m_score >= 3 then 'Champions'
when r_score >= 3 and f_score <= 2 then 'New/Promising'
when r_score <= 2 and f_score >= 3 and m_score >= 3 then 'At Risk (High Value)'
when r_score <= 2 and f_score <= 2 then 'Lost'
else 'Needs Attention'
end as customer_segment
from rfm_scored
order by monetary desc;