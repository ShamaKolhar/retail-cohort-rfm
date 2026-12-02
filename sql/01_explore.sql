-- 1. List each column and its data type
SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'raw_transactions';

-- 2. Preview the first 10 rows
SELECT *
FROM raw_transactions
LIMIT 10;

-- 3. Count rows with each data-quality problem
SELECT
    COUNT(*)                                        AS total_rows,
    COUNT(*) FILTER (WHERE customer_id IS NULL)     AS missing_customer,
    COUNT(*) FILTER (WHERE invoice LIKE 'C%')       AS cancelled_invoices,
    COUNT(*) FILTER (WHERE quantity <= 0)           AS zero_or_negative_qty,
    COUNT(*) FILTER (WHERE price <= 0)              AS zero_or_negative_price
FROM raw_transactions;

-- 4. Check overlap between cancelled invoices and negative quantities
SELECT
    COUNT(*) FILTER (WHERE invoice LIKE 'C%' AND quantity < 0)      AS cancelled_and_negative,
    COUNT(*) FILTER (WHERE invoice NOT LIKE 'C%' AND quantity <= 0) AS negative_not_cancelled
FROM raw_transactions;

-- 5. List the most common stock codes that don't start with a digit (possible non-products)
SELECT stock_code, description, COUNT(*) AS n_rows
FROM raw_transactions
WHERE stock_code !~ '^[0-9]'
GROUP BY stock_code, description
ORDER BY n_rows DESC
LIMIT 20;