-- =====================================================================
-- ShopSphere E-Commerce DBMS | 02_seed_data.sql
-- Sample data (fictional) for testing and demo
-- =====================================================================
USE shopsphere;

INSERT INTO customers (first_name,last_name,email,phone,city,state,created_at) VALUES
('Aarav','Sharma','aarav.sharma@example.com','9800000001','Kolkata','West Bengal','2025-01-10 10:00:00'),
('Priya','Das','priya.das@example.com','9800000002','Howrah','West Bengal','2025-01-15 11:30:00'),
('Rohan','Mehta','rohan.mehta@example.com','9800000003','Mumbai','Maharashtra','2025-02-01 09:15:00'),
('Sneha','Iyer','sneha.iyer@example.com','9800000004','Chennai','Tamil Nadu','2025-02-12 14:20:00'),
('Vikram','Singh','vikram.singh@example.com','9800000005','Delhi','Delhi','2025-03-05 16:45:00'),
('Ananya','Roy','ananya.roy@example.com','9800000006','Kolkata','West Bengal','2025-03-18 12:00:00'),
('Karan','Patel','karan.patel@example.com','9800000007','Ahmedabad','Gujarat','2025-04-02 18:10:00'),
('Meera','Nair','meera.nair@example.com','9800000008','Kochi','Kerala','2025-04-20 08:30:00'),
('Arjun','Reddy','arjun.reddy@example.com','9800000009','Hyderabad','Telangana','2025-05-07 13:00:00'),
('Ishita','Ghosh','ishita.ghosh@example.com','9800000010','Durgapur','West Bengal','2025-05-25 17:25:00');

INSERT INTO categories (name, parent_category_id) VALUES
('Electronics',NULL),('Books',NULL),('Fashion',NULL),('Home & Kitchen',NULL);
INSERT INTO categories (name, parent_category_id) VALUES
('Mobiles',1),('Laptops',1),('Computer Science Books',2),('Men Clothing',3);

INSERT INTO suppliers (name,contact_email,city) VALUES
('TechWorld Distributors','sales@techworld.example.com','Bengaluru'),
('BookBazaar Pvt Ltd','orders@bookbazaar.example.com','Kolkata'),
('StyleHub Traders','contact@stylehub.example.com','Mumbai'),
('HomeEase Supplies','hello@homeease.example.com','Pune');

INSERT INTO products (name,category_id,supplier_id,price,stock_qty) VALUES
('Smartphone X1 128GB',5,1,18999.00,50),
('Smartphone Pro Max 256GB',5,1,54999.00,20),
('Student Laptop 14" i5',6,1,45999.00,15),
('Gaming Laptop 15" RTX',6,1,89999.00,8),
('Wireless Earbuds',1,1,2499.00,100),
('Introduction to Algorithms',7,2,899.00,40),
('Database System Concepts',7,2,749.00,35),
('Operating System Concepts',7,2,699.00,30),
('Clean Code',7,2,549.00,25),
('Computer Networks (Tanenbaum)',7,2,799.00,3),
('Cotton T-Shirt (Pack of 3)',8,3,799.00,200),
('Slim Fit Jeans',8,3,1499.00,80),
('Non-stick Cookware Set',4,4,2299.00,40),
('Electric Kettle 1.5L',4,4,899.00,60),
('Mixer Grinder 750W',4,4,3499.00,25),
('USB-C Fast Charger 65W',1,1,1299.00,90),
('Mechanical Keyboard',1,1,3299.00,45),
('Gaming Mouse',1,1,1199.00,70),
('Formal Shirt',8,3,1099.00,0),
('Air Fryer 4L',4,4,5999.00,12);

INSERT INTO orders (customer_id,order_date,status) VALUES
(1,'2025-06-03 10:20:00','DELIVERED'),(2,'2025-06-10 12:05:00','DELIVERED'),
(3,'2025-06-18 15:40:00','DELIVERED'),(1,'2025-07-02 09:10:00','DELIVERED'),
(4,'2025-07-09 19:30:00','DELIVERED'),(5,'2025-07-21 11:00:00','DELIVERED'),
(6,'2025-08-04 14:15:00','DELIVERED'),(2,'2025-08-12 16:50:00','SHIPPED'),
(7,'2025-08-25 10:45:00','DELIVERED'),(1,'2025-09-05 13:25:00','DELIVERED'),
(8,'2025-09-14 18:00:00','CANCELLED'),(9,'2025-09-28 20:10:00','PAID'),
(3,'2025-10-06 09:55:00','DELIVERED'),(10,'2025-10-19 11:35:00','PENDING'),
(6,'2025-11-02 15:00:00','PAID');

INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES
(1,1,1,18999.00),(1,5,1,2499.00),
(2,6,1,899.00),(2,7,1,749.00),(2,9,1,549.00),
(3,3,1,45999.00),(3,17,1,3299.00),
(4,16,2,1299.00),(4,18,1,1199.00),
(5,13,1,2299.00),(5,14,1,899.00),
(6,2,1,54999.00),(6,5,2,2499.00),
(7,11,2,799.00),(7,12,1,1499.00),
(8,8,1,699.00),(8,6,1,899.00),
(9,15,1,3499.00),(9,20,1,5999.00),
(10,5,1,2499.00),(10,17,1,3299.00),(10,18,1,1199.00),
(11,4,1,89999.00),
(12,1,1,18999.00),(12,16,1,1299.00),
(13,7,1,749.00),(13,8,1,699.00),(13,10,1,799.00),
(14,11,1,799.00),
(15,12,2,1499.00),(15,14,1,899.00);

-- Derive order totals from line items
UPDATE orders o
JOIN (SELECT order_id, SUM(quantity*unit_price) AS t FROM order_items GROUP BY order_id) x
  ON x.order_id = o.order_id
SET o.total_amount = x.t;

-- Payments for every order except PENDING
INSERT INTO payments (order_id,method,amount,status,paid_at)
SELECT order_id,
       ELT(1 + MOD(order_id,4),'UPI','CARD','NETBANKING','COD'),
       total_amount,
       IF(status='CANCELLED','REFUNDED','SUCCESS'),
       order_date
FROM orders WHERE status <> 'PENDING';

INSERT INTO reviews (product_id,customer_id,rating,comment) VALUES
(1,1,5,'Great phone, smooth performance'),(5,1,4,'Good sound quality'),
(6,2,5,'The bible of algorithms'),(7,2,4,'Very detailed'),
(3,3,4,'Perfect for college work'),(17,3,5,'Loving the typing feel'),
(13,4,3,'Average coating quality'),(2,5,5,'Flagship level camera'),
(11,6,4,'Comfortable fabric'),(15,7,4,'Powerful motor'),
(20,7,5,'Healthy cooking made easy'),(8,2,4,'Classic OS textbook'),
(10,3,2,'Printing quality could be better'),(16,1,5,'Charges laptop too!');
