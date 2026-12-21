-- ============================================================
-- Project: Fraud Detection SQL Analytics
-- File: 05_customer_risk_profiling.sql
-- Description: Customer risk profiling by KYC status,
--              risk segment, age group and income band.
-- ============================================================

-- Query 1: Fraud Rate by Customer Risk Segment
SELECT
    c.risk_segment AS risk_segment,
    COUNT(*) AS total_transactions,
    SUM(t.is_fraud) AS fraud_transactions,
    ROUND(SUM(t.is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN t.is_fraud = 1 THEN t.amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp
FROM fact_transactions t
JOIN dim_accounts a
    ON t.account_id = a.account_id
JOIN dim_customers c
    ON a.customer_id = c.customer_id
GROUP BY c.risk_segment
ORDER BY fraud_rate_pct DESC;

-- Query 2: Fraud Rate by KYC Status
SELECT
    c.kyc_status AS kyc_status,
    COUNT(*) AS total_transactions,
    SUM(t.is_fraud) AS fraud_transactions,
    ROUND(SUM(t.is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN t.is_fraud = 1 THEN t.amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp
FROM fact_transactions t
JOIN dim_accounts a
    ON t.account_id = a.account_id
JOIN dim_customers c
    ON a.customer_id = c.customer_id
GROUP BY c.kyc_status
ORDER BY fraud_rate_pct DESC;

-- Query 3: Top 20 Riskiest Customers
SELECT
    c.customer_id,
    c.full_name AS customer_name,
    c.city,
    c.risk_segment,
    c.kyc_status,
    COUNT(*) AS total_transactions,
    SUM(t.is_fraud) AS fraud_transactions,
    ROUND(SUM(t.is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN t.is_fraud = 1 THEN t.amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp,
    ROUND(SUM(t.amount_gbp), 2) AS total_volume_gbp
FROM fact_transactions t
JOIN dim_accounts a
    ON t.account_id = a.account_id
JOIN dim_customers c
    ON a.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    c.full_name,
    c.city,
    c.risk_segment,
    c.kyc_status
HAVING COUNT(*) >= 20 AND SUM(t.is_fraud) >= 3
ORDER BY fraud_loss_gbp DESC
LIMIT 20;
