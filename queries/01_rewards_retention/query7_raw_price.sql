-- Last witness price feed of each day (closest to end-of-day snapshot)
-- rather than averaging all feeds which smooths out movements
SELECT
    CAST(timestamp AS DATE) AS price_date,
    exchange_rate_base AS price_usd
FROM TxFeeds t
WHERE timestamp >= '2016-04-01'
  AND timestamp < '2025-01-01'
  AND timestamp = (
      SELECT MAX(t2.timestamp)
      FROM TxFeeds t2
      WHERE CAST(t2.timestamp AS DATE) = CAST(t.timestamp AS DATE)
  )
ORDER BY price_date
