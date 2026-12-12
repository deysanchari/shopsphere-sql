-- =====================================================================
-- ShopSphere E-Commerce DBMS | 07_indexes_and_optimization.sql
-- Index design + EXPLAIN to prove the improvement
-- =====================================================================
USE shopsphere;

-- Baseline: look at the plan BEFORE adding indexes
EXPLAIN SELECT * FROM orders WHERE customer_id = 1 AND status = 'DELIVERED';
EXPLAIN SELECT * FROM orders WHERE order_date BETWEEN '2025-07-01' AND '2025-09-30';

-- Note: InnoDB already indexes PKs, UNIQUE keys and FK columns.
-- Add composite / covering indexes for the most common access patterns:
CREATE INDEX idx_orders_cust_status ON orders (customer_id, status);
CREATE INDEX idx_orders_date        ON orders (order_date);
CREATE INDEX idx_products_cat_price ON products (category_id, price);
CREATE INDEX idx_log_product_time   ON inventory_log (product_id, logged_at);

-- Re-run: 'type' should change from ALL (full scan) to ref/range on larger data
EXPLAIN SELECT * FROM orders WHERE customer_id = 1 AND status = 'DELIVERED';
EXPLAIN SELECT * FROM orders WHERE order_date BETWEEN '2025-07-01' AND '2025-09-30';
