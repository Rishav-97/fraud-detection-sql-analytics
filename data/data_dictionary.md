# Data Dictionary

## dim_customers (25,000 rows)

| Column | Type | Description |
| :--- | :--- | :--- |
| customer_id | VARCHAR(20) | Primary Key - Unique customer identifier |
| full_name | VARCHAR(100) | Customer full name |
| date_of_birth | DATE | Customer date of birth |
| country | VARCHAR(50) | Country of residence |
| city | VARCHAR(50) | City of residence |
| kyc_status | VARCHAR(50) | Verified / Pending / Enhanced Due Diligence |
| risk_segment | VARCHAR(20) | Low / Medium / High - Assigned at onboarding |
| onboarding_date | DATE | Date customer joined |
| annual_income_gbp | DECIMAL(12,2) | Annual income in GBP |

## dim_accounts (32,000 rows)

| Column | Type | Description |
| :--- | :--- | :--- |
| account_id | VARCHAR(20) | Primary Key - Unique account identifier |
| customer_id | VARCHAR(20) | Foreign Key to dim_customers |
| account_type | VARCHAR(20) | Current / Savings / Business / Joint |
| currency | CHAR(3) | Account currency, default GBP |
| opened_date | DATE | Account opening date |
| status | VARCHAR(30) | Active / Closed / Frozen |

## dim_merchants (1,800 rows)

| Column | Type | Description |
| :--- | :--- | :--- |
| merchant_id | VARCHAR(20) | Primary Key - Unique merchant identifier |
| merchant_name | VARCHAR(100) | Merchant business name |
| merchant_category | VARCHAR(50) | Electronics / Travel / Grocery / Jewellery / etc. |
| merchant_country | VARCHAR(50) | Merchant country |
| risk_rating | VARCHAR(20) | Low / Medium / High / Prohibited |
| is_high_risk_jurisdiction | BOOLEAN | TRUE if merchant is in high-risk jurisdiction |

## dim_devices (40,000 rows)

| Column | Type | Description |
| :--- | :--- | :--- |
| device_id | VARCHAR(20) | Primary Key - Unique device identifier |
| customer_id | VARCHAR(20) | Foreign Key to dim_customers |
| device_type | VARCHAR(20) | Mobile / Desktop / Tablet |
| operating_system | VARCHAR(20) | iOS / Android / Windows / macOS |
| first_seen_date | DATE | First time device was seen |
| is_trusted | BOOLEAN | TRUE if device is trusted |

## fact_transactions (500,000 rows)

| Column | Type | Description |
| :--- | :--- | :--- |
| transaction_id | VARCHAR(20) | Primary Key - Unique transaction identifier |
| account_id | VARCHAR(20) | Foreign Key to dim_accounts |
| merchant_id | VARCHAR(20) | Foreign Key to dim_merchants |
| device_id | VARCHAR(20) | Foreign Key to dim_devices |
| transaction_timestamp | TIMESTAMP | Date and time of transaction |
| amount_gbp | DECIMAL(12,2) | Transaction amount in GBP |
| channel | VARCHAR(30) | Card Present / E-Commerce / ATM / Bank Transfer / Mobile App |
| is_international | INT | 1 if international transaction, else 0 |
| is_night_transaction | INT | 1 if transaction between 00:00 - 05:00, else 0 |
| is_fraud | INT | 1 if confirmed fraud, else 0 - Target variable |

## fact_fraud_investigations

| Column | Type | Description |
| :--- | :--- | :--- |
| investigation_id | VARCHAR(20) | Primary Key |
| transaction_id | VARCHAR(20) | Foreign Key to fact_transactions |
| investigator_name | VARCHAR(100) | Assigned investigator |
| investigation_outcome | VARCHAR(50) | Confirmed Fraud / False Positive / Under Review |
| loss_recovered_gbp | DECIMAL(12,2) | Amount recovered |
| investigation_closed_date | DATE | Date investigation closed |
