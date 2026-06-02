# Store Sales Analysis — End-to-End Data Analytics Project

A complete data analytics project covering data cleaning, exploratory data analysis, SQL querying, and interactive Power BI dashboards on a 100,000-row Indian retail store dataset.

---

## Project Overview

| Component | Tools Used |
|---|---|
| Data Cleaning | Python, pandas |
| Exploratory Data Analysis | Python, matplotlib, seaborn |
| SQL Analysis | Microsoft SQL Server (MSSQL) |
| Dashboard & Visualisation | Power BI |

**Dataset:** [Store Data — Kaggle](https://www.kaggle.com/datasets/abuhumzakhan/store-data)  
**Records:** 100,000 orders | **Columns:** 25 | **Period:** 2019–2023  
**Domain:** Indian retail — Fast Food, Dairy, Electric Appliances, Furniture, Household Items, Seasonal Fruits & Vegetables

---

---

## Phase 1 — Data Cleaning (Python)

**Raw dataset issues identified and resolved:**

- **Data types:** 4 date columns (`order_date`, `ship_date`, `sales_date`, `date_of_birth`) stored as `object` — converted to `datetime64` using `pd.to_datetime()` with `errors='coerce'`
- **Redundant columns:** `country` column dropped — single value ("India") across all 100,000 rows, zero analytical value
- **Postal code:** Recast from `int64` to `object` — identifier, not a numeric measure
- **Column naming:** All 25 columns renamed to `snake_case` for consistency
- **String cleaning:** Whitespace stripped from all categorical columns
- **Duplicates:** Zero duplicate rows confirmed
- **Missing values:** Zero nulls across all columns — verified both via `.isnull()` and hidden empty string check

**Key structural insight:** `Customer ID` has 100,000 unique values but `Customer Name` has only 690 — the dataset is synthetically generated with recycled customer names. Each row represents a unique, independent transaction.

---

## Phase 2 — Exploratory Data Analysis (Python)

**Summary statistics on key numeric columns:**

| Metric | Sales (₹) | Profit (₹) | Discount | Quantity |
|---|---|---|---|---|
| Mean | 25,084 | 3,755 | 0.25 | 5.5 |
| Min | 100 | 6.52 | 0.00 | 1 |
| Max | 49,999 | 14,563 | 0.50 | 10 |

**Key findings:**

- **Sales–Profit correlation: 0.82** — strong positive relationship. Higher order value is the most reliable predictor of profit.
- **Discount–Profit correlation: -0.27** — each 10% increase in discount reduces mean profit by approximately ₹500, confirmed via bucket analysis:

| Discount Range | Mean Profit (₹) |
|---|---|
| 0–10% | 4,737 |
| 10–20% | 4,254 |
| 20–30% | 3,723 |
| 30–40% | 3,244 |
| 40–50% | 2,748 |

- **Regional profit variance is negligible** — East (₹3,788) vs West (₹3,751), a difference of just ₹37. Region is not a meaningful profit differentiator.
- **Outlier detection (IQR method):** 1,213 orders flagged as profit outliers (~1.2%) — retained as legitimate high-value transactions, not data errors.
- **Orders by year are uniform** (~20,000 per year) — expected for a synthetic dataset.

---

## Phase 3 — SQL Analysis (MSSQL)

12 queries written across three difficulty levels. Full query file in `/sql/queries.sql`.

**Highlights:**

```sql
-- Percentage profit contribution per region
SELECT region,
       SUM(profit) AS total_profit,
       SUM(profit) * 100.0 / (SELECT SUM(profit) FROM store) AS pct_of_total
FROM store
GROUP BY region

-- Top 3 orders per region using window functions
WITH top_orders AS (
    SELECT order_id, region, category_of_goods, profit,
           RANK() OVER (PARTITION BY region ORDER BY profit DESC) AS rnk
    FROM store
)
SELECT * FROM top_orders WHERE rnk <= 3
```

**SQL concepts covered:** aggregations, GROUP BY, subqueries, RANK(), DENSE_RANK(), PARTITION BY, CTEs, running totals with SUM() OVER()

---

## Phase 4 — Power BI Dashboard (4 Pages)

**Page 1 — Sales Overview**
Monthly sales trend line chart (2019–2023), KPI cards for total sales (₹2.51B), total profit (₹375.53M), and average discount (0.25). Year slicer.

**Page 2 — Profitability Analysis**
Average profit by category, average profit by discount bucket (staircase pattern clearly visible), average sales by category. Region slicer.

**Page 3 — Regional & State Performance**
Interactive map of India with sales bubble size by state, profit by region bar chart, category × region profit matrix. Year slicer.

**Page 4 — Product Deep Dive**
Top 10 sub-categories by total sales, treemap of profit by category and sub-category, orders by ship mode. Category slicer.

---

## Key Takeaways

1. **Discount strategy has a measurable cost** — every 10% discount increment costs ~₹500 in mean profit. A discount cap policy would directly improve margins.
2. **Sales value drives profit more than anything else** — with a 0.82 correlation, focusing on higher-value orders is more impactful than regional or category targeting.
3. **No region or category significantly outperforms others** — the business is uniformly distributed, which limits targeted optimisation opportunities but suggests operational consistency.
4. **First Class is the most used shipping mode** — despite being premium. Customer preference leans toward faster delivery even at higher cost.

---

## How to Run

**Python (Jupyter Notebook):**
```bash
pip install pandas matplotlib seaborn
jupyter notebook notebooks/data_cleaning.ipynb
```

**SQL:**
- Import `store_cleaned.csv` into MSSQL via SSMS Import Flat File
- Run queries from `/sql/queries.sql` in SSMS

**Power BI:**
- Open `dashboard/profit_analysis.pbix` in Power BI Desktop
- Refresh data source path if prompted

---

