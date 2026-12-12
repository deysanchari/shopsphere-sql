-- =====================================================================
-- ShopSphere E-Commerce DBMS | 08_demo_transactions.sql
-- End-to-end demo of procedures + triggers
-- =====================================================================
USE shopsphere;

-- 1. Place a new order for customer 2 (Priya)
CALL sp_create_order(2, @oid);
CALL sp_add_item(@oid, 5, 2);     -- 2 x Wireless Earbuds
CALL sp_add_item(@oid, 9, 1);     -- 1 x Clean Code
SELECT * FROM orders WHERE order_id = @oid;            -- total auto-calculated by trigger
SELECT product_id, name, stock_qty FROM products WHERE product_id IN (5,9);  -- stock reduced

-- 2. Pay for it
CALL sp_pay_order(@oid, 'UPI');
SELECT * FROM vw_order_summary WHERE order_id = @oid;

-- 3. Cancel it -> stock restored + payment refunded
CALL sp_cancel_order(@oid);
SELECT product_id, name, stock_qty FROM products WHERE product_id IN (5,9);
SELECT * FROM inventory_log ORDER BY log_id DESC LIMIT 6;

-- 4. Error handling demos (each of these should fail with a clear message)
-- CALL sp_create_order(@oid2) ... uncomment one at a time:
-- CALL sp_create_order(999, @x);              -- Customer does not exist
-- CALL sp_add_item(1, 5, 1);                  -- order 1 is not PENDING
-- CALL sp_create_order(1, @o); CALL sp_add_item(@o, 19, 1);   -- out of stock (Formal Shirt, qty 0)

-- 5. Loyalty tier function
SELECT customer_id, first_name, fn_customer_tier(customer_id) AS tier FROM customers;

-- 6. Low-stock alert
SELECT * FROM vw_low_stock;
