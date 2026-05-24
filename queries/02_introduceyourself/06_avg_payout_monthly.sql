SELECT
    YEAR(created) AS yr,
    MONTH(created) AS mo,
    COUNT(*) AS posts,
    AVG(pending_payout_value + total_payout_value + curator_payout_value) AS avg_payout_hbd,
    SUM(pending_payout_value + total_payout_value + curator_payout_value) AS total_payout_hbd
FROM Comments
WHERE depth = 0
  AND json_metadata LIKE '%"spanish"%'
  AND created >= '2020-01-01'
GROUP BY YEAR(created), MONTH(created)
ORDER BY yr, mo
