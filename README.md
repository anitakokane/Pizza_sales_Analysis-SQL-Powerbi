# 🍕 Pizza Sales Analysis — SQL + Power BI

End-to-end sales analysis of a pizza restaurant using SQL for data extraction and Power BI for interactive dashboard visualization — uncovering revenue trends, peak hours, top products, and 8 actionable business strategies.

---

## What I Found


- **Friday is the strongest day** — generates $28.05K alone; Sunday is the weakest
- **Peak hours: 12–1 PM and 5–6 PM** — after 10 PM sales drop to near zero
- **Large pizza drives the most revenue** despite Medium being ordered more frequently
- **3 of the top 5 pizzas are Chicken variants** — Barbecue, California, and Thai Chicken
- **XXL pizza had only 2 orders** in the entire year — clear candidate for menu removal
- **Classic category leads revenue at 26.49%** but all 4 categories are near-equal (23–27%)
- **Small Classic pizza is the volume king** — highest order count, inelastic demand

---

## Dashboard

| Visual | Insight |
|---|---|
| Line chart — Revenue by Hour | Peak at 12 PM, secondary peak 5–6 PM |
| Line chart — Revenue by Day | Friday highest, Sunday lowest |
| Donut chart — Revenue by Category | Classic 26.49%, all categories near-balanced |
| Bar chart — Top 5 Pizzas | Barbecue Chicken leads at $9.1K |
| Column chart — Revenue by Size | Large dominates; XL and XXL negligible |
| Month slicer | Filters entire dashboard dynamically |

---

## SQL Queries Covered

```sql
-- Total revenue
SELECT ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details od JOIN pizzas p ON od.pizza_id = p.pizza_id;

-- Revenue % per category using CTE + window function
WITH category_revenue AS (
    SELECT pt.category, ROUND(SUM(od.quantity * p.price), 2) AS revenue
    FROM order_details od
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.category
)
SELECT category, revenue,
       ROUND(revenue * 100 / SUM(revenue) OVER(), 1) AS pct_of_total
FROM category_revenue ORDER BY revenue DESC;

-- Running total using window function
SELECT o.date,
       ROUND(SUM(od.quantity * p.price), 2) AS daily_revenue,
       ROUND(SUM(SUM(od.quantity * p.price)) OVER (ORDER BY o.date), 2) AS running_total
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY o.date ORDER BY o.date;

-- Rank pizzas by revenue
SELECT pt.name, pt.category,
       ROUND(SUM(od.quantity * p.price), 2) AS revenue,
       RANK() OVER (ORDER BY SUM(od.quantity * p.price) DESC) AS revenue_rank
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name, pt.category;
```

**All 12 queries cover:** JOINs · GROUP BY · HAVING · Subqueries · CTEs · Window Functions (RANK, SUM OVER, RUNNING TOTAL) · Date functions · Aggregations

---

## Business Strategies

| # | Strategy | Impact |
|---|---|---|
| 1 | Launch "Lunch Express" combo 12–2 PM | High revenue |
| 2 | Remove XL & XXL — replace with Family Pack bundle | Cost savings |
| 3 | Sunday "Buy 1 Get 1" campaign | Volume driver |
| 4 | Upsell "Upgrade to Large" at point of order | High margin |
| 5 | Small price increase on Small Classic ($+10–15) | Direct revenue lift |
| 6 | Friday "Payday Special" — promote Chicken pizzas | Margin growth |
| 7 | "Afternoon Deal" 2–4 PM — 20% off to fill dead hours | Idle capacity use |
| 8 | Dedicated "Chicken Lovers" campaign | Long-term margin growth |

---



---

## Project Structure

```
pizza-sales-analysis/
├── pizza_sales_sql.sql          # All 12 SQL queries
├── pizza_sales_dashboard.pbix   # Power BI dashboard file
├── README.md                    # Project documentation
└── dataset/
    ├── orders.csv
    ├── order_details.csv
    ├── pizzas.csv
    └── pizza_types.csv
```

---
