SELECT 
    cc_num,
    DATE(trans_date_trans_time) AS txn_date,
    amt,
    ROUND(AVG(amt) OVER (
        PARTITION BY cc_num
        ORDER BY DATE(trans_date_trans_time)
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) AS rolling_7day_avg
FROM fraudTrain
ORDER BY cc_num, txn_date
LIMIT 50;