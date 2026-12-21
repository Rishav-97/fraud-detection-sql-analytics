-- ============================================================
-- Project: Fraud Detection SQL Analytics
-- File: 06_device_and_channel_analysis.sql
-- Description: Device and channel risk. Detects device sharing
--              and untrusted device usage.
-- ============================================================

-- Query 1: Fraud Rate by Device Type
SELECT
    d.device_type AS device_type,
    COUNT(*) AS total_transactions,
    SUM(t.is_fraud) AS fraud_transactions,
    ROUND(SUM(t.is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN t.is_fraud = 1 THEN t.amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp
FROM fact_transactions t
JOIN dim_devices d
    ON t.device_id = d.device_id
GROUP BY d.device_type
ORDER BY fraud_rate_pct DESC;

-- Query 2: Trusted vs Untrusted Device
SELECT
    CASE WHEN d.is_trusted = TRUE THEN 'Trusted Device' ELSE 'Untrusted Device' END AS device_trust_status,
    COUNT(*) AS total_transactions,
    SUM(t.is_fraud) AS fraud_transactions,
    ROUND(SUM(t.is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN t.is_fraud = 1 THEN t.amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp
FROM fact_transactions t
JOIN dim_devices d
    ON t.device_id = d.device_id
GROUP BY device_trust_status
ORDER BY fraud_rate_pct DESC;

-- Query 3: Devices Used by Multiple Customers - Fraud Ring Signal
SELECT
    d.device_id,
    d.device_type,
    d.operating_system,
    COUNT(DISTINCT a.customer_id) AS distinct_customers_using_device,
    COUNT(*) AS total_transactions,
    SUM(t.is_fraud) AS fraud_transactions,
    ROUND(SUM(t.is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct
FROM fact_transactions t
JOIN dim_devices d
    ON t.device_id = d.device_id
JOIN dim_accounts a
    ON t.account_id = a.account_id
GROUP BY d.device_id, d.device_type, d.operating_system
HAVING COUNT(DISTINCT a.customer_id) >= 3
ORDER BY distinct_customers_using_device DESC, fraud_rate_pct DESC
LIMIT 20;
