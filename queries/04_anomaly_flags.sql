WITH rolling AS (
    SELECT 
        cc_num,
        DATE(trans_date_trans_time) AS txn_date,
        amt,
        is_fraud,
        ROUND(AVG(amt) OVER (
            PARTITION BY cc_num
            ORDER BY DATE(trans_date_trans_time)
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2) AS rolling_7day_avg
    FROM fraudTrain
)
SELECT 
    cc_num,
    txn_date,
    amt,
    rolling_7day_avg,
    is_fraud,
    CASE 
        WHEN amt > rolling_7day_avg * 3 THEN 'HIGH RISK'
        WHEN amt > rolling_7day_avg * 1.5 THEN 'MODERATE RISK'
        ELSE 'NORMAL'
    END AS risk_flag
FROM rolling
ORDER BY cc_num, txn_date
LIMIT 50;