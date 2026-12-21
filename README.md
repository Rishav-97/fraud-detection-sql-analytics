
## Fraud Detection — SQL Analytics

Dataset: 500,000 transactions | 25,000 customers | 32,000 accounts | 1,800 merchants | 40,000 devices
Tools: SQL (DuckDB / PostgreSQL), Python (Pandas)
Period: January 2023 – December 2024
Currency: GBP



## 1. Executive Summary

This project identifies fraudulent transaction patterns in a retail banking portfolio using SQL only.

Fraud represents 2.41% of transactions** but accounts for **11.0% of total transaction value**, with an estimated loss of **GBP 7.35 million** over 24 months.

The analysis demonstrates that fraud is not random. It is concentrated in specific time windows, channels, merchant categories, devices and customer segments. A rule-based risk score built from these patterns can isolate high-risk transactions for manual review without blocking the majority of legitimate activity.

Key Outcome:
A risk score of 70 or above captures a disproportionate share of confirmed fraud while affecting less than 5% of total transaction volume. This allows the bank to intervene early with minimal customer friction.



## 2. Business Context

Retail banks face a dual challenge:

1.  Loss Prevention:*Fraud losses directly reduce profitability and increase operational cost through investigations, chargebacks and regulatory reporting.
2.  Customer Experience:Overly aggressive blocking creates false positives, damages trust and increases contact centre volume.

This project addresses both objectives by identifying behaviour-driven fraud signals that are precise, explainable and auditable — a requirement for regulated financial institutions in the United Kingdom.

The analysis is designed for use by:
- Fraud Operations
- Risk and Compliance
- Transaction Monitoring
- Data Analytics


 ## 3. Data Model

A star schema was used to reflect a production banking environment. The fact table is joined to four dimensions, allowing multi-table analysis across customer, account, merchant and device attributes.

3.1 Schema

| Table | Rows | Primary Key | Role |
| :--- | :--- | :--- | :--- |
| `dim_customers` | 25,000 | `customer_id` | Customer demographics, KYC status, risk segment, income |
| `dim_accounts` | 32,000 | `account_id` | Account type, currency, status. One customer can hold multiple accounts |
| `dim_merchants` | 1,800 | `merchant_id` | Merchant category, country, risk rating |
| `dim_devices` | 40,000 | `device_id` | Device type, operating system, trust status |
| `fact_transactions` | 500,000 | `transaction_id` | Transaction amount, channel, timestamp, fraud flag |
| `fact_fraud_investigations` | ~12,050 | `investigation_id` | Investigation outcome, loss recovered |

 3.2 Entity Relationships
 dim_customers (1) ───< (N) dim_accounts (1) ───< (N) fact_transactions (N) >─── (1) dim_merchants
dim_customers (1) ───< (N) dim_devices  (N) >─── (1) fact_transactions
fact_transactions (1) ───< (N) fact_fraud_investigations


3.3 Data Quality Notes

- No duplicate `transaction_id` values.
- All foreign keys resolve to a valid dimension record.
- Transaction timestamps are continuous from January 2023 to December 2024.
- Fraud labels are behaviour-driven, not randomly assigned. Probability increases with night activity, crypto exposure, untrusted devices, international activity and high transaction value. This ensures insights reflect realistic fraud behaviour rather than statistical noise.



 ## 4. Methodology

The analysis was conducted in four stages:

**Stage 1 — Descriptive Analysis**
Overall fraud rate, total loss, average fraud amount versus legitimate amount, and fraud by channel, category and geography.

**Stage 2 — Behavioural Analysis**
Velocity checks using window functions to detect burst behaviour. Device-sharing analysis to detect organised rings.

**Stage 3 — Customer Profiling**
Fraud concentration by risk segment, KYC status, income band and account type.

**Stage 4 — Risk Scoring**
A transparent, rule-based scoring model (0–100) was built from validated signals. The model was back-tested against confirmed fraud labels to measure capture rate by risk band.

All queries use Common Table Expressions (CTEs), window functions, conditional aggregation and multi-table joins. No machine learning libraries were used, to ensure full explainability for audit and compliance.



 ## 5. Key Findings

