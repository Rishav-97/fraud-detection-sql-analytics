-- ============================================================
-- Project: Fraud Detection SQL Analytics
-- File: 04_merchant_risk_analysis.sql
-- Description: Merchant category and individual merchant risk.
--              Identifies high-risk merchants for monitoring.
-- ============================================================

-- Query 1: Fraud Rate by Merchant Category
SELECT
    m.merchant_category AS category,
    COUNT(*) AS total_transactions,
    SUM(t.is_fraud) AS fraud_transactions,
    ROUND(SUM(t.is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN t.is_fraud = 1 THEN t.amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp,
    ROUND(AVG(CASE WHEN t.is_fraud = 1 THEN t.amount_gbp END), 2) AS avg_fraud_amount_gbp
FROM fact_transactions t
JOIN dim_merchants m
    ON t.merchant_id = m.merchant_id
GROUP BY m.merchant_category
ORDER BY fraud_rate_pct DESC;

-- Query 2: Top 20 Riskiest Merchants (Minimum 500 Transactions)
SELECT
    m.merchant_id,
    m.merchant_name,
    m.merchant_category,
    m.merchant_country,
    m.risk_rating,
    COUNT(*) AS total_transactions,
    SUM(t.is_fraud) AS fraud_transactions,
    ROUND(SUM(t.is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN t.is_fraud = 1 THEN t.amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp
FROM fact_transactions t
JOIN dim_merchants m
    ON t.merchant_id = m.merchant_id
GROUP BY
    m.merchant_id,
    m.merchant_name,
    m.merchant_category,
    m.merchant_country,
    m.risk_rating
HAVING COUNT(*) >= 500
ORDER BY fraud_rate_pct DESC
LIMIT 20;

-- Query 3: International vs Domestic Transactions
SELECT
    CASE WHEN t.is_international = 1 THEN 'International' ELSE 'Domestic' END AS transaction_type,
    COUNT(*) AS total_transactions,
    SUM(t.is_fraud) AS fraud_transactions,
    ROUND(SUM(t.is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(CASE WHEN t.is_fraud = 1 THEN t.amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp
FROM fact_transactions t
GROUP BY transaction_type
ORDER BY fraud_rate_pct DESC;
