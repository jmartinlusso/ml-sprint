CREATE OR REPLACE VIEW  orders AS SELECT * FROM 'data/olist/olist_orders_dataset.csv';
CREATE OR REPLACE VIEW  customers AS SELECT * FROM 'data/olist/olist_customers_dataset.csv';
CREATE OR REPLACE VIEW  order_payments AS SELECT * FROM 'data/olist/olist_order_payments_dataset.csv';



WITH count_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(*) AS n
    FROM orders AS o JOIN customers AS c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    ROUND(AVG(CASE WHEN n >= 2 THEN 1 ELSE 0 END), 3) * 100 AS repeat_rate
FROM count_orders
