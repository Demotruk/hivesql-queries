-- Daily author rewards paid out (HIVE-equivalent), full history.
-- VOAuthorRewards tracks each payout event with HBD + HIVE + VESTS components.
-- We aggregate to daily totals. Run per-year if this is too slow.
-- Columns: hbd_payout (in HBD), hive_payout (liquid HIVE), vesting_payout (VESTS staked)
SELECT
    CAST(timestamp AS DATE) AS payout_date,
    COUNT(*) AS payout_count,
    COUNT(DISTINCT author) AS authors_paid,
    SUM(hbd_payout) AS total_hbd_paid,
    SUM(hive_payout) AS total_hive_paid,
    SUM(vesting_payout) AS total_vests_paid
FROM VOAuthorRewards
WHERE timestamp >= '2016-04-01' AND timestamp < '2017-01-01'
GROUP BY CAST(timestamp AS DATE)
ORDER BY payout_date
