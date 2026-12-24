create table customers (
customer_id varchar(100) primary key ,
customer_name varchar(100) not null ,
email varchar(100) , 
city varchar(50),
state varchar(50),
signup_date date ,
customer_segment varchar(50)

);
create table order_items(
order_id varchar(50)  ,
product_id varchar(50) ,
quantity int ,
unit_price numeric(10,2),
discount numeric(10,2),
line_total numeric(10,2)
);

create table orders(
order_id varchar(100) primary key ,
customer_id varchar(50),
order_date date ,
order_status varchar(50),
sales_channel varchar(50),
shipping_method varchar(50)

);

create table payments (
payment_id varchar(100) , 
order_id varchar(50),
payment_amount numeric(10,2),
payment_method varchar(50),
payment_status varchar(50),
payment_date date 

);


create table products(
product_id varchar(50),
product_name varchar(100),
category varchar(50),
subcategory varchar(50),
unit_price numeric(10,2),
brand varchar(50)

);

create table returns (
return_id varchar(100) primary key ,
order_id varchar(50),
return_date date ,
return_reason varchar(100),
refund_status varchar(50)

);

copy customers
from 'F:\new portfolio project\Ecommerce_Sales_Customer_Analytics_Dataset\customers.csv'
csv header ;

copy order_items
from 'F:\new portfolio project\Ecommerce_Sales_Customer_Analytics_Dataset\order_items.csv'
csv header;

copy orders
from 'F:\new portfolio project\Ecommerce_Sales_Customer_Analytics_Dataset\orders.csv'
csv header;


copy payments
from 'F:\new portfolio project\Ecommerce_Sales_Customer_Analytics_Dataset\payments.csv'
csv header;


copy products 
from 'F:\new portfolio project\Ecommerce_Sales_Customer_Analytics_Dataset\products.csv'
csv header;


copy returns
from 'F:\new portfolio project\Ecommerce_Sales_Customer_Analytics_Dataset\returns.csv'
csv header;

 
 #######------------------------------------------------------------------#######
 
 select * from returns;
 select * from customers;
 select * from order_items;
  select * from orders;
  select * from products;
  select * from payments;


--total customers 
select count(*) as total_customers from  customers;

--total products 
select count(*) as total_product from products;

-- total_order
select count(*) as total_orders from orders;

--order according order_status

select order_status , count(*) as total_order from orders
group by order_status
order by total_order desc ;

-- prodcts category wise 

 select  category ,count(*) as total_products from products
 group by category 
 order by total_products desc;


--channel_wise orders

select sales_channel , count(*) as total_channel from orders
group by sales_channel
order by total_channel desc;

-- payments methods count 
select payment_method , count(*) as total_orders from payments 
group by payment_method
order by total_orders desc;

-- payments on payments method 

select payment_method , sum(payment_amount) as total_payment from payments 
group by payment_method 
order by total_payment desc;

--citywise customers 
 select city , count(*) as total_customers from customers
 group by city 
 order by total_customers desc;

-- top 10 most expensive products 

select * from products 
order by unit_price desc 
limit 10;

-- monthly orders 
select date_trunc('month', order_date)::Date as month ,
count(*) as total_orders
from orders
group by month 
order by month ;

-- total_revenue 

select sum(unit_price) as total_revenue 
from order_items;

--average order value
select round(avg(unit_price),2)as average_value
from order_items;

select * from customers;
select * from order_items;
select * from orders;
selECT * FROM PRODUCTS;
SELECT * FROM payments ;
 select * from returns;

 -- Customers who never placed orders

select c.customer_id ,c.customer_name
from customers c
left join orders o 
on c.customer_id = o.customer_id
 where order_id is null ;

-- Products never sold

select p.product_id , p.product_name , p.category 
from products p 
left join  order_items oi
on p.product_id = oi.order_id 
where p.product_id  is null;

-- Repeat customers find karo

select customer_id , count(order_id ) as repeated_customer
from orders
 group by customer_id
having count(order_id ) >1
order by repeated_customer;

-- Cancellation percentage calculate karo

SELECT
    ROUND(
        100.0 * COUNT(
            CASE
                WHEN order_status = 'Cancelled' THEN 1
            END
        ) / COUNT(*),
        2
    ) AS cancellation_percentage
FROM orders;


-- Return percentage calculate karo
select round(100.0 * count(
case when order_status ='Returned' then 1
end
)
/ count(*),
2) as return_percentage
 from orders;

-- Failed payment percentage

select round(100.0*count(case
	when payment_status= 'Failed' then 1
	end)/count(*),2) as payment_failed_percentage
	from payments;

