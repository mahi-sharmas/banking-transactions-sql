SELECT 
    cc_num,
    state,
    ROUND(SUM(amt), 2) AS total_spent,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_count,
    RANK() OVER (
        PARTITION BY state 
        ORDER BY SUM(amt) DESC
    ) AS spend_rank
FROM fraudTrain
GROUP BY cc_num, state
ORDER BY state, spend_rank
LIMIT 50;