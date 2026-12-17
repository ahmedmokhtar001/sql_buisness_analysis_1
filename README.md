# sql_buisness_analysis_1
sql server code contains customer and product report.
# 📊 Customer Analytics Report (SQL Server)

An end-to-end **SQL Server** reporting view designed to consolidate key customer metrics, behaviors, and segmentation into a single reusable dataset for business intelligence and decision-making.

---

## 🎯 Project Purpose
This project builds a comprehensive **`customer_report` view** that transforms raw transactional data (`fact_sales`) and customer demographic data (`dim_customers`) into actionable insights. It enables stakeholders to quickly understand customer lifetime value, purchasing frequency, and high-value segments without writing complex queries repeatedly.

---

## ✨ Key Features & Highlights

### 1. Customer Segmentation
Automatically categorizes customers based on tenure (**Lifespan**) and total spend:
* **VIP:** Customers with a lifespan of ≥ 12 months and total spend > $5,000.
* **Regular:** Customers with a lifespan of ≥ 12 months and total spend ≤ $5,000.
* **New:** Customers with a lifespan of < 12 months.

### 2. Demographic Profiling
Groups customers into clear age brackets for targeted marketing analysis:
* `Under 30` | `30–40` | `41–50` | `Above 50`

### 3. Aggregated Customer Metrics
* **Total Orders:** Distinct count of orders placed.
* **Total Spendings:** Cumulative revenue generated per customer.
* **Total Quantity:** Total units purchased.
* **Total Products:** Distinct products bought.
* **Lifespan (Months):** Active relationship duration from first to last order.

### 4. Business KPIs
* **Recency (Months):** Time elapsed since the customer's most recent purchase.
* **Average Order Value (AOV):** Total spendings divided by total orders.
* **Average Monthly Spend:** Monthly revenue contribution (with safe division handling for single-month lifespans).

---

## 🛠️ Tech Stack & SQL Concepts Used
* **Database:** Microsoft SQL Server (T-SQL)
* **Techniques:**
  * Common Table Expressions (**CTEs**) for modular, readable logic.
  * **Joins** (`LEFT JOIN`) to combine dimension and fact tables.
  * **Conditional Logic** (`CASE WHEN`) for dynamic segmentation and edge-case handling.
  * **Date Functions** (`DATEDIFF`, `GETDATE`) for age, lifespan, and recency calculations.
  * **Views** (`CREATE VIEW`) for reusable, production-ready reporting.

---

## 🔍 Sample Analysis Query
Once the `customer_report` view is created, analysts can easily extract insights by age group:
```sql
SELECT 
    age_segment,
    COUNT(customer_key) AS num_customers,
    SUM(spendings) AS total_spendings,
    AVG(avg_monthly_spend) AS avg_monthly_spend,
    AVG(avg_order_value) AS avg_order_value
FROM customer_report
GROUP BY age_segment;
https://github.com/ahmedmokhtar001/sql_buisness_analysis_1/commit/565d28e51ce9ebd0f1e04359dfec2d65f43b1ce3
---------- ------------------    ------------------------         ----------------------------

# 📦 Product Performance Analytics Report (SQL Server)

A modular **SQL Server (T-SQL)** reporting view that consolidates product-level sales performance, customer reach, lifespan, and revenue KPIs from transactional and product catalog data.

---

## 🎯 Project Overview
This project creates the **`product_report` view** on top of **`dim_products`** and **`fact_sales`** to give stakeholders a clear view of how each product performs over time—helping identify top revenue drivers, slow-moving items, and recent sales activity.

---

## ✨ Key Highlights & Metrics

### 1. Revenue Performance Segmentation
Classifies products by total revenue (`total_sales`) into three performance tiers:
* **High Performance:** Total sales `>= 50,000`
* **Mid-Range (`midum` in current query):** Total sales `>= 30,000` and `< 50,000`
* **Low Performance:** Total sales `< 30,000`

### 2. Aggregated Product Metrics
* **Total Orders:** Distinct order count (`COUNT(DISTINCT order_number)`) associated with the product.
* **Customer Number:** Unique customers (`COUNT(DISTINCT customer_key)`) who purchased the product.
* **Total Sales:** Sum of `sales_amount` with `ISNULL(..., 0)` handling.
* **Total Quantity:** Sum of `quantity` sold with `ISNULL(..., 0)` handling.
* **First & Last Order Date:** Earliest and most recent `order_date` recorded.
* **Lifespan (Months):** Duration in months between the first and last order (`DATEDIFF(month, MIN(order_date), MAX(order_date))`).

### 3. Key Performance Indicators (KPIs)
* **Recency (Months):** Months elapsed since the product's last order (`DATEDIFF(month, last_order_date, GETDATE())`).
* **Average Order Revenue (AOR):** Revenue per order (`total_sales / total_orders`, returning `0` when `total_orders = 0`).
* **Average Monthly Revenue:** Monthly revenue rate (`total_sales / life_span`, falling back to `total_sales` when `life_span = 0`).

---

## 🛠️ SQL Techniques Used
* **Common Table Expressions (CTEs):** `product_sales_cte` and `product_performance` to structure data preparation and aggregation cleanly.
* **Joins & Filtering:** Joining `dim_products` with `fact_sales` on `product_key` while filtering for non-null `order_date`.
* **Null & Zero-Division Guards:** `ISNULL()` for null measures and `CASE` expressions to avoid division-by-zero errors.
* **Date & Aggregation Functions:** `MIN()`, `MAX()`, `COUNT(DISTINCT ...)`, `DATEDIFF()`, and `GETDATE()`.
* **Views (`CREATE VIEW`):** Encapsulates the logic so downstream queries can read directly via `SELECT * FROM product_report;`.

---

## 🚀 Sample Query
```sql
SELECT *
FROM product_report;
 [   AVG(avg_order_value) AS avg_order_value]
(https://github.com/ahmedmokhtar001/sql_buisness_analysis_1/blob/main/pic%20for%20product_report.png)
FROM customer_report
GROUP BY age_segment;
