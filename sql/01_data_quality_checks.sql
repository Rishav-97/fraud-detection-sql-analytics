-- ============================================================
-- Project: Fraud Detection SQL Analytics
-- File: 01_data_quality_checks.sql
-- Description: Data quality and integrity checks before analysis.
--              To be run after data load and before any analysis.
-- ============================================================

-- Check 1: Row counts for all tables
SELECT 'dim_customers' AS table_name, COUNT(*) AS row_count FROM dim_customers
UNION ALL
SELECT 'dim_accounts', COUNT(*) FROM dim_accounts
UNION ALL
SELECT 'dim_merchants', COUNT(*) FROM dim_merchants
UNION ALL
SELECT 'dim_devices', COUNT(*) FROM dim_devices
UNION ALL
SELECT 'fact_transactions', COUNT(*) FROM fact_transactions
UNION ALL
SELECT 'fact_fraud_investigations', COUNT(*) FROM fact_fraud_investigations;

-- Check 2: Duplicate transaction IDs - Expected result: 0
SELECT
    COUNT(*) - COUNT(DISTINCT transaction_id) AS duplicate_transaction_ids
FROM fact_transactions;

-- Check 3: Orphan records - Transactions with no matching account
-- Expected result: 0
SELECT
    COUNT(*) AS orphan_transactions
FROM fact_transactions t
LEFT JOIN dim_accounts a
    ON t.account_id = a.account_id
WHERE a.account_id IS NULL;

-- Check 4: Missing values in critical columns
SELECT
    SUM(CASE WHEN transaction_id IS NULL THEN 1 ELSE 0 END) AS null_transaction_id,
    SUM(CASE WHEN account_id IS NULL THEN 1 ELSE 0 END) AS null_account_id,
    SUM(CASE WHEN amount_gbp IS NULL THEN 1 ELSE 0 END) AS null_amount,
    SUM(CASE WHEN transaction_timestamp IS NULL THEN 1 ELSE 0 END) AS null_timestamp,
    SUM(CASE WHEN is_fraud IS NULL THEN 1 ELSE 0 END) AS null_fraud_flag
FROM fact_transactions;

-- Check 5: Negative or zero amounts - Expected result: 0
SELECT
    COUNT(*) AS invalid_amount_rows
FROM fact_transactions
WHERE amount_gbp <= 0;

-- Check 6: Fraud flag values - Expected values: 0 and 1 only
SELECT
    is_fraud,
    COUNT(*) AS record_count
FROM fact_transactions
GROUP BY is_fraud;

-- Check 7: Date range validation
SELECT
    MIN(transaction_timestamp) AS earliest_transaction,
    MAX(transaction_timestamp) AS latest_transaction,
    COUNT(DISTINCT DATE(transaction_timestamp)) AS distinct_days
FROM fact_transactions;