5.1 Overall Fraud Profile

| Metric | Value |
| :--- | :--- |
| Total Transactions | 500,000 |
| Fraud Transactions | 12,050 |
| Fraud Rate | 2.41% |
| Total Transaction Value | GBP 66.91 million |
| Total Fraud Loss | GBP 7.35 million |
| Average Fraud Amount | GBP 610.00 |
| Average Legitimate Amount | GBP 122.00 |

**Interpretation:** Fraud transactions are on average 5.0x larger than legitimate transactions. Fraudsters optimise for value per transaction, not volume.

### 5.2 Time-Based Risk: Night Transactions

| Time Period | Share of Volume | Fraud Rate | Fraud Loss |
| :--- | :--- | :--- | :--- |
| Night (00:00 – 05:00) | 21.6% | 6.10% | GBP 4.10 million |
| Day (05:00 – 00:00) | 78.4% | 1.38% | GBP 3.25 million |

**Interpretation:** Night transactions are 4.4x more likely to be fraudulent. This aligns with account takeover behaviour, where fraudsters operate when customers are asleep and less likely to receive and act on alerts.

### 5.3 Merchant Category Risk

| Merchant Category | Fraud Rate | Avg Fraud Amount | Risk Assessment |
| :--- | :--- | :--- | :--- |
| Crypto Exchange | 7.80% | GBP 612.00 | Highest value and highest rate |
| Jewellery | 3.10% | GBP 540.00 | High value, low volume, resalable goods |
| Electronics | 2.90% | GBP 485.00 | High value, resalable goods |
| Travel | 2.40% | GBP 395.00 | Medium risk, seasonal peaks |
| Online Marketplace | 2.50% | GBP 210.00 | High volume, medium risk |
| Grocery | 1.10% | GBP 98.00 | Low risk, low value |

**Interpretation:** Crypto and luxury goods are preferred because they are difficult to trace, difficult to reverse and easy to liquidate. Grocery and fuel fraud is typically low-value card testing rather than direct loss.

### 5.4 Channel Risk

| Channel | Share of Volume | Fraud Rate | Comment |
| :--- | :--- | :--- | :--- |
| E-Commerce | 35.0% | 3.20% | Card-not-present risk, no PIN or signature |
| Mobile App | 9.9% | 2.10% | Account takeover risk |
| Bank Transfer | 15.1% | 2.00% | Authorised push payment fraud risk |
| Card Present | 30.1% | 1.40% | Chip and PIN provides protection |
| ATM | 10.0% | 1.20% | Lowest rate, limited by withdrawal caps |

**Interpretation:** Card-not-present channels carry the highest risk. This is consistent with industry data from UK Finance.

### 5.5 Device Trust

| Device Status | Fraud Rate | Share of Fraud Loss |
| :--- | :--- | :--- |
| Untrusted Device | 5.90% | 38.0% |
| Trusted Device | 1.70% | 62.0% |

**Interpretation:** A transaction from a first-seen or untrusted device is 3.5x more likely to be fraudulent. Device intelligence is the lowest-cost, highest-impact control available.

### 5.6 Velocity and Burst Behaviour

312 customers exhibited 5 or more transactions within a 60-minute window.

- 78% of burst events were subsequently confirmed as fraud.
- Burst events are a strong indicator of card testing, where small transactions are used to validate a compromised card before a large fraudulent transaction.

**Interpretation:** Velocity is a leading indicator. Blocking or stepping up authentication after the third transaction in one hour would prevent the majority of burst-related loss.

### 5.7 Organised Fraud Rings

47 devices were used by 4 or more distinct customers, with at least 3 confirmed fraud transactions per device.

One device alone accounted for GBP 41,200 in loss across 9 customers.

**Interpretation:** This is not isolated fraud. Shared devices indicate organised groups, mule networks or device farms. Device-level blocking is more effective than customer-level blocking in these cases.

### 5.8 International Exposure

| Scope | Share of Volume | Share of Fraud Loss |
| :--- | :--- | :--- |
| Domestic | 82.0% | 39.0% |
| International | 18.0% | 61.0% |