-- City-wise revenue
select c.city , sum(oi.line_total) as total_revenue
from customers c
join orders o
on c.customer_id = o.customer_id 
join order_items oi
on o.order_id = oi.order_id 
group by c.city 
order by total_revenue desc ;

-- Sales channel-wise revenue
select  o.sales_channel , sum(oi.line_total) as total_revenue 
from orders o 
join order_items oi
on o.order_id = oi.order_id
group by o.sales_channel 
order by total_revenue  desc ;

-- Top 3 products in each category 

with product_sales as
(select p.product_id , p.product_name , p.category , sum(oi.line_total) as total_revenue 
from products p 
join order_items oi 
 on  p.product_id = oi.product_id 
 group by p.product_id , p.product_name , p.category),
 ranked_product  as (
select * , dense_rank() over(partition by category order by total_revenue ) as top_products 
from product_sales )
select *  from ranked_product
where top_products <=3
order by category, top_products;

-- Second highest revenue customer

with customer_revenue as (
select c.customer_id , c.customer_name , c.city , sum(oi.line_total) as total_revenue 
from customers c
join orders o 
on c.customer_id = o.customer_id 
join order_items oi
on o.order_id = oi.order_id 
group by c.customer_id ,
 	c.customer_name ,
	c.city
), ranked_revenue as( 
select *,dense_rank()over( order by total_revenue ) as ranked_customers
from customer_revenue)
select * from ranked_revenue 
where ranked_customers =2;


-- Month-over-month revenue comparison
 
 WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::DATE AS month,
        SUM(oi.quantity * oi.unit_price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY DATE_TRUNC('month', o.order_date)
),
revenue_comparison AS (
    SELECT
        month,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY month
        ) AS previous_month_revenue
    FROM monthly_revenue
)
SELECT
    month,
    total_revenue,
    previous_month_revenue,
    total_revenue - previous_month_revenue AS revenue_difference,
    ROUND(
        100.0 * (total_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0),
        2
    ) AS growth_percentage
FROM revenue_comparison
ORDER BY month;
 
-- 
-- each customer first order date 

select  c.customer_id , c.customer_name , min(o.order_date) as first_order_date 
from customers c
join orders o 
on c.customer_id = o.customer_id
group by c.customer_id , c.customer_name ;


-- Cumulative monthly revenue 
with revenue_months as (
select date_trunc('month' , o.order_date)::date as months ,
sum(oi.line_total) as total_revenue 
from orders o 
 join order_items oi 
 on o.order_id = oi.order_id 
 group by months)
 select months , total_revenue  ,
 sum(total_revenue) over(order by months rows between unbounded preceding and current row )as comulative_revenue 
 from revenue_months 
 order by months ;

 -- Revenue contribution percentage by category

 with total_revenue as(
select p.category , sum(oi.line_total) as total_revenue 
from products p 
join order_items oi 
on p.product_id = oi.product_id 
group by p.category 
 )select 
 category , total_revenue ,
 round(100.0*total_revenue/ sum(total_revenue)over(),2) as contribution_percentage
 from total_revenue 
 order by contribution_percentage desc ;
 
-- Customers with above-average spending
with customer_revenue as (
select c.customer_id , c.customer_name , sum(oi.line_total) as total_revenue 
from customers c
join orders o 
on c.customer_id = o.customer_id
join order_items oi
on o.order_id = oi.order_id 
group by c.customer_id , c.customer_name )
select * from customer_revenue
where total_revenue >(select avg(total_revenue)  from customer_revenue) 
order by total_revenue desc;

-- Highest-value order for each customer

select c.customer_id , c.customer_name , max(oi.line_total) as highest_value_order 
from customers c
join orders o 
on c.customer_id = o.customer_id 
join order_items oi 
on o.order_id = oi.order_id 
group by c.customer_id , c.customer_name
order by highest_value_order;

-- Customers ordering in multiple months


select c.customer_id , c.customer_name ,
count(distinct date_trunc('month', o.order_date)) as total_month 
from customers c
join orders o 
 on c.customer_id = o.customer_id 
 group by c.customer_id , c.customer_name 
 having  COUNT(DISTINCT DATE_TRUNC('month', o.order_date)) > 1
 order by total_month desc;

-- Payment failure rate by payment method

SELECT
    payment_method,
    COUNT(*) AS total_payments,
    COUNT(CASE
            WHEN payment_status = 'Failed' THEN 1
        END
    ) AS failed_payments,
    ROUND( 100.0 * COUNT(
            CASE
                WHEN payment_status = 'Failed' THEN 1
            END
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS failure_percentage

FROM payments
GROUP BY payment_method
ORDER BY failure_percentage DESC;


