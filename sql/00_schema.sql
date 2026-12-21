-- ============================================================
-- Project: Fraud Detection SQL Analytics
-- File: 00_schema.sql
-- Description: Star Schema for Transaction Fraud Detection
-- ============================================================

DROP TABLE IF EXISTS fact_fraud_investigations;
DROP TABLE IF EXISTS fact_transactions;
DROP TABLE IF EXISTS dim_devices;
DROP TABLE IF EXISTS dim_merchants;
DROP TABLE IF EXISTS dim_accounts;
DROP TABLE IF EXISTS dim_customers;

-- Dimension: Customers
CREATE TABLE dim_customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    country VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    kyc_status VARCHAR(50) NOT NULL
        CHECK (kyc_status IN ('Verified', 'Pending', 'Enhanced Due Diligence')),
    risk_segment VARCHAR(20) NOT NULL
        CHECK (risk_segment IN ('Low', 'Medium', 'High')),
    onboarding_date DATE NOT NULL,
    annual_income_gbp DECIMAL(12,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Dimension: Accounts (One Customer -> Many Accounts)
CREATE TABLE dim_accounts (
    account_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    account_type VARCHAR(20) NOT NULL
        CHECK (account_type IN ('Current', 'Savings', 'Business', 'Joint')),
    currency CHAR(3) NOT NULL DEFAULT 'GBP',
    opened_date DATE NOT NULL,
    status VARCHAR(30) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id)
);

-- Dimension: Merchants
CREATE TABLE dim_merchants (
    merchant_id VARCHAR(20) PRIMARY KEY,
    merchant_name VARCHAR(100) NOT NULL,
    merchant_category VARCHAR(50) NOT NULL,
    merchant_country VARCHAR(50) NOT NULL,
    risk_rating VARCHAR(20) NOT NULL
        CHECK (risk_rating IN ('Low', 'Medium', 'High', 'Prohibited')),
    is_high_risk_jurisdiction BOOLEAN DEFAULT FALSE
);

-- Dimension: Devices
CREATE TABLE dim_devices (
    device_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    device_type VARCHAR(20) NOT NULL,
    operating_system VARCHAR(20),
    first_seen_date DATE,
    is_trusted BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id)
);

-- Fact: Transactions (500,000 Rows)
CREATE TABLE fact_transactions (
    transaction_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20) NOT NULL,
    merchant_id VARCHAR(20) NOT NULL,
    device_id VARCHAR(20) NOT NULL,
    transaction_timestamp TIMESTAMP NOT NULL,
    amount_gbp DECIMAL(12,2) NOT NULL,
    channel VARCHAR(30) NOT NULL
        CHECK (channel IN ('Card Present', 'E-Commerce', 'ATM', 'Bank Transfer', 'Mobile App')),
    is_international INT DEFAULT 0,
    is_night_transaction INT DEFAULT 0,
    is_fraud INT DEFAULT 0,
    FOREIGN KEY (account_id) REFERENCES dim_accounts(account_id),
    FOREIGN KEY (merchant_id) REFERENCES dim_merchants(merchant_id),
    FOREIGN KEY (device_id) REFERENCES dim_devices(device_id)
);

-- Fact: Investigations
CREATE TABLE fact_fraud_investigations (
    investigation_id VARCHAR(20) PRIMARY KEY,
    transaction_id VARCHAR(20) NOT NULL,
    investigator_name VARCHAR(100),
    investigation_outcome VARCHAR(50),
    loss_recovered_gbp DECIMAL(12,2),
    investigation_closed_date DATE,
    FOREIGN KEY (transaction_id) REFERENCES fact_transactions(transaction_id)
);

-- Performance Optimisation: Indexes for Large-Scale Joins
CREATE INDEX idx_txn_timestamp ON fact_transactions(transaction_timestamp);
CREATE INDEX idx_txn_account ON fact_transactions(account_id);
CREATE INDEX idx_txn_fraud ON fact_transactions(is_fraud);
CREATE INDEX idx_txn_amount ON fact_transactions(amount_gbp);
CREATE INDEX idx_account_customer ON dim_accounts(customer_id);
