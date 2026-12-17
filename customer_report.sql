use baraa;
/*
===============================================================================
Customer Report
===============================================================================
Purpose:
    - This report consolidates key customer metrics and behaviors

Highlights:
    1. Gathers essential fields such as names, ages, and transaction details.
	2. Segments customers into categories (VIP, Regular, New) and age groups.
    3. Aggregates customer-level metrics:
	   - total orders
	   - total sales
	   - total quantity purchased
	   - total products
	   - lifespan (in months)
    4. Calculates valuable KPIs:
	    - recency (months since last order)
		- average order value
		- average monthly spend
===============================================================================
*/

go 
/* 
Build customer report 
*/
create view customer_report  
as 
with basequery as(
/* 1) all data from customer table (names, ages, transaction details) and sales table */
select c.customer_key, concat( first_name,' ',last_name )as customer_name,
datediff(year,birthdate,getdate())as customer_age,
order_number,
product_key,
order_date,
sales_amount,
quantity
from dim_customers c
left join fact_sales s on s.customer_key = c.customer_key 
where order_date is not null
)
          /* 2) segment customers into category and age group */

, age_category_segment as (select 
customer_key,
max(order_date)as last_order_date,
customer_name,
customer_age,
count(distinct(order_number))as total_order,
count(distinct(product_key))as total_product,
sum(quantity)as total_quantity,
datediff(month,min(order_date),max(order_date))as life_span,
sum(sales_amount)as spendings
from basequery
group by customer_key,
customer_name,
customer_age)
select *, case when life_span >= 12 and spendings > 5000 then 'vip'
                when life_span >= 12 and spendings <= 5000 then 'regular'
                else 'new'
           end customer_segment ,
        case when customer_age < 30 then 'under 30'
             when customer_age between 30 and 40 then '30-40'
             when customer_age between 41 and 50 then '41-50'
             else 'above 50'
        end as age_segment,
                --- calculate kpis(recency , avg order value = totalsales/n.orders , avg monthly spend= spendings/lifespan)  ----

datediff(month,last_order_date, getdate())as recency    -- calculate reconcy
,   spendings / total_order as avg_order_value     -- calculate  avg order value
, case when life_span = 0 then spendings 
        else spendings/life_span 
        end   avg_monthly_spend        --- calculte avg monthly spend
from age_category_segment
;
        ------------------------------------------------------
        --------------       ------------------------        -------------------------
-----/* using the view to get results ** * */---
go

SELECT 
    age_segment,
    COUNT(customer_key) AS num_customers,
    SUM(spendings) AS total_spendings,
    AVG(avg_monthly_spend) AS avg_monthly_spend,
    AVG(avg_order_value) AS avg_order_value
FROM customer_report
GROUP BY age_segment;
