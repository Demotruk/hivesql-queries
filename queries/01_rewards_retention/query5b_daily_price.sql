-- Daily average HIVE price from witness price feeds
-- exchange_rate_base is HBD amount per 1 HIVE (HBD ≈ USD)
SELECT
    CAST(timestamp AS DATE) AS price_date,
    AVG(exchange_rate_base) AS avg_price_usd
FROM TxFeeds
WHERE timestamp >= '2020-03-20'
  AND timestamp < '2025-01-01'
GROUP BY CAST(timestamp AS DATE)
ORDER BY price_date
