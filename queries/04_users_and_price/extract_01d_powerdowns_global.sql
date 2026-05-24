-- Pre-aggregate ALL power-down initiations in 2021-2025 by account. Single linear scan.
SELECT account AS author,
       COUNT(*) AS pd_count,
       MIN(timestamp) AS pd_first,
       MAX(timestamp) AS pd_last
FROM TxWithdraws
WHERE timestamp >= '2021-01-01' AND timestamp < '2025-06-01'
  AND vesting_shares > 0
GROUP BY account
