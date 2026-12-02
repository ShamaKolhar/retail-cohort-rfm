-- Build a clean table of real product purchases by identified customers
DROP TABLE IF EXISTS clean_transactions;

CREATE TABLE clean_transactions AS
SELECT
    invoice,
    stock_code,
    TRIM(description)               AS description,
    quantity,
    invoice_date,
    price,
    customer_id::INTEGER            AS customer_id,
    country,
    quantity * price                AS revenue
FROM raw_transactions
WHERE customer_id IS NOT NULL
  AND invoice NOT LIKE 'C%'
  AND quantity > 0
  AND price > 0
  AND stock_code NOT IN ('POST', 'DOT', 'C2', 'M', 'D', 'S', 'BANK CHARGES',
                         'AMAZONFEE', 'CRUK', 'ADJUST', 'TEST001')
  AND stock_code NOT LIKE 'gift%';

  -- Compare row counts and confirm no problems remain
SELECT
    COUNT(*)                                    AS clean_rows,
    COUNT(DISTINCT customer_id)                 AS customers,
    COUNT(DISTINCT invoice)                     AS invoices,
    MIN(invoice_date)                           AS first_date,
    MAX(invoice_date)                           AS last_date,
    ROUND(SUM(revenue)::NUMERIC, 0)             AS total_revenue
FROM clean_transactions;