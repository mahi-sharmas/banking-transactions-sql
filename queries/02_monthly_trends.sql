SELECT 
    cc_num,
    STRFTIME('%Y-%m', trans_date_trans_time) AS month,
    COUNT(*) AS txn_count,
    ROUND(SUM(amt), 2) AS monthly_spend,
    SUM(is_fraud) AS fraud_count
FROM fraudTrain
GROUP BY cc_num, month
ORDER BY cc_num, month
LIMIT 50;