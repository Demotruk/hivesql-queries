-- Daily average price from witness feeds, full history
SELECT
    CAST(timestamp AS DATE) AS price_date,
    AVG(exchange_rate_base) AS avg_price_usd
FROM TxFeeds
WHERE timestamp >= '2016-04-01'
  AND timestamp < '2025-01-01'
GROUP BY CAST(timestamp AS DATE)
ORDER BY price_date
