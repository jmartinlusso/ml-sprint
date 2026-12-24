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
FROM count_orders;

DESCRIBE orders;
DESCRIBE customers;
DESCRIBE order_payments;

WITH payments_per_order AS (
    SELECT 
        order_id,  
        SUM(payment_value) AS total_payment
    FROM order_payments
    GROUP BY 1
),
customer_clv AS (
    SELECT
        c.customer_unique_id,
        MAX(c.customer_state) AS customer_state,
        COUNT(*) AS n_orders,
        SUM(ppo.total_payment) AS clv,
        MIN(o.order_purchase_timestamp) AS first_purchase,
        MAX(o.order_purchase_timestamp) AS last_purchase
    FROM orders AS o 
        JOIN customers AS c             ON o.customer_id = c.customer_id
        JOIN payments_per_order AS ppo  ON o.order_id = ppo.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
ranked AS (
    SELECT 
        customer_unique_id,
        customer_state,
        clv,
        DENSE_RANK() OVER (PARTITION BY customer_state ORDER BY clv DESC) AS state_rank,
        AVG(clv) OVER (PARTITION BY customer_state) AS state_avg_clv,
        n_orders
    FROM customer_clv
)
SELECT
    customer_unique_id,
    customer_state,
    ROUND(clv, 2) AS clv,
    state_rank,
    ROUND(state_avg_clv, 2) AS state_avg_clv,
    n_orders
FROM ranked
WHERE state_rank <= 3
ORDER BY customer_state, state_rank;
