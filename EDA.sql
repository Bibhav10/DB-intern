-- Database Exploration
SELECT * FROM sales_data sd; 
-- Dimensions Exploration
SELECT customer_id, customer_name, product_name
FROM sales_data sd
ORDER BY customer_id ASC;
-- Date Exploration
SELECT
MIN(order_date) AS first_order_date,
MAX(order_date) AS last_order_date,
DATEDIFF(MAX(order_date), MIN(order_date)) AS order_range
FROM sales_data;
-- Measure Exploration
SELECT 'Total sales' AS measure_name, SUM(total_amount) AS measure_value FROM sales_data sd 
UNION ALL
SELECT 'Total Quantity', SUM(quantity) FROM sales_data sd 
UNION ALL 
SELECT 'Total nr. Order', COUNT(DISTINCT order_id) FROM sales_data sd 
UNION ALL
SELECT 'Total nr. products', COUNT(product_name) FROM sales_data sd
UNION ALL
SELECT 'Total nr. Customer', COUNT(customer_id) FROM sales_data sd;
-- Magnitude Analysis
SELECT customer_country,
COUNT(customer_id) AS total_customers
FROM sales_data sd
GROUP BY sd.customer_country
ORDER BY total_customers DESC;
-- Ranking Analysis
SELECT sd.customer_name,
SUM(total_amount) total_bought
FROM sales_data sd
GROUP BY customer_name 
ORDER BY total_bought DESC;

