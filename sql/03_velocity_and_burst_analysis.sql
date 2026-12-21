-- ============================================================
-- Project: Fraud Detection SQL Analytics
-- File: 03_velocity_and_burst_analysis.sql
-- Description: Velocity checks using window functions.
--              Detects burst behaviour - multiple transactions
--              from same account in short time windows.
-- ============================================================

-- Query 1: Velocity - Transactions per Account per Hour
WITH hourly_velocity AS (
    SELECT
        account_id,
        DATE_TRUNC('hour', transaction_timestamp) AS txn_hour,
        COUNT(*) AS txn_count_in_hour,
        SUM(amount_gbp) AS total_amount_in_hour,
        SUM(is_fraud) AS fraud_count_in_hour
    FROM fact_transactions
    GROUP BY account_id, DATE_TRUNC('hour', transaction_timestamp)
)
SELECT
    txn_count_in_hour AS transactions_in_1_hour,
    COUNT(*) AS number_of_account_hours,
    SUM(fraud_count_in_hour) AS fraud_transactions,
    ROUND(SUM(fraud_count_in_hour) * 100.0 / SUM(txn_count_in_hour), 2) AS fraud_rate_pct
FROM hourly_velocity
GROUP BY txn_count_in_hour
ORDER BY txn_count_in_hour;

-- Query 2: Top 20 Highest Velocity Accounts
WITH hourly_velocity AS (
    SELECT
        account_id,
        DATE_TRUNC('hour', transaction_timestamp) AS txn_hour,
        COUNT(*) AS txn_count_in_hour,
        SUM(amount_gbp) AS total_amount_in_hour,
        SUM(is_fraud) AS fraud_count_in_hour
    FROM fact_transactions
    GROUP BY account_id, DATE_TRUNC('hour', transaction_timestamp)
)
SELECT
    hv.account_id,
    c.full_name AS customer_name,
    hv.txn_hour,
    hv.txn_count_in_hour,
    hv.total_amount_in_hour,
    hv.fraud_count_in_hour
FROM hourly_velocity hv
JOIN dim_accounts a
    ON hv.account_id = a.account_id
JOIN dim_customers c
    ON a.customer_id = c.customer_id
WHERE hv.txn_count_in_hour >= 5
ORDER BY hv.txn_count_in_hour DESC, hv.total_amount_in_hour DESC
LIMIT 20;

-- Query 3: Night Transactions vs Day Transactions
SELECT
    CASE
        WHEN EXTRACT(HOUR FROM transaction_timestamp) BETWEEN 0 AND 5 THEN 'Night (00:00 - 05:00)'
        ELSE 'Day (05:00 - 00:00)'
    END AS time_period,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_transactions,
    ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN is_fraud = 1 THEN amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp
FROM fact_transactions
GROUP BY time_period
ORDER BY fraud_rate_pct DESC;
