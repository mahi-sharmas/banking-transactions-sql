# Banking Transactions Analysis — SQL
### Rule-Based Fraud Triage Using Window Functions

![SQLite](https://img.shields.io/badge/SQLite-3-blue?logo=sqlite&logoColor=white)
![DB Browser](https://img.shields.io/badge/DB%20Browser-for%20SQLite-brightgreen?logo=sqlite&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Advanced-orange?logo=databricks&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

---

## Executive Summary

A pure-SQL fraud triage layer over 1.3M banking transactions. Using window functions, per-customer trailing baselines, and CASE logic, it sorts every transaction into risk tiers without any ML model.

**Headline result:** transactions flagged HIGH RISK are fraudulent at **1.74%** against a dataset base rate of **0.579%** — a **3× lift**, capturing 26% of all fraud within 9% of transactions. Cards with no prior transaction history are fraudulent at **7.63%**, a 13× lift.

---

## Results

Full-dataset output of `04_anomaly_flags.sql` (1,296,675 transactions, 7,506 frauds, 0.579% base rate):

| Risk Flag | Transactions | Frauds | Fraud Rate | Lift vs Base |
|---|---:|---:|---:|---:|
| NO BASELINE | 983 | 75 | 7.630% | **13.2×** |
| HIGH RISK | 114,179 | 1,986 | 1.739% | **3.0×** |
| MODERATE RISK | 214,134 | 1,843 | 0.861% | 1.5× |
| NORMAL | 967,379 | 3,602 | 0.372% | 0.6× |

The tiers are monotonic — fraud rate rises with every step up in risk flag, with no inversions. That ordering is what establishes the rule carries signal rather than noise.

### What this is and isn't

This is a **triage screen, not a detector**. HIGH RISK captures 26% of fraud; roughly 48% still sits inside NORMAL. The value is in prioritisation: an analyst reviewing the HIGH RISK tier encounters fraud three times more often than reviewing transactions at random, and the whole thing is three lines of SQL with no model to train, serve, or retrain.

The NO BASELINE tier is the strongest single signal in the analysis — a card's first transactions are fraudulent at 13× the base rate — though at 983 rows it's a small sample and should be treated as a lead rather than a conclusion.

---

## Business Problem

Banking fraud detection usually relies on ML models. A rule-based SQL layer is a useful complement: it runs at the query layer with no data export, no model artefacts, and no retraining cycle.

The core challenge is that **static thresholds don't work** — a $500 transaction is routine for one customer and a red flag for another. Each card needs its own baseline, computed from its own recent history.

---

## Methodology

**1. Baseline Summary — Per-Customer Aggregation**
Total spend, transaction count, and fraud count per card, establishing the reference metrics for downstream comparison.

**2. Monthly Trends — Temporal Spend Analysis**
Grouped by customer and month with `STRFTIME('%Y-%m', trans_date_trans_time)`. Monthly aggregation surfaces spend spikes invisible at the per-transaction level.

**3. Trailing Baseline — Window Function**
```sql
AVG(amt) OVER (
    PARTITION BY cc_num
    ORDER BY trans_date_trans_time
    ROWS BETWEEN 7 PRECEDING AND 1 PRECEDING
)
```
Two deliberate choices here. The frame **excludes the current row**, so a large transaction cannot inflate the average it is being judged against. And because SQLite's `ROWS` frame counts rows rather than days, this is a **7-transaction** trailing baseline — customers in this dataset transact several times daily, so a row-based frame spans roughly two days, not seven.

**4. Anomaly Flagging — Risk Tiers**
`CASE` logic against the trailing baseline: above 3× is HIGH RISK, above 1.5× is MODERATE RISK. Cards with no prior history are reported as NO BASELINE rather than dropped. Results in the table above.

**5. Customer Ranking by State**
`RANK() OVER (PARTITION BY state ORDER BY SUM(amt) DESC)` for state-level spend ranking, surfacing geographic concentration among high-volume accounts.

---

## Limitations

1. **Row-based, not time-based window.** SQLite lacks `RANGE BETWEEN INTERVAL`, so the baseline spans 7 transactions rather than 7 days. A true time window would need a correlated subquery on `julianday()` — correct but slow at this row count.

2. **Thresholds are unoptimised.** The 3× and 1.5× multipliers were chosen as round numbers, not tuned. A sweep across multipliers would identify the best precision/recall trade-off.

3. **Recall is limited by design.** Roughly half of all fraud falls in the NORMAL tier. Amount-based deviation only catches fraud that is anomalous in size; fraud matching a customer's typical spend is invisible to this rule.

4. **Simulated data.** The Sparkov-generated dataset has ground-truth labels by construction, so `is_fraud` is definitionally correct. Any flagged transaction where `is_fraud = 0` is a false positive, not an undetected fraud.

---

## SQL Concepts Demonstrated

- **Window Functions** — `PARTITION BY`, `ROWS BETWEEN 7 PRECEDING AND 1 PRECEDING`
- **CTEs** — `WITH` for layered, readable query logic
- **CASE Logic** — rule-based risk tiering
- **Date Functions** — `STRFTIME` for temporal grouping
- **Ranking** — `RANK() OVER (PARTITION BY ...)`
- **Aggregations** — `SUM`, `AVG`, `COUNT`, `MAX` with `GROUP BY` / `HAVING`

---

## How to Run

**Prerequisites:** [DB Browser for SQLite](https://sqlitebrowser.org/), or Python with DuckDB.

1. Download `fraudTrain.csv` from [Kaggle — Fraud Detection (kartik2112)](https://www.kaggle.com/datasets/kartik2112/fraud-detection) and place it in `data/`.
2. Import it as a table named `fraudTrain`.
3. Execute the files in `queries/` in order. Outputs for reference are in `outputs/`.

To run via DuckDB instead, load the CSV into a pandas DataFrame and change `FROM fraudTrain` to `FROM df` — all syntax used here is DuckDB-compatible.

---

## Author

**Mahi Sharma**
B.Tech Computer Science (Data Science), Manipal University Jaipur
GitHub: [@mahi-sharmas](https://github.com/mahi-sharmas)

---

## License

MIT — see LICENSE.
