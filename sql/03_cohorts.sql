-- First purchase month for each customer
SELECT
    customer_id,
    DATE_TRUNC('month', MIN(invoice_date))::DATE AS cohort_month
FROM clean_transactions
GROUP BY customer_id
LIMIT 10;

-- Number of new customers acquired each month
WITH first_purchase AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(invoice_date))::DATE AS cohort_month
    FROM clean_transactions
    GROUP BY customer_id
)
SELECT
    cohort_month,
    COUNT(*) AS new_customers
FROM first_purchase
GROUP BY cohort_month
ORDER BY cohort_month;

-- Customers active in each month since their first purchase, by cohort
WITH first_purchase AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(invoice_date))::DATE AS cohort_month
    FROM clean_transactions
    GROUP BY customer_id
),
activity AS (
    SELECT DISTINCT
        customer_id,
        DATE_TRUNC('month', invoice_date)::DATE AS active_month
    FROM clean_transactions
)
SELECT
    f.cohort_month,
    (EXTRACT(YEAR FROM a.active_month) - EXTRACT(YEAR FROM f.cohort_month)) * 12
      + (EXTRACT(MONTH FROM a.active_month) - EXTRACT(MONTH FROM f.cohort_month)) AS month_number,
    COUNT(DISTINCT a.customer_id) AS active_customers
FROM first_purchase f
JOIN activity a ON a.customer_id = f.customer_id
GROUP BY f.cohort_month, month_number
ORDER BY f.cohort_month, month_number;

-- Monthly cohort retention rates, saved as a view for charting
DROP VIEW IF EXISTS cohort_retention;
CREATE VIEW cohort_retention AS
WITH first_purchase AS (
    SELECT customer_id,
           DATE_TRUNC('month', MIN(invoice_date))::DATE AS cohort_month
    FROM clean_transactions
    GROUP BY customer_id
),
activity AS (
    SELECT DISTINCT customer_id,
           DATE_TRUNC('month', invoice_date)::DATE AS active_month
    FROM clean_transactions
    WHERE invoice_date < '2011-12-01'          -- drop the partial Dec 2011
),
cohort_counts AS (
    SELECT f.cohort_month,
           (EXTRACT(YEAR FROM a.active_month) - EXTRACT(YEAR FROM f.cohort_month)) * 12
             + (EXTRACT(MONTH FROM a.active_month) - EXTRACT(MONTH FROM f.cohort_month)) AS month_number,
           COUNT(DISTINCT a.customer_id) AS active_customers
    FROM first_purchase f
    JOIN activity a ON a.customer_id = f.customer_id
    GROUP BY f.cohort_month, month_number
)
SELECT
    cohort_month,
    month_number,
    active_customers,
    FIRST_VALUE(active_customers) OVER (PARTITION BY cohort_month ORDER BY month_number) AS cohort_size,
    ROUND(100.0 * active_customers
          / FIRST_VALUE(active_customers) OVER (PARTITION BY cohort_month ORDER BY month_number), 1) AS retention_pct
FROM cohort_counts;

SELECT * FROM cohort_retention LIMIT 5;