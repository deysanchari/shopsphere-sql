-- =====================================================================
-- ShopSphere E-Commerce DBMS | 04_procedures_functions.sql
-- Stored procedures (with transactions + error handling) and a function
-- =====================================================================
USE shopsphere;
DROP PROCEDURE IF EXISTS sp_create_order;
DROP PROCEDURE IF EXISTS sp_add_item;
DROP PROCEDURE IF EXISTS sp_pay_order;
DROP PROCEDURE IF EXISTS sp_cancel_order;
DROP FUNCTION  IF EXISTS fn_customer_tier;

DELIMITER $$

-- Start a new empty order for a customer
CREATE PROCEDURE sp_create_order(IN p_customer_id INT, OUT p_order_id INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM customers WHERE customer_id = p_customer_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer does not exist';
    END IF;
    INSERT INTO orders (customer_id) VALUES (p_customer_id);
    SET p_order_id = LAST_INSERT_ID();
END$$

-- Add a product to an order (price is snapshotted; stock is validated by trigger)
CREATE PROCEDURE sp_add_item(IN p_order_id INT, IN p_product_id INT, IN p_qty INT)
BEGIN
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        SELECT status INTO v_status FROM orders WHERE order_id = p_order_id FOR UPDATE;
        IF v_status IS NULL OR v_status <> 'PENDING' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Items can only be added to a PENDING order';
        END IF;

        SELECT price INTO v_price FROM products
        WHERE product_id = p_product_id AND is_active = TRUE;
        IF v_price IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product not available';
        END IF;

        INSERT INTO order_items (order_id, product_id, quantity, unit_price)
        VALUES (p_order_id, p_product_id, p_qty, v_price);
    COMMIT;
END$$

-- Record payment and mark order as PAID
CREATE PROCEDURE sp_pay_order(IN p_order_id INT, IN p_method VARCHAR(20))
BEGIN
    DECLARE v_total DECIMAL(12,2);
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        SELECT total_amount, status INTO v_total, v_status
        FROM orders WHERE order_id = p_order_id FOR UPDATE;

        IF v_status IS NULL OR v_status <> 'PENDING' OR v_total <= 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order is not payable';
        END IF;

        INSERT INTO payments (order_id, method, amount) VALUES (p_order_id, p_method, v_total);
        UPDATE orders SET status = 'PAID' WHERE order_id = p_order_id;
    COMMIT;
END$$

-- Cancel an order (stock restore is handled by trigger trg_order_cancel_restock)
CREATE PROCEDURE sp_cancel_order(IN p_order_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    SELECT status INTO v_status FROM orders WHERE order_id = p_order_id;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order not found';
    ELSEIF v_status IN ('SHIPPED','DELIVERED','CANCELLED') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order can no longer be cancelled';
    END IF;

    UPDATE orders SET status = 'CANCELLED' WHERE order_id = p_order_id;
    UPDATE payments SET status = 'REFUNDED' WHERE order_id = p_order_id;
END$$

-- Loyalty tier from lifetime spend
CREATE FUNCTION fn_customer_tier(p_customer_id INT) RETURNS VARCHAR(10)
READS SQL DATA
BEGIN
    DECLARE v_spend DECIMAL(12,2);
    SELECT COALESCE(SUM(total_amount),0) INTO v_spend
    FROM orders WHERE customer_id = p_customer_id AND status <> 'CANCELLED';

    RETURN CASE WHEN v_spend >= 50000 THEN 'GOLD'
                WHEN v_spend >= 10000 THEN 'SILVER'
                ELSE 'BRONZE' END;
END$$

DELIMITER ;
