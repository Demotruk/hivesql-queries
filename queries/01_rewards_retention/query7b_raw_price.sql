-- Alternative: use ROW_NUMBER to get last feed per day
WITH RankedFeeds AS (
    SELECT
        CAST(timestamp AS DATE) AS price_date,
        exchange_rate_base AS price_usd,
        ROW_NUMBER() OVER (
            PARTITION BY CAST(timestamp AS DATE)
            ORDER BY timestamp DESC
        ) AS rn
    FROM TxFeeds
    WHERE timestamp >= '2016-04-01'
      AND timestamp < '2025-01-01'
)
SELECT price_date, price_usd
FROM RankedFeeds
WHERE rn = 1
ORDER BY price_date
