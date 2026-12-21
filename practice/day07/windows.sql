CREATE OR REPLACE TABLE orders (customer VARCHAR, order_date DATE, amount INTEGER);
INSERT INTO orders VALUES
  ('ana','2024-01-05',100), ('ana','2024-02-10',60), ('ana','2024-03-15',40),
  ('bruno','2024-01-20',200), ('bruno','2024-03-01',100),
  ('carla','2024-02-02',120);

WITH numbered AS (
  SELECT
    customer, 
    order_date, 
    amount, 
    ROW_NUMBER() OVER (PARTITION BY customer ORDER BY order_date) AS order_num
  FROM orders
)
SELECT customer, order_date, amount
FROM numbered
WHERE order_num = 1;


SELECT
  customer,
  order_date,
  amount,
  ROUND(amount * 1.0 / SUM(amount) OVER (PARTITION BY customer), 2) AS share
FROM orders
ORDER BY customer, order_date;