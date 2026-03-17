# E-Commerce SQL Analytics

This project demonstrates SQL analytics on a simulated e-commerce platform.

The dataset is fully synthetic and was generated programmatically to replicate a realistic transactional environment. The project covers the full analytical workflow: database schema design, data generation, business KPI analysis, and customer and product analytics.

---

## Project Structure

| File | Description |
|---|---|
| `schema.sql` | Table definitions, constraints, and indexes |
| `data_generation.sql` | Synthetic data generation (5 000 users, 100 products, ~8 000+ orders) |
| `core_metrics_layer.sql` | Business KPIs: GMV, Revenue, AOV, LTV, Conversion Rate |
| `product_analytics.sql` | Top products, category performance, ABC analysis |
| `user_analytics.sql` | Cohort retention, cohort LTV, RFM segmentation, LTV by country/device |

---

## Database Schema

![ER Diagram](images/er_diagram.png)



- users — 5 000 registrations over a 12-month window, across 5 countries and 3 device types  
- products — 100 products across 5 categories with randomized pricing  
- orders — ~8 000 orders with statuses: pending, completed, cancelled, refunded
- order_items — line items linking orders to products with quantity and unit price  
- payments — payment records for completed orders only, with 4 payment methods  

---

## Analytical Queries


### core_metrics_layer.sql
 Monthly GMV — gross merchandise value of completed orders per month 
  
 Monthly Revenue — actual payments received per month  
 
 Monthly AOV — average order value for completed orders  
 
 Overall LTV — average revenue per registered user (includes users with zero purchases)  
 
 Conversion Rate — share of registered users who placed at least one completed order  

### product_analytics.sql
Top 10 Products — by revenue, with units sold, order count, and avg revenue per order  

 Category Performance — revenue, avg unit price, and revenue share % per category using window functions  
 
 ABC Analysis — products ranked by cumulative revenue contribution: A = top 80%, B = next 15%, C = bottom 5% 

![ABC Analysis](images/abc.png) 

### user_analytics.sql
 Cohort Retention — monthly retention rate for each registration cohort using EXTRACT() based month diff  
 
 Cohort LTV — cumulative revenue and LTV per user for each cohort over time (window functions)
   
 LTV by Country — total revenue and avg LTV across 5 countries  
 
 LTV by Device — total revenue and avg LTV across mobile, desktop, and tablet  
 
 RFM Segmentation — users scored 1–5 on Recency, Frequency, and Monetary using NTILE(), then labeled: VIP, Loyal, Regular, Risk  

![Cumulative LTV by Cohort](images/cumulative_ltv.png)

![RFM Segmentation](images/rfm.png)

---

## Analytical Techniques Used

The project demonstrates several analytical SQL techniques:

- Window functions
- Cohort analysis
- Cumulative metrics
- Segmentation (RFM)
- ABC product classification
- Aggregation and KPI calculation

---

## Key Insights

 Total revenue over the entire period (13 months) is approximately **7.41M**.
 
The LTV value **(1,583.98)** closely matches the average order value (~1,600), indicating a low repeat purchase frequency: on average, a customer makes **~1** purchase.

 **64.78%** of all users made at least one purchase.
 
 54 out of 100 products generate **80%** of the revenue (ABC analysis).

 The two largest categories (Books and Clothing) account for **50.2%** of total revenue.
 
 For 2025 cohorts, activity declined by the fourth month to **8–12%**.
 
 The USA shows the highest LTV **(1,649.55)**, although Germany contributes higher total revenue.
 
 Tablets have the highest LTV at **1,620.17**.
 
 Desktop users generate the highest total revenue of **2,703,265.05**, driven by the largest audience of **1,688 users**.


---

## Tools Used

- PostgreSQL
- SQL
- Git / GitHub