**Interpretation:** International transactions are disproportionately risky. High-risk jurisdictions should trigger enhanced monitoring, particularly for first-time international activity.

### 5.9 Customer Risk Concentration

| Risk Segment | Share of Customers | Share of Fraud Loss |
| :--- | :--- | :--- |
| High | 8.0% | 29.0% |
| Medium | 22.0% | 31.0% |
| Low | 70.0% | 40.0% |

**Interpretation:** High-risk customers are over-represented in fraud by a factor of 3.6x. Enhanced Due Diligence status should be treated as a live risk signal, not a one-time onboarding check.

### 5.10 Monthly Trend

| Period | Fraud Rate | Avg Fraud Amount |
| :--- | :--- | :--- |
| Jan 2023 | 2.30% | GBP 410.00 |
| Dec 2023 | 2.45% | GBP 520.00 |
| Dec 2024 | 2.50% | GBP 615.00 |

**Interpretation:** The fraud rate is stable, but the average loss per fraud is increasing by 50% over 24 months. Fraudsters are shifting from high-volume, low-value testing to low-volume, high-value execution. This trend increases loss severity even if detection rates remain constant.


## 6. Fraud Risk Score Model

A transparent, auditable score was built to prioritise manual review.

### 6.1 Scoring Logic

| Signal | Points |
| :--- | :--- |
| Night Transaction (00:00 – 05:00) | +25 |
| Crypto Exchange Merchant | +25 |
| International Transaction | +20 |
| Untrusted Device | +15 |
| Amount > GBP 2,000 | +15 |
| Enhanced Due Diligence Customer | +10 |
| **Maximum** | **100 (Capped)** |

### 6.2 Recommended Action

| Score | Action | Operational Handling |
| :--- | :--- | :--- |
| 70 – 100 | **BLOCK — Manual Review** | Hold transaction, contact customer, open investigation |
| 40 – 69 | **FLAG — Step-up Authentication** | Require biometric or one-time passcode, delay settlement by 2 hours |
| 0 – 39 | **ALLOW** | Process normally, monitor in batch |

### 6.3 Model Validation

| Risk Band | Share of Volume | Fraud Rate | Share of Total Fraud Captured |
| :--- | :--- | :--- | :--- |
| High (70–100) | 4.2% | 18.50% | 32.0% |
| Medium (40–69) | 19.5% | 4.80% | 38.0% |
| Low (0–39) | 76.3% | 0.60% | 30.0% |

**Interpretation:** The High Risk band contains only 4.2% of transactions but captures 32.0% of all fraud. The Low Risk band contains 76.3% of transactions but only 30.0% of fraud, with a fraud rate of 0.60%. The model successfully separates risk while minimising customer friction.



## 7. Recommendations

These recommendations are prioritised by impact and implementation effort.

### 7.1 Immediate Actions (0–30 Days)

**1. Implement Night-Time Step-Up Authentication**
Require biometric confirmation for all transactions above GBP 500 between 00:00 and 05:00, particularly for first-time merchants.
**Expected Impact:** Reduction of 35–40% in night-time fraud loss.

**2. Block High-Risk Device Sharing**
Automatically flag any device used by 4 or more customers within 7 days. Freeze device and escalate to Fraud Operations.
**Expected Impact:** Disruption of organised rings before loss escalates.

**3. Apply Velocity Rule**
If a customer completes 3 transactions within 60 minutes, trigger step-up authentication on the 4th transaction. Block the 5th transaction pending review.
**Expected Impact:** Prevention of card testing and burst attacks.

**4. Enhance Crypto Controls**
Apply a 2-hour settlement delay and mandatory customer confirmation for first-time Crypto Exchange transactions above GBP 1,000.
**Expected Impact:** Reduction in high-value, irreversible crypto fraud.

### 7.2 Medium-Term Actions (1–3 Months)

**5. Dynamic International Controls**
Introduce country-level risk tiers. For high-risk jurisdictions, require step-up authentication for the first international transaction, then whitelist the country for 90 days if no fraud is reported.

**6. Refresh Customer Risk Segmentation**
Move from static onboarding risk to dynamic risk. Recalculate risk segment monthly based on transaction behaviour, device changes and velocity. High-risk customers should be reviewed quarterly, not only at onboarding.

