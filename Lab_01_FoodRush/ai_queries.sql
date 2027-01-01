-- 24ADI008 Data Engineering
-- Exercise 6: AI-assisted SQL query generation
-- Name: Nitheeswaran M
-- Roll Number: 24BAD079

-- AI-1: Average delivery time per restaurant city
-- Verification: PASSED

SELECT r.city,
       ROUND(AVG(o.delivery_minutes), 1) AS avg_delivery_minutes
FROM orders o
JOIN restaurants r
    ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'DELIVERED'
GROUP BY r.city
ORDER BY r.city;


-- AI-2: Top three customers by total spend
-- Verification: PASSED

SELECT c.customer_id,
       c.name AS customer,
       SUM(ot.order_amount) AS total_spend
FROM customers c
JOIN order_totals ot
    ON c.customer_id = ot.customer_id
WHERE ot.status = 'DELIVERED'
GROUP BY c.customer_id, c.name
ORDER BY total_spend DESC, c.customer_id
LIMIT 3;


-- AI-3: Percentage of rated orders per payment mode
-- Verification: PASSED

SELECT payment_mode,
       ROUND(
           100.0 * COUNT(customer_rating) / COUNT(*),
           1
       ) AS rated_percentage
FROM orders
WHERE status = 'DELIVERED'
GROUP BY payment_mode
ORDER BY payment_mode;