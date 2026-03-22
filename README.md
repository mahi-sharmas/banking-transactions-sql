# Banking Transactions Analysis — SQL
### Rule-Based Fraud Pattern Detection Using Advanced SQL Window Functions

![SQLite](https://img.shields.io/badge/SQLite-3-blue?logo=sqlite&logoColor=white)
![DB Browser](https://img.shields.io/badge/DB%20Browser-for%20SQLite-brightgreen?logo=sqlite&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Advanced-orange?logo=databricks&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)
![Last Commit](https://img.shields.io/github/last-commit/mahi-sharmas/banking-transactions-sql?logo=github)

---

## Keywords & Buzzwords
**Fraud Detection** | **SQL** | **Window Functions** | **Rolling Averages** | **Anomaly Detection** | **Banking Analytics** | **PARTITION BY** | **CTEs** | **SQLite** | **Financial Data Analysis**

---

## Executive Summary
This project implements a **pure SQL fraud pattern detection system** on 1.2M banking transactions. Using window functions, rolling averages, and CASE logic, the system surfaces transaction anomalies without any ML model. By operating entirely at the query layer, it **complements ML-based fraud detection** and demonstrates how rule-based analytics can catch patterns that binary fraud labels miss.

---

## Diagrams

### 5-Query Analysis Pipeline
```mermaid
graph LR
    A["Raw Data<br/>1.2M Transactions<br/>fraud_train.csv"] --> B["01 Baseline Summary<br/>Per-Customer Aggregation<br/>Spend, Avg, Max, Fraud Count"]
    B --> C["02 Monthly Trends<br/>STRFTIME Grouping<br/>Monthly Spend Patterns"]
    C --> D["03 Rolling Average<br/>7-Day Window Function<br/>Dynamic Baseline"]
    D --> E["04 Anomaly Flagging<br/>CASE Logic<br/>HIGH / MODERATE Risk"]
    E --> F["05 Customer Ranking<br/>RANK() by State<br/>Geographic Segmentation"]
    F --> G["Business Insights<br/>Fraud Patterns &<br/>Recommendations"]
    style A fill:#e1f5ff
    style E fill:#ffebee
    style G fill:#c8e6c9
```

### Anomaly Detection Logic
```mermaid
graph LR
    A["Transaction Amount"] --> B{"Compare to<br/>7-Day Rolling Avg"}
    B -->|"> 3x Rolling Avg"| C["HIGH RISK<br/>Flag for Review"]
    B -->|"> 1.5x Rolling Avg"| D["MODERATE RISK<br/>Enhanced Monitoring"]
    B -->|"Within Normal Range"| E["NORMAL<br/>No Action"]
    style C fill:#ffebee
    style D fill:#fff3e0
    style E fill:#e8f5e9
```

---

## Impact
- **1.2M Transactions Analyzed**: Full-scale fraud pattern detection using pure SQL on real banking data
- **Rule-Based Anomaly Discovery**: Flagged HIGH RISK transactions where `is_fraud = 0`, catching anomalies the fraud label missed
- **Zero Dependencies**: No Python, no ML libraries — runs entirely in any SQL environment for immediate deployment

---

## Business Problem
Banking fraud detection typically relies on ML models, but rule-based SQL analytics offer a critical complementary layer. The challenge is three-fold:
1. **Volume**: 1.2M transactions require efficient query-layer processing without exporting data to external tools
2. **Dynamic Baselines**: Static thresholds miss fraud — each customer has unique spending patterns requiring per-customer rolling averages
3. **Missed Anomalies**: Binary fraud labels don't capture all suspicious behavior — rule-based flagging surfaces cases that labels miss

This project demonstrates a **production-ready SQL analytics pipeline** that can run alongside any ML fraud detection system to provide an additional layer of protection.

---

## Methodology

### Step-by-Step Implementation

**1. Baseline Summary — Per-Customer Aggregation**
- Aggregated total spend, average transaction amount, max transaction, and fraud count per customer
- Found card `6538891242532018` had **16 fraud transactions** — highest in dataset
- Card `2242542703101233` had **15 fraud transactions** — second highest
- Established baseline metrics for downstream anomaly comparison

**2. Monthly Trends — Temporal Spend Analysis**
- Grouped transactions by customer and month using `STRFTIME('%Y-%m', trans_date_trans_time)`
- Card `60423098130` spiked from **~$1,200/month to $6,037 in March 2019** — coinciding with **10 fraud transactions** that month
- Monthly aggregation reveals spend spikes that per-transaction analysis misses

**3. Rolling 7-Day Average — Dynamic Baseline**
- Implemented window function: `AVG(amt) OVER (PARTITION BY cc_num ORDER BY trans_date_trans_time ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)`
- Calculates a **per-customer, rolling 7-day average** that adapts to individual spending behavior
- Provides dynamic baseline instead of static thresholds — critical for diverse customer profiles

**4. Anomaly Flagging — Risk Classification**
- Applied `CASE` logic against rolling average:
  - **HIGH RISK**: Transaction amount > 3x rolling average
  - **MODERATE RISK**: Transaction amount > 1.5x rolling average
- Several **HIGH RISK transactions had `is_fraud = 0`** — meaning the rule-based system caught anomalies the fraud label missed
- Demonstrates the value of complementary rule-based detection alongside ML models

**5. Customer Ranking by State — Geographic Segmentation**
- Applied `RANK() OVER (PARTITION BY state ORDER BY total_spend DESC)` for state-level customer ranking
- In Alaska, card `341546199006537` ranked **#1 with $100K spent and 15 fraud transactions**
- Card `4076173495454` had **disproportionately high fraud (12 transactions) at only $7,807 spend** — high fraud-to-spend ratio signals account compromise

---

## Skills & Tech Stack

![SQLite](https://img.shields.io/badge/SQLite-3-blue?logo=sqlite&logoColor=white)
![DB Browser](https://img.shields.io/badge/DB%20Browser-for%20SQLite-brightgreen?logo=sqlite&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Window%20Functions-orange?logo=databricks&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-CTEs-red?logo=databricks&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Rolling%20Averages-purple?logo=databricks&logoColor=white)
![GitHub](https://img.shields.io/badge/GitHub-Version%20Control-black?logo=github&logoColor=white)

**SQL Concepts Demonstrated:**
- **Window Functions**: `PARTITION BY`, `ROWS BETWEEN 6 PRECEDING AND CURRENT ROW`
- **Rolling Averages**: 7-day dynamic per-customer baseline
- **CTEs**: `WITH` clause for readable, layered query logic
- **CASE Logic**: Rule-based risk classification (HIGH / MODERATE / NORMAL)
- **Date Functions**: `STRFTIME` for temporal extraction and monthly grouping
- **Ranking**: `RANK() OVER (PARTITION BY state)` for geographic segmentation
- **Aggregations**: `SUM`, `AVG`, `COUNT`, `MAX` with `GROUP BY`, `ORDER BY`, `LIMIT`

---

## Results & Business Recommendations

### Key Findings
| Finding | Detail |
|---------|--------|
| **Fraud ≠ High Spend** | High fraud volume does not always correlate with high spend |
| **Monthly Spikes** | Monthly spend spikes are a reliable early fraud signal |
| **Rule-Based Value** | Anomaly flagging surfaces cases missed by binary fraud labels |
| **Geographic Patterns** | State-level ranking reveals geographic fraud concentration |

### Business Recommendations
1. **Monthly Spend Monitoring**: Flag customers whose monthly spend exceeds **2x their 3-month average** for enhanced monitoring
2. **Low-Spend Fraud Prioritization**: Prioritize low-spend accounts with disproportionate fraud counts — these signal compromised accounts
3. **Complementary Deployment**: Run this SQL pipeline alongside ML models to catch anomalies that binary labels miss
4. **State-Level Review**: Investigate geographic clusters where multiple high-fraud accounts concentrate

---

## How to Run

### Prerequisites
- [DB Browser for SQLite](https://sqlitebrowser.org/) (free, cross-platform)

### Execution Steps
1. **Clone the repository**
   ```bash
   git clone https://github.com/mahi-sharmas/banking-transactions-sql.git
   cd banking-transactions-sql
   ```

2. **Download the dataset**
   - Download `fraudTrain.csv` from [Kaggle Credit Card Fraud Detection](https://www.kaggle.com/datasets/kartik2112/fraud-detection) and place it in the `data/` folder

3. **Open in DB Browser for SQLite**
   - Launch DB Browser for SQLite
   - Create a new database or import `fraudTrain.csv` as a table
   - Go to the **Execute SQL** tab

4. **Run queries in order**
   - Open and execute each `.sql` file from the `queries/` folder sequentially:
     - `01_baseline_summary.sql`
     - `02_monthly_trends.sql`
     - `03_rolling_average.sql`
     - `04_anomaly_flags.sql`
     - `05_customer_ranking.sql`
   - Each query builds on insights from the previous one
   - Output CSVs are available in the `outputs/` folder for reference

---

## Author

**Mahi Sharma**
B.Tech Computer Science (Data Science)
Manipal University Jaipur

📍 GitHub: [@mahi-sharmas](https://github.com/mahi-sharmas)
🔗 Portfolio: [github.com/mahi-sharmas](https://github.com/mahi-sharmas)

---

## License
This project is licensed under the MIT License - see the LICENSE file for details.

---

**Last Updated**: March 2026
**Project Version**: 1.0
**Status**: Complete ✓
