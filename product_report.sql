use baraa ;
go 
/*
===============================================================================
Product Report
===============================================================================
Purpose:
    - This report consolidates key product metrics and behaviors.

Highlights:
    1. Gathers essential fields such as product name, category, subcategory, and cost.
    2. Segments products by revenue to identify High-Performers, Mid-Range, or Low-Performers.
    3. Aggregates product-level metrics:
       - total orders
       - total sales
       - total quantity sold
       - total customers (unique)
       - lifespan (in months)
    4. Calculates valuable KPIs:
       - recency (months since last sale)
       - average order revenue (AOR)
       - average monthly revenue
===============================================================================
*/
-- =============================================================================
-- Create Report: gold.report_products
-- =============================================================================
create view product_report as 
/* 
          Build product report 
  */
   ---- 1) core data from tables
   with product_sales_cte as (
select p.product_key,product_name,category,subcategory,cost,
customer_key,order_number,order_date,sales_amount,quantity
from dim_products p
join fact_sales s on s.product_key = p.product_key
where order_date is not null )
   /* 
        2) segment product by revenue (high performance-midum range - low )
   */
 ,product_performance as ( select distinct(product_key), product_name,
 category, subcategory ,
  count(distinct(order_number))as total_orders,count(distinct(customer_key))as customer_number,
   sum(isnull(sales_amount,0))as total_sales,
   sum(isnull(quantity,0))as total_quantity,
   min(order_date) as first_order_date    ,  
   max(order_date) last_order_date,
   datediff(month,min(order_date),max(order_date) ) life_span
  from product_sales_cte
  group by product_name,product_key, category, subcategory 
  )
  select *
  ,case when total_sales >= 50000 then 'high performance'
       when total_sales >= 30000 then 'medium'
       else 'low'
   end product_performance,
   datediff(month,last_order_date,getdate()) as recency   ,       ---- recency 
    case when total_orders = 0 then 0
      else total_sales / total_orders 
    end as avg_order_revenue                                   --- AOR avg order revenue
    , case when life_span = 0 then total_sales
             else  total_sales / life_span
             end avg_monthly_revenue     --- avg monthly revenue
   from product_performance;
   go 
   -- all the results from the view
   select * from product_report