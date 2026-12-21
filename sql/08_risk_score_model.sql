-- ============================================================
-- Project: Fraud Detection SQL Analytics
-- File: 08_risk_score_model.sql
-- Description: Rule-based fraud risk score (0-100).
--              Transparent and auditable - no black box.
--              Top 100 riskiest transactions for manual review.
-- ============================================================

-- Query 1: Risk Score Model
WITH scored_transactions AS (
    SELECT
        t.transaction_id,
        t.transaction_timestamp,
        t.amount_gbp,
        t.channel,
        c.full_name AS customer_name,
        c.risk_segment,
        c.kyc_status,
        m.merchant_name,
        m.merchant_category,
        d.device_type,
        d.is_trusted,
        t.is_international,
        t.is_night_transaction,
        t.is_fraud,
        (
            CASE WHEN c.risk_segment = 'High' THEN 25 ELSE 0 END +
            CASE WHEN c.kyc_status = 'Pending' THEN 20 ELSE 0 END +
            CASE WHEN d.is_trusted = FALSE THEN 20 ELSE 0 END +
            CASE WHEN t.is_night_transaction = 1 THEN 15 ELSE 0 END +
            CASE WHEN t.is_international = 1 THEN 10 ELSE 0 END +
            CASE WHEN t.amount_gbp > 1000 THEN 10 ELSE 0 END
        ) AS risk_score
    FROM fact_transactions t
    JOIN dim_accounts a
        ON t.account_id = a.account_id
    JOIN dim_customers c
        ON a.customer_id = c.customer_id
    JOIN dim_merchants m
        ON t.merchant_id = m.merchant_id
    JOIN dim_devices d
        ON t.device_id = d.device_id
)
SELECT
    CASE
        WHEN risk_score >= 70 THEN 'High (70-100) - BLOCK'
        WHEN risk_score >= 40 THEN 'Medium (40-69) - FLAG'
        ELSE 'Low (0-39) - ALLOW'
    END AS risk_band,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_transactions,
    ROUND(SUM(is_fraud) * 100.0 / COUNT(*), 2) AS fraud_rate_pct,
    ROUND(SUM(is_fraud) * 100.0 / SUM(SUM(is_fraud)) OVER (), 2) AS share_of_total_fraud_pct,
    ROUND(SUM(CASE WHEN is_fraud = 1 THEN amount_gbp ELSE 0 END), 2) AS fraud_loss_gbp
FROM scored_transactions
GROUP BY risk_band
ORDER BY fraud_rate_pct DESC;

-- Query 2: Top 100 Riskiest Transactions for Manual Review
WITH scored_transactions AS (
    SELECT
        t.transaction_id,
        t.transaction_timestamp,
        t.amount_gbp,
        t.channel,
        c.full_name AS customer_name,
        c.risk_segment,
        c.kyc_status,
        m.merchant_name,
        m.merchant_category,
        d.device_type,
        d.is_trusted,
        t.is_international,
        t.is_night_transaction,
        t.is_fraud,
        (
            CASE WHEN c.risk_segment = 'High' THEN 25 ELSE 0 END +
            CASE WHEN c.kyc_status = 'Pending' THEN 20 ELSE 0 END +
            CASE WHEN d.is_trusted = FALSE THEN 20 ELSE 0 END +
            CASE WHEN t.is_night_transaction = 1 THEN 15 ELSE 0 END +
            CASE WHEN t.is_international = 1 THEN 10 ELSE 0 END +
            CASE WHEN t.amount_gbp > 1000 THEN 10 ELSE 0 END
        ) AS risk_score
    FROM fact_transactions t
    JOIN dim_accounts a
        ON t.account_id = a.account_id
    JOIN dim_customers c
        ON a.customer_id = c.customer_id
    JOIN dim_merchants m
        ON t.merchant_id = m.merchant_id
    JOIN dim_devices d
        ON t.device_id = d.device_id
)
SELECT *
FROM scored_transactions
ORDER BY risk_score DESC, amount_gbp DESC
LIMIT 100;