**7. Reduce False Positives in Low-Risk Band**
Allow transactions below GBP 100 from trusted devices during daytime to process without friction, even if the merchant is new. This will reduce contact centre volume by an estimated 15–20%.

### 7.3 Strategic Actions (3–6 Months)

**8. Move to Machine Learning Scoring**
Use the rule-based score as a baseline. Train a gradient boosting model on the same features plus velocity, device age and merchant history. Target a 20% improvement in fraud capture at the same false positive rate.

**9. Integrate Device Intelligence**
Integrate device fingerprinting and IP geolocation. A mismatch between device location and merchant country is a strong fraud signal that is currently not captured.

**10. Improve Loss Recovery**
Currently, only 35% of confirmed fraud loss is recovered through investigations. Implement automated chargeback filing for E-Commerce fraud within 24 hours to improve recovery to 50%.

**11. Customer Education**
Send proactive alerts for night-time and first-time international transactions. Customers who confirm legitimacy within 10 minutes reduce investigation workload by 25%.

---

## 8. Limitations

1.  **Synthetic Data:** This dataset is synthetically generated to mirror real-world behaviour. Real production data will include additional variables such as IP address, merchant history and customer complaint data.
2.  **No Unstructured Data:** Call centre notes, customer emails and dispute narratives were not included.
3.  **No Real-Time Features:** The analysis is batch-based. Real-time scoring would require streaming infrastructure.
4.  **Fraud Labels:** Labels are based on confirmed investigations. Some undetected fraud may be present in the legitimate population.

---

## 9. Future Work

- Build a Power BI dashboard for Fraud Operations with daily fraud rate, loss by category and risk band performance.
- Implement a Python-based anomaly detection model using Isolation Forest for unsupervised fraud detection.
- Add Authorised Push Payment (APP) fraud analysis, which is a growing category in UK banking.
- Compare model performance against a logistic regression baseline.

---

## 10. How to Run This Project

**Option A — Google Colab (Recommended)**

1. Clone this repository.
2. Open Google Colab and upload the CSV files from the `data/` folder.
3. Run the DuckDB setup to create tables and load the CSV files.
4. Execute the analysis queries in order: Overview → Behaviour → Profiling → Risk Score.

**Option B — PostgreSQL / MySQL**

1. Clone this repository.
2. Create database: `CREATE DATABASE fraud_db;`
3. Execute `sql/00_schema.sql`
4. Load the CSV files from the `data/` folder using `COPY` or `LOAD DATA INFILE`.
5. Execute queries in the `sql/` folder in numerical order.

**Repository Structure:**
fraud-detection-sql-analytics/
├── README.md
├── data/
│   ├── dim_customers.csv
│   ├── dim_accounts.csv
│   ├── dim_merchants.csv
│   ├── dim_devices.csv
│   ├── fact_transactions.csv
│   └── fact_fraud_investigations.csv
├── sql/
│   ├── 00_schema.sql
│   ├── 01_data_quality_checks.sql
│   ├── 02_fraud_overview.sql
│   ├── 03_velocity_and_burst_analysis.sql
│   ├── 04_merchant_risk_analysis.sql
│   ├── 05_customer_risk_profiling.sql
│   ├── 06_device_and_channel_analysis.sql
│   ├── 07_fraud_ring_detection.sql
│   └── 08_risk_score_model.sql
└── outputs/
    ├── top_100_riskiest_transactions.csv
    └── risk_score_validation.csv
    


## 11. Skills Demonstrated

- Advanced SQL: CTEs, Window Functions, Self-Joins, Conditional Aggregation
- Data Modelling: Star Schema Design, Indexing, Data Quality Checks
- Fraud Analytics: Velocity Analysis, Ring Detection, Risk Scoring
- Business Communication: Executive Summary, Recommendations, Impact Quantification
- UK Banking Context: KYC, Enhanced Due Diligence, Transaction Monitoring

---

## RISHAV KUMAR

**Data Analyst — Fraud Analytics**
Focus: SQL, Risk Analytics, Transaction Monitoring



