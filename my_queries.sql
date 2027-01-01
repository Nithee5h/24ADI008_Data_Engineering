-- 24ADI008 Lab 1 · Exercise 2: My Answers
-- Name: Nitheeswaran M   Roll number: 24BAD079

-- Q1 Revenue per restaurant (delivered orders only), highest first
SELECT r.name AS restaurant,
       COUNT(*) AS orders,
       SUM(ot.order_amount) AS revenue
FROM restaurants AS r
JOIN order_totals AS ot
    ON ot.restaurant_id = r.restaurant_id
WHERE ot.status = 'DELIVERED'
GROUP BY r.restaurant_id, r.name
ORDER BY revenue DESC, r.name;

-- Q2 Loyal customers: 20 or more delivered orders
SELECT c.customer_id, c.name AS customer,
       COUNT(*) AS delivered_orders
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.customer_id
WHERE o.status = 'DELIVERED'
GROUP BY c.customer_id, c.name
HAVING COUNT(*) >= 20
ORDER BY delivered_orders DESC, c.customer_id;

-- Q3 Dishes that were never ordered
SELECT d.dish_id,
       d.dish_name,
       r.name AS restaurant
FROM dishes AS d
JOIN restaurants AS r
    ON r.restaurant_id = d.restaurant_id
LEFT JOIN order_items AS oi
    ON oi.dish_id = d.dish_id
WHERE oi.dish_id IS NULL
ORDER BY d.dish_id;

-- Q4 Average order value by customer segment (use a CTE)
WITH delivered_order_values AS (
    SELECT order_id,
           customer_id,
           order_amount
    FROM order_totals
    WHERE status = 'DELIVERED'
)
SELECT c.segment,
       COUNT(*) AS orders,
       ROUND(AVG(dov.order_amount), 2)
           AS average_order_value
FROM delivered_order_values AS dov
JOIN customers AS c
    ON c.customer_id = dov.customer_id
GROUP BY c.segment
ORDER BY average_order_value DESC, c.segment;

-- Q5 Top 2 dishes by quantity sold within each restaurant (RANK window)
WITH dish_sales AS (
    SELECT r.restaurant_id,
           r.name AS restaurant,
           d.dish_id,
           d.dish_name,
           SUM(oi.qty) AS quantity_sold
    FROM restaurants AS r
    JOIN dishes AS d
        ON d.restaurant_id = r.restaurant_id
    JOIN order_items AS oi
        ON oi.dish_id = d.dish_id
    JOIN orders AS o
        ON o.order_id = oi.order_id
    WHERE o.status = 'DELIVERED'
    GROUP BY r.restaurant_id, r.name,
             d.dish_id, d.dish_name
),
ranked_dishes AS (
    SELECT *,
           RANK() OVER (
               PARTITION BY restaurant_id
               ORDER BY quantity_sold DESC
           ) AS sales_rank
    FROM dish_sales
)
SELECT restaurant,
       dish_name,
       quantity_sold,
       sales_rank
FROM ranked_dishes
WHERE sales_rank <= 2
ORDER BY restaurant, sales_rank, dish_id;

-- Q6 Daily revenue with running total
WITH daily_revenue AS (
    SELECT ot.order_ts::date AS order_date,
           SUM(ot.order_amount) AS revenue
    FROM order_totals AS ot
    WHERE ot.status = 'DELIVERED'
    GROUP BY ot.order_ts::date
)
SELECT order_date, revenue,
       SUM(revenue) OVER (
           ORDER BY order_date
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_revenue
FROM daily_revenue
ORDER BY order_date;

-- Q7 Day-over-day change in order count (LAG)
WITH daily_orders AS (
    SELECT order_ts::date AS order_date,
           COUNT(*) AS order_count
    FROM orders
    GROUP BY order_ts::date
)
SELECT order_date, order_count,
       LAG(order_count) OVER (ORDER BY order_date) AS previous_day_orders,
       order_count - LAG(order_count) OVER (ORDER BY order_date) AS change_from_previous_day
FROM daily_orders
ORDER BY order_date;

-- Q8 Delivery speed bands per vehicle type
SELECT r.vehicle,
       COUNT(*) FILTER (
           WHERE o.delivery_minutes <= 25
       ) AS fast,
       COUNT(*) FILTER (
           WHERE o.delivery_minutes BETWEEN 26 AND 40
       ) AS normal,
       COUNT(*) FILTER (
           WHERE o.delivery_minutes > 40
       ) AS late,
       ROUND(AVG(o.delivery_minutes), 1)
           AS avg_minutes
FROM orders AS o
JOIN riders AS r
    ON r.rider_id = o.rider_id
WHERE o.status = 'DELIVERED'
GROUP BY r.vehicle
ORDER BY avg_minutes, r.vehicle;

-- Q9 Big orders: more than twice the customer's own average order value
SELECT ot.order_id,
       ot.customer_id,
       ot.order_amount
FROM order_totals AS ot
WHERE ot.status = 'DELIVERED'
  AND ot.order_amount > 2 * (
      SELECT AVG(ot2.order_amount)
      FROM order_totals AS ot2
      WHERE ot2.customer_id = ot.customer_id
        AND ot2.status = 'DELIVERED'
  )
ORDER BY ot.order_amount DESC, ot.order_id;

-- Q10 Revenue by city and cuisine with subtotals (ROLLUP)
SELECT r.city, r.cuisine,
       SUM(ot.order_amount) AS revenue
FROM restaurants AS r
JOIN order_totals AS ot ON ot.restaurant_id = r.restaurant_id
WHERE ot.status = 'DELIVERED'
GROUP BY ROLLUP (r.city, r.cuisine)
ORDER BY GROUPING(r.city), r.city, GROUPING(r.cuisine), r.cuisine;

-- C1 (challenge) Busiest hour on weekdays and on weekends
WITH hourly_orders AS (
    SELECT CASE
               WHEN EXTRACT(ISODOW FROM order_ts) IN (6, 7) THEN 'Weekend'
               ELSE 'Weekday'
           END AS day_type,
           EXTRACT(HOUR FROM order_ts)::int AS order_hour,
           COUNT(*) AS order_count
    FROM orders
    GROUP BY day_type, order_hour
),
ranked_hours AS (
    SELECT hourly_orders.*,
           RANK() OVER (
               PARTITION BY day_type
               ORDER BY order_count DESC
           ) AS hour_rank
    FROM hourly_orders
)
SELECT day_type, order_hour, order_count
FROM ranked_hours
WHERE hour_rank = 1
ORDER BY day_type, order_hour;

-- C2 (challenge) Each rider's share of all delivered orders
SELECT r.rider_id,
       r.name AS rider,
       COUNT(*) AS delivered_orders,
       ROUND(
           100.0 * COUNT(*) /
           SUM(COUNT(*)) OVER (),
           1
       ) AS share_percent
FROM riders AS r
JOIN orders AS o
    ON o.rider_id = r.rider_id
WHERE o.status = 'DELIVERED'
GROUP BY r.rider_id, r.name
ORDER BY delivered_orders DESC, r.rider_id;