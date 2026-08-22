-- =====================================================================
-- 04 — ANOMALY FLAGGING AGAINST A PER-CUSTOMER TRAILING BASELINE
-- ---------------------------------------------------------------------
-- Each transaction is compared to the average of that same card's
-- 7 PRECEDING transactions. The current row is deliberately excluded
-- from its own baseline (ROWS BETWEEN 7 PRECEDING AND 1 PRECEDING),
-- so a large transaction cannot inflate the average it is judged
-- against.
--
-- NOTE ON THE WINDOW: SQLite's ROWS frame counts ROWS, not days.
-- Customers here transact several times per day, so this is a
-- 7-TRANSACTION trailing baseline, not a 7-day one.
--
-- Cards' first transactions have no prior history and are reported
-- separately as NO BASELINE rather than being silently dropped.
-- =====================================================================

WITH flagged AS (
    SELECT
        cc_num,
        trans_date_trans_time,
        amt,
        is_fraud,
        AVG(amt) OVER (
            PARTITION BY cc_num
            ORDER BY trans_date_trans_time
            ROWS BETWEEN 7 PRECEDING AND 1 PRECEDING
        ) AS prior_avg
    FROM fraudTrain
)
SELECT
    CASE
        WHEN prior_avg IS NULL     THEN 'NO BASELINE'
        WHEN amt > prior_avg * 3   THEN 'HIGH RISK'
        WHEN amt > prior_avg * 1.5 THEN 'MODERATE RISK'
        ELSE 'NORMAL'
    END AS risk_flag,
    COUNT(*)                                   AS transactions,
    SUM(is_fraud)                              AS frauds,
    ROUND(100.0 * SUM(is_fraud) / COUNT(*), 3) AS fraud_rate_pct
FROM flagged
GROUP BY risk_flag
ORDER BY fraud_rate_pct DESC;
