-- Daily power-ups (transfer_to_vesting) and power-downs (withdraw_vesting)
-- These represent token DEMAND (staking) vs SUPPLY (unstaking)
-- Run one year at a time
SELECT
    CAST(timestamp AS DATE) AS tx_date,
    type,
    COUNT(*) AS tx_count,
    COUNT(DISTINCT [from]) AS unique_accounts,
    SUM(amount) AS total_hive
FROM TxTransfers
WHERE timestamp >= '2024-01-01' AND timestamp < '2025-01-01'
  AND type IN ('transfer_to_vesting', 'withdraw_vesting')
GROUP BY CAST(timestamp AS DATE), type
ORDER BY CAST(timestamp AS DATE)
