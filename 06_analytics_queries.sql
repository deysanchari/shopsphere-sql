-- =====================================================================
-- ShopSphere E-Commerce DBMS | 06_analytics_queries.sql
-- Business questions answered with joins, CTEs, window functions, subqueries
-- =====================================================================
USE shopsphere;

-- Q1. Monthly revenue with month-over-month growth (CTE + LAG)
WITH monthly AS (
    SELECT DATE_FORMAT(order_date,'%Y-%m') AS month, SUM(total_amount) AS revenue
    FROM orders WHERE status <> 'CANCELLED'
    GROUP BY DATE_FORMAT(order_date,'%Y-%m')
)
SELECT month, revenue,
       LAG(revenue) OVER (ORDER BY month) AS prev_month,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month) * 100, 2) AS growth_pct
FROM monthly;

-- Q2. Running (cumulative) revenue
SELECT order_id, order_date, total_amount,
       SUM(total_amount) OVER (ORDER BY order_date, order_id) AS running_revenue
FROM orders WHERE status <> 'CANCELLED';

-- Q3. Top 3 products in every category (RANK within partition)
SELECT * FROM (
    SELECT category, product_name, revenue,
           RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk
    FROM vw_product_performance
) t WHERE rnk <= 3 AND revenue > 0;

-- Q4. Customer segmentation using NTILE on lifetime value (quartiles)
SELECT customer_name, lifetime_value,
       NTILE(4) OVER (ORDER BY lifetime_value DESC) AS spend_quartile,
       fn_customer_tier(customer_id) AS tier
FROM vw_customer_ltv;

-- Q5. Products that were never sold (anti-join)
SELECT p.product_id, p.name
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
WHERE oi.order_item_id IS NULL;

-- Q6. Repeat customers (HAVING)
SELECT customer_name, total_orders, lifetime_value
FROM vw_customer_ltv WHERE total_orders >= 2
ORDER BY lifetime_value DESC;

-- Q7. Market-basket analysis: products frequently bought together (self join)
SELECT p1.name AS product_a, p2.name AS product_b, COUNT(*) AS times_together
FROM order_items a
JOIN order_items b ON a.order_id = b.order_id AND a.product_id < b.product_id
JOIN products p1   ON p1.product_id = a.product_id
JOIN products p2   ON p2.product_id = b.product_id
GROUP BY p1.name, p2.name
HAVING COUNT(*) >= 1
ORDER BY times_together DESC, product_a
LIMIT 10;

-- Q8. State-wise revenue and share of total
SELECT c.state,
       SUM(o.total_amount) AS revenue,
       ROUND(SUM(o.total_amount) * 100 / SUM(SUM(o.total_amount)) OVER (), 2) AS pct_of_total
FROM orders o JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status <> 'CANCELLED'
GROUP BY c.state ORDER BY revenue DESC;

-- Q9. Payment method preference
SELECT method, COUNT(*) AS txns, SUM(amount) AS total_amount
FROM payments WHERE status = 'SUCCESS'
GROUP BY method ORDER BY txns DESC;

-- Q10. Highly rated products (avg rating >= 4) with at least 1 sale (correlated filter)
SELECT product_name, units_sold, avg_rating
FROM vw_product_performance
WHERE avg_rating >= 4 AND units_sold > 0
ORDER BY avg_rating DESC, units_sold DESC;

-- Q11. Customers who bought but never reviewed (NOT EXISTS)
SELECT DISTINCT CONCAT(c.first_name,' ',c.last_name) AS customer
FROM customers c JOIN orders o ON o.customer_id = c.customer_id AND o.status <> 'CANCELLED'
WHERE NOT EXISTS (SELECT 1 FROM reviews r WHERE r.customer_id = c.customer_id);

-- Q12. Average days between consecutive orders per customer (LAG + DATEDIFF)
SELECT customer_id, ROUND(AVG(gap),1) AS avg_days_between_orders
FROM (
    SELECT customer_id,
           DATEDIFF(order_date, LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date)) AS gap
    FROM orders WHERE status <> 'CANCELLED'
) g WHERE gap IS NOT NULL GROUP BY customer_id;
