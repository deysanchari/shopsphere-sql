-- =====================================================================
-- ShopSphere E-Commerce DBMS | 03_views.sql
-- Reusable views that simplify reporting
-- =====================================================================
USE shopsphere;

-- Order header with customer and payment info
CREATE OR REPLACE VIEW vw_order_summary AS
SELECT o.order_id,
       CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       c.city,
       o.order_date,
       o.status        AS order_status,
       o.total_amount,
       p.method        AS payment_method,
       p.status        AS payment_status
FROM orders o
JOIN customers c      ON c.customer_id = o.customer_id
LEFT JOIN payments p  ON p.order_id    = o.order_id;

-- Units sold, revenue and average rating per product (cancelled orders excluded)
CREATE OR REPLACE VIEW vw_product_performance AS
SELECT pr.product_id,
       pr.name AS product_name,
       cat.name AS category,
       COALESCE(SUM(oi.quantity),0)                AS units_sold,
       COALESCE(SUM(oi.quantity*oi.unit_price),0)  AS revenue,
       ROUND((SELECT AVG(r.rating) FROM reviews r WHERE r.product_id = pr.product_id),2) AS avg_rating
FROM products pr
JOIN categories cat ON cat.category_id = pr.category_id
LEFT JOIN (SELECT oi.* FROM order_items oi
           JOIN orders o ON o.order_id = oi.order_id AND o.status <> 'CANCELLED') oi
       ON oi.product_id = pr.product_id
GROUP BY pr.product_id, pr.name, cat.name;

-- Products that need restocking
CREATE OR REPLACE VIEW vw_low_stock AS
SELECT p.product_id, p.name, p.stock_qty, s.name AS supplier, s.contact_email
FROM products p
JOIN suppliers s ON s.supplier_id = p.supplier_id
WHERE p.stock_qty <= 5 AND p.is_active = TRUE;

-- Customer lifetime value
CREATE OR REPLACE VIEW vw_customer_ltv AS
SELECT c.customer_id,
       CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       COUNT(o.order_id)                    AS total_orders,
       COALESCE(SUM(o.total_amount),0)      AS lifetime_value
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status <> 'CANCELLED'
GROUP BY c.customer_id, customer_name;
