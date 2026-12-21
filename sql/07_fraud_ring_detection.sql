-- ============================================================
-- Project: Fraud Detection SQL Analytics
-- File: 07_fraud_ring_detection.sql
-- Description: Fraud ring detection using self-join.
--              Finds shared devices, shared merchants and
--              burst patterns across accounts.
-- ============================================================

-- Query 1: Shared Device Rings - Same Device, Different Accounts, Short Window
SELECT
    t1.device_id AS shared_device_id,
    t1.account_id AS account_1,
    t2.account_id AS account_2,
    t1.transaction_timestamp AS txn_1_time,
    t2.transaction_timestamp AS txn_2_time,
    t1.amount_gbp AS amount_1,
    t2.amount_gbp AS amount_2,
    t1.merchant_id AS merchant_1,
    t2.merchant_id AS merchant_2
FROM fact_transactions t1
JOIN fact_transactions t2
    ON t1.device_id = t2.device_id
    AND t1.account_id < t2.account_id
    AND ABS(EXTRACT(EPOCH FROM (t2.transaction_timestamp - t1.transaction_timestamp))) <= 3600
WHERE t1.is_fraud = 1 OR t2.is_fraud = 1
ORDER BY t1.transaction_timestamp DESC
LIMIT 50;

-- Query 2: Fraud Ring Summary - Devices with High Fraud Concentration
WITH device_fraud AS (
    SELECT
        device_id,
        COUNT(*) AS total_transactions,
        SUM(is_fraud) AS fraud_transactions,
        COUNT(DISTINCT account_id) AS distinct_accounts,
        ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
        SUM(CASE WHEN is_fraud = 1 THEN amount_gbp ELSE 0 END) AS fraud_loss_gbp
    FROM fact_transactions
    GROUP BY device_id
    HAVING COUNT(*) >= 10 AND SUM(is_fraud) >= 3
)
SELECT
    df.device_id,
    d.device_type,
    d.operating_system,
    df.distinct_accounts,
    df.total_transactions,
    df.fraud_transactions,
    df.fraud_rate_pct,
    df.fraud_loss_gbp
FROM device_fraud df
JOIN dim_devices d
    ON df.device_id = d.device_id
ORDER BY df.fraud_loss_gbp DESC
LIMIT 20;

-- Query 3: Monthly Fraud Trend
SELECT
    DATE_TRUNC('month', transaction_timestamp) AS fraud_month,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_transactions,
    ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN is_fraud = 1 THEN amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp
FROM fact_transactions
GROUP BY fraud_month
ORDER BY fraud_month;
