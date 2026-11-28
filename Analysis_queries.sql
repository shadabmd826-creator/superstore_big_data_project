-- =====================================================================
-- MADSC102 Final Exam – Superstore Project
-- SQL analysis on the cleaned (silver) Delta table in Databricks
-- Table: workspace.superstore_project.silver_superstore
-- =====================================================================


-- Q1 – Sales and profit by category
-- Question: Which product category earns the most?
-- Finding: Furniture has high sales (742K) but only ~2.5% profit margin.
SELECT category,
       ROUND(SUM(sales), 2)  AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM workspace.superstore_project.silver_superstore
GROUP BY category
ORDER BY total_profit DESC;


-- Q2 – Profit and discount by sub-category
-- Question: Which sub-categories lose money, and do they have high discounts?
-- Finding: Tables (-17.7K), Bookcases (-3.5K) and Supplies (-1.2K) lose money.
SELECT category,
       sub_category,
       ROUND(SUM(sales), 2)    AS total_sales,
       ROUND(SUM(profit), 2)   AS total_profit,
       ROUND(AVG(discount), 2) AS avg_discount
FROM workspace.superstore_project.silver_superstore
GROUP BY category, sub_category
ORDER BY total_profit ASC;


-- Q3 – Profit by discount level
-- Question: Does a bigger discount mean less profit?
-- Finding: Discounts above 20% create losses (about -135K in total);
--          every sale with more than 40% discount lost money.
SELECT CASE
         WHEN discount = 0                        THEN '1. No discount'
         WHEN discount > 0   AND discount <= 0.2  THEN '2. Up to 20%'
         WHEN discount > 0.2 AND discount <= 0.4  THEN '3. 21-40%'
         WHEN discount > 0.4                      THEN '4. Over 40%'
       END                                        AS discount_level,
       COUNT(*)                                   AS number_of_sales,
       ROUND(SUM(profit), 2)                      AS total_profit,
       ROUND(AVG(profit_margin), 3)               AS avg_margin,
       SUM(CASE WHEN is_loss THEN 1 ELSE 0 END)   AS loss_making_sales
FROM workspace.superstore_project.silver_superstore
GROUP BY discount_level
ORDER BY discount_level;


-- Q4 – Sales and profit by year
-- Question: How did the business develop over time?
-- Finding: Sales +51% and profit +89% from 2014 to 2017 (small sales dip in 2015).
SELECT order_year,
       COUNT(DISTINCT order_id)           AS number_of_orders,
       ROUND(SUM(sales), 2)               AS total_sales,
       ROUND(SUM(profit), 2)              AS total_profit,
       ROUND(SUM(profit) / SUM(sales), 3) AS profit_margin
FROM workspace.superstore_project.silver_superstore
GROUP BY order_year
ORDER BY order_year ASC;
