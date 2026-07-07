## Author

**Madhulata Mukkamala**
Senior Healthcare Business Analyst | Transitioning into Data Analytics & Technology Roles

**Project**

Task 4- Task 4: SQL for Data Analysis ( FAST DELIVERY AGENT REVIEWS)


# Fast Delivery Agent Reviews – SQL Analysis Project

A MySQL project analyzing customer reviews for four Indian quick-commerce delivery companies (Zepto, Blinkit, JioMart, Swiggy Instamart). The project covers database design, data cleaning/normalization, and 18 business-driven SQL queries covering filtering, aggregation, joins, subqueries, views, and indexing.

## Project Overview

| | |
|---|---|
| **Database** | `FastDeliveryDB` (MySQL) |
| **Source data** | `Fast_Delivery_Agent_Reviews.csv` (5,000 customer reviews) |
| **Tables** | `delivery_agents`, `staging_reviews` |
| **View** | `delivery_company_summary` |
| **Tool** | MySQL Workbench |

## Repository Contents

```
├── SQL.sql                                  # Full schema, cleaning, and 18 analysis queries
├── Fast_Delivery_Updated_Database.xlsx      # Exported table/view data (3 sheets)
├── delivery__agents_table_view.csv          # Raw export: delivery_agents
├── Staging_reviews_table_view.csv           # Raw export: staging_reviews (5,000 rows)
├── delivery_company_summary_table_view.csv  # Raw export: summary view
└── README.md
```

## Database Schema (ERD)

```
delivery_agents                     staging_reviews
─────────────────                   ─────────────────────────
agent_id (PK)  ────────────────┐    review_id (PK)
agent_name UNIQUE               └──▶ agent_id (FK)
city                                 rating
vehicle_type                         review_text
experience_years                     delivery_time_min
joining_date                         location
                                     order_type
                                     customer_feedback_type
                                     price_range
                                     discount_applied
                                     product_availability
                                     agent_name
```

- **One-to-many** relationship: one `delivery_agent` → many `staging_reviews`, enforced via `fk_agent` foreign key on `agent_id`.
- `staging_reviews` was deduplicated and reloaded, then `agent_id` was backfilled by joining on `agent_name` to guarantee referential integrity.

## Data Cleaning & Normalization Steps

1. Created normalized `delivery_agents` (company master data) and `staging_reviews` (transactional review data) tables.
2. Checked for duplicate rows using `GROUP BY` + `HAVING COUNT(*) > 1` and validated row counts with `COUNT(DISTINCT CONCAT(...))`.
3. Reloaded review data and mapped each review to its delivery agent via `agent_name`, then populated the `agent_id` foreign key with an `UPDATE ... INNER JOIN`.
4. Verified zero `NULL` values remained in `agent_id` after the join.

## Business Queries (Q1–Q18)

| # | Business Requirement | Technique |
|---|---|---|
| Q1 | List all delivery companies alphabetically with city, vehicle type, experience, joining date | `SELECT` / `ORDER BY` |
| Q2 | Count of customer reviews by location | Aggregation |
| Q3 | Combine company info with review details | `JOIN` |
| Q4 | Reviews rated above the overall average rating | Subquery |
| Q5 | Reusable summary of total reviews & average rating per company | `VIEW` |
| Q6 | Speed up searches by location | `INDEX` |
| Q7 | Compare average ratings by vehicle type | `JOIN` + Aggregation |
| Q8 | Total reviews received by each company | `JOIN` + Aggregation |
| Q9 | Deliveries completed in under 30 minutes | `WHERE` filter |
| Q10 | Review counts & average rating by feedback category | Aggregation |
| Q11 | Best performing company by average rating | `ORDER BY` + `LIMIT` |
| Q12 | Average delivery time by company | `JOIN` + Aggregation |
| Q13 | Review volume by order type | Aggregation |
| Q14 | Distribution of product availability | Aggregation |
| Q15 | Frequency of discount usage | Aggregation |
| Q16 | Average rating by location | Aggregation |
| Q17 | Top 10 longest deliveries | `ORDER BY` + `LIMIT` |
| Q18 | Companies rated above the overall average | Subquery + `HAVING` |

## Key Results

**Company summary** (from `delivery_company_summary` view):

| Company | City | Vehicle | Total Reviews | Avg. Rating |
|---|---|---|---|---|
| Swiggy Instamart | Chennai | Scooter | 1,250 | **3.05** |
| Blinkit | Bangalore | Bike | 1,250 | 3.00 |
| JioMart | Mumbai | Scooter | 1,250 | 2.99 |
| Zepto | Hyderabad | Bike | 1,250 | 2.98 |

- Reviews are evenly distributed across all four companies (1,250 each, 5,000 total).
- Swiggy Instamart has the highest average customer rating; Zepto the lowest — though all four are closely clustered around ~3.0.

## How to Run

1. Open `SQL.sql` in MySQL Workbench.
2. Execute top-to-bottom — this drops/recreates `FastDeliveryDB`, builds both tables, cleans and backfills the data, then runs Q1–Q18 in order.
3. Query the `delivery_company_summary` view directly for the performance report:
   ```sql
   SELECT * FROM delivery_company_summary;
   ```

## Tech Stack

- MySQL 8 / MySQL Workbench
- SQL: DDL, DML, joins, subqueries, aggregate functions, views, indexing


