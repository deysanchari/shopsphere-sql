-- =====================================================================
-- ShopSphere E-Commerce DBMS | 05_triggers.sql
-- Business rules enforced at the database level
-- =====================================================================
USE shopsphere;
DROP TRIGGER IF EXISTS trg_item_check_stock;
DROP TRIGGER IF EXISTS trg_item_after_insert;
DROP TRIGGER IF EXISTS trg_order_cancel_restock;

DELIMITER $$

-- 1) Reject an item if there is not enough stock
CREATE TRIGGER trg_item_check_stock
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    DECLARE v_stock INT;
    SELECT stock_qty INTO v_stock FROM products WHERE product_id = NEW.product_id FOR UPDATE;
    IF v_stock < NEW.quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock for requested quantity';
    END IF;
END$$

-- 2) Reduce stock, write audit log, and keep order total in sync
CREATE TRIGGER trg_item_after_insert
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products SET stock_qty = stock_qty - NEW.quantity WHERE product_id = NEW.product_id;
    INSERT INTO inventory_log (product_id, change_qty, reason)
    VALUES (NEW.product_id, -NEW.quantity, CONCAT('SALE order #', NEW.order_id));
    UPDATE orders SET total_amount = total_amount + (NEW.quantity * NEW.unit_price)
    WHERE order_id = NEW.order_id;
END$$

-- 3) When an order is cancelled, return items to stock
CREATE TRIGGER trg_order_cancel_restock
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF NEW.status = 'CANCELLED' AND OLD.status <> 'CANCELLED' THEN
        UPDATE products p
        JOIN order_items oi ON oi.product_id = p.product_id AND oi.order_id = NEW.order_id
        SET p.stock_qty = p.stock_qty + oi.quantity;

        INSERT INTO inventory_log (product_id, change_qty, reason)
        SELECT product_id, quantity, CONCAT('CANCEL order #', NEW.order_id)
        FROM order_items WHERE order_id = NEW.order_id;
    END IF;
END$$

DELIMITER ;
