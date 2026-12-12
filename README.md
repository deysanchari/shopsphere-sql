# 🛒 ShopSphere – E-Commerce Database Management System (MySQL)

A fully normalized (3NF) relational database for an online store, built in **MySQL 8**.
It goes beyond basic CRUD: business rules are enforced inside the database using
**constraints, triggers, stored procedures with transactions**, and the data is analysed with
**CTEs and window functions**.

![MySQL](https://img.shields.io/badge/MySQL-8.0-blue) ![SQL](https://img.shields.io/badge/Language-SQL-orange) ![License](https://img.shields.io/badge/License-MIT-green)

---

## ✨ Features

| Area | What's implemented |
|------|--------------------|
| **Schema design** | 9 tables, 3NF, PK/FK, `UNIQUE`, `CHECK`, `ENUM`, self-referencing category tree |
| **Data integrity** | Stock can never go negative, ratings limited to 1-5, one review per customer per product |
| **Triggers** | Stock validation, automatic stock deduction, order-total sync, restock on cancellation, audit log |
| **Stored procedures** | `sp_create_order`, `sp_add_item`, `sp_pay_order`, `sp_cancel_order` with `START TRANSACTION`, `ROLLBACK`, `SIGNAL` error handling |
| **Function** | `fn_customer_tier()` – Bronze / Silver / Gold loyalty tier |
| **Views** | Order summary, product performance, low-stock alerts, customer lifetime value |
| **Analytics** | 12 queries: MoM growth (`LAG`), running totals, `RANK`, `NTILE`, market-basket self-join, anti-joins, `NOT EXISTS` |
| **Optimization** | Composite indexes + `EXPLAIN` before/after comparison |

---

## 🗂️ ER Diagram

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--|{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : "sold as"
    ORDERS ||--o| PAYMENTS : "paid by"
    CATEGORIES ||--o{ PRODUCTS : classifies
    CATEGORIES ||--o{ CATEGORIES : "parent of"
    SUPPLIERS ||--o{ PRODUCTS : supplies
    CUSTOMERS ||--o{ REVIEWS : writes
    PRODUCTS ||--o{ REVIEWS : receives
    PRODUCTS ||--o{ INVENTORY_LOG : "audited in"

    CUSTOMERS { int customer_id PK
                string email UK
                string city }
    PRODUCTS { int product_id PK
               int category_id FK
               int supplier_id FK
               decimal price
               int stock_qty }
    ORDERS { int order_id PK
             int customer_id FK
             enum status
             decimal total_amount }
    ORDER_ITEMS { int order_item_id PK
                  int order_id FK
                  int product_id FK
                  int quantity
                  decimal unit_price }
    PAYMENTS { int payment_id PK
               int order_id FK
               enum method
               enum status }
    REVIEWS { int review_id PK
              int rating }
    INVENTORY_LOG { int log_id PK
                    int change_qty
                    string reason }
```

---

## 📁 Project Structure

```
shopsphere-sql-dbms/
├── sql/
│   ├── 01_schema.sql                 # database + tables + constraints
│   ├── 02_seed_data.sql              # sample data
│   ├── 03_views.sql                  # reporting views
│   ├── 04_procedures_functions.sql   # transactional procedures + function
│   ├── 05_triggers.sql               # business-rule triggers
│   ├── 06_analytics_queries.sql      # 12 analytical queries
│   ├── 07_indexes_and_optimization.sql
│   └── 08_demo_transactions.sql      # end-to-end demo
├── docs/
│   └── design_notes.md               # normalization & design decisions
├── run_all.sh                        # one-command setup
├── LICENSE
└── README.md
```

---

## 🚀 Getting Started

**Requirements:** MySQL 8.0+ (or MySQL Workbench / XAMPP with MySQL 8)

```bash
git clone https://github.com/<your-username>/shopsphere-sql-dbms.git
cd shopsphere-sql-dbms

# Option A: one command (Linux/Mac/Git Bash)
./run_all.sh root

# Option B: run manually, in order
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_seed_data.sql
mysql -u root -p < sql/03_views.sql
mysql -u root -p < sql/04_procedures_functions.sql
mysql -u root -p < sql/05_triggers.sql

# Then explore
mysql -u root -p shopsphere < sql/06_analytics_queries.sql
mysql -u root -p shopsphere < sql/08_demo_transactions.sql
```

> In MySQL Workbench: open each file and click ⚡ Execute, in the numbered order.

---

## 🔍 Sample Usage

```sql
-- Place an order using stored procedures (stock + total are updated by triggers)
CALL sp_create_order(2, @oid);
CALL sp_add_item(@oid, 5, 2);      -- 2 x Wireless Earbuds
CALL sp_pay_order(@oid, 'UPI');

-- Cancel it: stock restored, payment refunded, audit trail written
CALL sp_cancel_order(@oid);

-- Insufficient stock is rejected at the database level:
CALL sp_create_order(1, @o);
CALL sp_add_item(@o, 19, 1);       -- ERROR: Insufficient stock for requested quantity
```

**Example analytics query – month-over-month revenue growth**

```sql
WITH monthly AS (
    SELECT DATE_FORMAT(order_date,'%Y-%m') AS month, SUM(total_amount) AS revenue
    FROM orders WHERE status <> 'CANCELLED' GROUP BY 1
)
SELECT month, revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month) * 100, 2) AS growth_pct
FROM monthly;
```

---

## 🧠 Concepts Demonstrated

`DDL/DML` · `Primary & Foreign Keys` · `Normalization (1NF-3NF)` · `JOINs (inner, left, self, anti)` ·
`Subqueries & CTEs` · `Window Functions (RANK, NTILE, LAG, SUM OVER)` · `Views` · `Stored Procedures` ·
`User-defined Functions` · `Triggers` · `Transactions (ACID)` · `Row locking (FOR UPDATE)` ·
`Indexing & Query Optimization (EXPLAIN)` · `Error handling (SIGNAL / RESIGNAL)`

---

## 🔮 Future Improvements
- Role-based access control (`CREATE ROLE`, `GRANT`) for admin / analyst / customer users
- Table partitioning for `orders` by year
- A Python/Flask or Node.js REST API on top of this database
- Dockerfile with `docker-compose` for one-click setup

## 👩‍💻 Author
**Sanchari Dey** – B.Tech CSE

## 📄 License
MIT – free to use for learning.
