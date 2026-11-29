# Superstore Sales & Profit Analysis – Big Data Project

**MADSC102 – Unlocking the Power of Big Data | Final Exam (Term 1)**
**Author:** Mohammed Shadab (26065434) · **Lecturer:** Hachem Sfar · **Platform:** Databricks (Free Edition)

## 1. Project goal
The Superstore is growing, but is every sale profitable? This project builds an end-to-end big data workflow
on Databricks to find out **what earns money, what loses money, and why**.

## 2. Data source
- **Kaggle – Superstore dataset** (CSV, 9,994 rows, 21 columns): https://www.kaggle.com/datasets/vivek468/superstore-dataset-final
- One row = one product in a customer order (2014–2017): order and ship dates, region, category, sub-category, sales, quantity, discount, profit.
- Ingestion option: **B – Kaggle CSV**.

## 3. Architecture (medallion: bronze → silver → gold)

```
Kaggle CSV → [Upload] → bronze_superstore (raw Delta table)
           → [PySpark cleaning notebook] → silver_superstore (clean Delta table)
           → SQL analysis · PySpark exploration · Databricks dashboard
```

| Layer | Table | Content |
|---|---|---|
| Bronze | `workspace.superstore_project.bronze_superstore` | raw upload, unchanged |
| Silver | `workspace.superstore_project.silver_superstore` | cleaned data, 9,994 rows, 26 columns |
| Gold | dashboard dataset `superstore_data` | silver + `discount_level` column for reporting |

## 4. Steps

### 4.1 Ingestion
CSV uploaded with Databricks "Add data" → Delta table `bronze_superstore`. Dates were detected as `date`;
`postal_code` was kept as text so leading zeros are not lost.

### 4.2 Cleaning & preparation – [`01_clean_superstore.ipynb`](01_clean_superstore.ipynb) (PySpark)
| Step | Check / action | Result |
|---|---|---|
| Quality checks | empty cells, duplicate rows, unique Row IDs | 0 · 0 · 9,994 unique |
| Logical checks | ship date before order date, quantity ≤ 0, sales ≤ 0, discount outside 0–1 | all 0 |
| Loss check | sales with negative profit | **1,871 (≈19%)**, kept as a business insight |
| Rename | all columns to snake_case (e.g. `Order Date` → `order_date`) | 21 columns |
| New columns | `shipping_days`, `order_year`, `order_month`, `profit_margin`, `is_loss` | 26 columns |
| Storage | saved as Delta table `silver_superstore` | 9,994 rows |

### 4.3 SQL analysis – [`Analysis_queries.sql`](Analysis_queries.sql)
| Query | Question | Key finding |
|---|---|---|
| Q1 | Which category earns the most? | Furniture sells €742K but earns only ≈2.5% margin (Technology and Office Supplies ≈17%) |
| Q2 | Which sub-categories lose money? | Tables (−€17.7K), Bookcases (−€3.5K), Supplies (−€1.2K) |
| Q3 | Does a bigger discount mean less profit? | Discounts above 20% lose ≈€135K; **all 933 sales with >40% discount lost money** |
| Q4 | How did the business develop? | 2014→2017: sales +51%, profit +89%, orders +74% |

### 4.4 Notebook exploration – [`02_explore_superstore.ipynb`](02_explore_superstore.ipynb) (PySpark)
- **Summary statistics:** typical sale ≈€230, but up to €22,638 (skewed); single sales range from −€6,600 to +€8,400 profit.
- **Profit by region:** West has the best margin (14.9%), Central the weakest (7.9%).
- **Discount by region:** Central gives 24% average discount (West 10.9%); about 1 in 3 Central sales lose money.
- **Correlation:** discount vs profit margin = **−0.86** (very strong negative relationship).

### 4.5 Dashboard – [`Dashboard.pdf`](Dashboard.pdf)
Databricks AI/BI dashboard with **filters** (year, region, category, sub-category), **KPI counters**
(total sales €2.3M, total profit €286.4K, 5,009 orders) and **4 charts**:
1. Sales up 51% and profit almost doubled (2014–2017)
2. Tables and Bookcases lose money
3. Discounts above 20% turn profit into losses
4. Central gives the highest discounts

### 4.6 Bonus – Machine learning: predicting loss-making sales – [`03_ml_loss_prediction.ipynb`](03_ml_loss_prediction.ipynb)
- **Model:** decision tree classifier (PySpark MLlib, max depth 4), 80/20 train/test split.
- **Target:** `is_loss`. **Inputs:** discount, quantity, sales, category, sub-category, region, segment, ship mode. Profit and profit margin were **excluded to avoid data leakage**.
- **Results on unseen data:** accuracy **94.5%** (baseline 80.1%), AUC **0.93**; catches **83%** of loss-making sales, and 89% of its warnings are correct.
- **Feature importance:** discount **0.91**, sub-category 0.08; region 0 → Central's losses come from its higher discounts.

## 5. Conclusions & recommendations
1. The business is **healthy and growing** (sales +51%, profit +89%).
2. **Discounts above 20% destroy profit.** → Cap standard discounts at 20%.
3. **Tables and Bookcases** are the main loss-makers. → Review their pricing and discounts.
4. **Central** discounts the most and has the lowest margin. → Start the discount review there.

*Note: these are associations found in historical data, not proof of cause; other factors (e.g. product mix) may also play a role.*

## 6. Repository contents
| File | Description |
|---|---|
| `01_clean_superstore.ipynb` | ingestion check, cleaning, feature engineering, silver table |
| `02_explore_superstore.ipynb` | PySpark exploration, correlation, charts |
| `Analysis_queries.sql` | 4 SQL analysis queries with findings |
| `Dashboard.pdf` | export of the published Databricks dashboard |
| `03_ml_loss_prediction.ipynb` | bonus: decision tree predicting loss-making sales |

## 7. How to reproduce
1. Download the Kaggle CSV and upload it in Databricks (Add data) as `workspace.superstore_project.bronze_superstore`.
2. Run `01_clean_superstore.ipynb` → creates `silver_superstore`.
3. Run the queries in `Analysis_queries.sql` and the notebook `02_explore_superstore.ipynb`.
4. Build the dashboard on `SELECT *, CASE … END AS discount_level FROM silver_superstore` (see Q3 for the CASE logic).
