-- ============================================================
-- Project: Fraud Detection SQL Analytics
-- File: 02_fraud_overview.sql
-- Description: Overall fraud rate, total loss and fraud
--              performance by channel. 5-table join.
-- ============================================================

-- Query 1: Overall Fraud Overview
SELECT
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS total_fraud_transactions,
    ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(amount_gbp), 2) AS total_volume_gbp,
    ROUND(SUM(CASE WHEN is_fraud = 1 THEN amount_gbp ELSE 0 END), 2) AS total_fraud_loss_gbp,
    ROUND(AVG(CASE WHEN is_fraud = 1 THEN amount_gbp END), 2) AS avg_fraud_amount_gbp,
    ROUND(AVG(CASE WHEN is_fraud = 0 THEN amount_gbp END), 2) AS avg_legitimate_amount_gbp
FROM fact_transactions;

-- Query 2: Fraud Rate by Channel
SELECT
    t.channel AS channel,
    COUNT(*) AS total_transactions,
    SUM(t.is_fraud) AS fraud_transactions,
    ROUND(SUM(t.is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN t.is_fraud = 1 THEN t.amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp,
    ROUND(AVG(CASE WHEN t.is_fraud = 1 THEN t.amount_gbp END), 2) AS avg_fraud_amount_gbp
FROM fact_transactions t
JOIN dim_accounts a
    ON t.account_id = a.account_id
JOIN dim_customers c
    ON a.customer_id = c.customer_id
JOIN dim_merchants m
    ON t.merchant_id = m.merchant_id
JOIN dim_devices d
    ON t.device_id = d.device_id
GROUP BY t.channel
ORDER BY fraud_rate_pct DESC;
