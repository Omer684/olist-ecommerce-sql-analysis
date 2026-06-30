# Olist E-Commerce SQL Analysis

An end-to-end SQL analysis of a real Brazilian e-commerce marketplace, covering ~100,000 orders across customers, products, sellers, payments, and reviews. Built to practice and demonstrate analyst-level SQL: multi-table joins, aggregations, window functions, CTEs, and cohort/RFM customer segmentation.

## Dataset

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — Kaggle

The dataset contains real, anonymized order data from Olist, a Brazilian e-commerce marketplace, spanning 2016–2018. It's split across 8 relational CSV files covering orders, customers, products, sellers, payments, and reviews.

## Tech Stack

- MySQL 8.0 (MySQL Workbench)
- SQL: joins, CTEs, window functions (`RANK()`, `LAG()`, `NTILE()`, `SUM() OVER`), conditional aggregation

## Entity-Relationship Diagram

![ER Diagram](olist-ecommerce-sql-analysis/images/ER%20DIAGRAM.png)

## Project Structure

```
olist-ecommerce-sql-analysis/
│
├── sql/
│   ├── tables setup.sql       -- schema creation, data types, indexes
│   └── analysis queries.sql   -- all 13 analysis queries
│
├── images/
│   ├── ER DIAGRAM.png
│   ├── Top_sales_by_moonth.jpeg
│   ├── RFM_segmentation.jpeg
│   ├── Cohort_retention.jpeg
│   ├── Avg_review_score.jpeg
│   └── New_vs_old_customers.jpeg
│
└── README.md
```

## Setup / Reproduction

1. Download the dataset CSVs from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
2. Run `sql/tables setup.sql` to create the schema, tables (with correct data types), and indexes
3. Load each CSV into its corresponding table using `LOAD DATA INFILE` (or MySQL Workbench's Table Data Import Wizard)
4. Run the queries in `sql/analysis queries.sql`

## Analysis Overview

The project answers 13 business questions, organized in increasing complexity:

**Foundational (joins, aggregation)**
1. Total sales by month
2. Top 10 customers by total spend
3. Top 10 product categories by revenue
4. Average order value by customer state
5. Order count and revenue by payment type

**Intermediate (conditional logic, subqueries)**
6. Percentage of orders delivered late vs. on-time, by month
7. Average review score by seller (sellers with 10+ orders)
8. New vs. repeat customers — revenue split

**Advanced (window functions, CTEs)**
9. Month-over-month revenue growth %
10. Running total of revenue by month
11. Product ranking within category by revenue
12. Cohort retention analysis
13. RFM (Recency, Frequency, Monetary) customer segmentation

## Key Findings

- **Revenue trend**: Monthly revenue shows clear growth from late 2016 through 2018, with [your specific observation — e.g. "a peak around November 2017, possibly tied to Black Friday seasonality"].
- **Payment behavior**: Credit card is the dominant payment method by both order volume and revenue, followed by boleto (a common Brazilian bank-slip payment method).
- **Delivery performance**: [your % late figure] of delivered orders arrived after their estimated delivery date, concentrated in [any month/pattern you noticed].
- **Customer loyalty**: The large majority of customers are one-time buyers — repeat customers make up a small share of the customer base but contribute a disproportionate share of revenue, which is typical for marketplace platforms.
- **RFM segmentation**: Segmenting customers by recency, frequency, and monetary value surfaces a small "Champions" segment along with a much larger "At Risk" / "Lost" group — useful for prioritizing retention efforts.

*(Replace the bracketed notes above with your actual numbers once you pull them from your query results — this is the part that makes the analysis feel real rather than templated.)*

## Sample Visuals

**Top categories by revenue**
![Top sales by month](olist-ecommerce-sql-analysis/images/Top_sales_by_moonth.jpeg)

**RFM Segmentation**
![RFM Segmentation](olist-ecommerce-sql-analysis/images/RFM_segmentation.jpeg)

**Cohort Retention**
![Cohort Retention](olist-ecommerce-sql-analysis/images/Cohort_retention.jpeg)

## Notes on Data Cleaning

- One malformed row in `order_reviews` (unescaped characters in free-text review content) was skipped during import using `LOAD DATA ... IGNORE`.
- Blank date and numeric fields in the raw CSVs (e.g. undelivered orders with no delivery date) were converted to `NULL` during import rather than left as empty strings, to keep `DATETIME`/`INT` columns valid.
- Indexes were added on all join and filter columns (`order_id`, `customer_id`, `product_id`, `seller_id`) to keep multi-table queries performant on ~100K+ row tables.

## Author

[Your name] — built as part of self-directed SQL practice for data analyst roles.]=
