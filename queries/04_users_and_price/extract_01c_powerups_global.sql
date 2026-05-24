-- Pre-aggregate ALL power-ups in 2021-2025 by sender. No cohort join — single linear scan with type+timestamp filter.
-- Result: one row per account that powered up in this window.
SELECT [from] AS author,
       COUNT(*) AS pu_count,
       SUM(amount) AS pu_total_hive,
       MIN(timestamp) AS pu_first,
       MAX(timestamp) AS pu_last
FROM TxTransfers
WHERE type = 'transfer_to_vesting'
  AND timestamp >= '2021-01-01' AND timestamp < '2025-06-01'
GROUP BY [from]
