-- Power-up (staking) rates by country for 2021-2023 cohorts.
-- Tests whether economically distressed communities cash out immediately
-- or invest in the platform by converting HIVE to HIVE POWER.
WITH cohort AS (
    SELECT name, created AS acc_created, posting_json_metadata
    FROM Accounts
    WHERE created >= '2021-01-01' AND created < '2024-01-01'
),
first_post AS (
    SELECT co.name AS author, co.acc_created, co.posting_json_metadata,
           c.json_metadata,
           ROW_NUMBER() OVER (PARTITION BY co.name ORDER BY c.created) AS rn
    FROM cohort co
    INNER JOIN Comments c ON c.author = co.name
    WHERE c.depth = 0
      AND c.created >= '2021-01-01' AND c.created < '2024-07-01'
      AND c.created >= co.acc_created
      AND c.created <= DATEADD(day, 30, co.acc_created)
),
classified AS (
    SELECT
        author, acc_created,
        CASE
            WHEN json_metadata LIKE '%"spanish"%'
              OR json_metadata LIKE '%"espanol"%'
              OR json_metadata LIKE N'%"español"%'
              OR json_metadata LIKE '%"esp"%' THEN 1 ELSE 0
        END AS is_spanish,
        CASE
            WHEN posting_json_metadata LIKE '%venezuela%' OR posting_json_metadata LIKE '%caracas%'
              OR posting_json_metadata LIKE '%maracaibo%' OR posting_json_metadata LIKE '%vzla%'
              OR posting_json_metadata LIKE '%zulia%' OR posting_json_metadata LIKE '%maracay%'
              OR posting_json_metadata LIKE '%barquisimeto%' THEN 'venezuela'
            WHEN posting_json_metadata LIKE '%cuba%' OR posting_json_metadata LIKE '%habana%'
              OR posting_json_metadata LIKE '%havana%' THEN 'cuba'
            WHEN posting_json_metadata LIKE '%nigeria%' OR posting_json_metadata LIKE '%lagos%'
              OR posting_json_metadata LIKE '%abuja%' OR posting_json_metadata LIKE '%enugu%'
              OR posting_json_metadata LIKE '%ibadan%' OR posting_json_metadata LIKE '%port harcourt%' THEN 'nigeria'
            WHEN posting_json_metadata LIKE '%philippines%' OR posting_json_metadata LIKE '%manila%'
              OR posting_json_metadata LIKE '%cebu%' OR posting_json_metadata LIKE '%davao%' THEN 'philippines'
            WHEN posting_json_metadata LIKE '%united states%' OR posting_json_metadata LIKE '%usa%'
              OR posting_json_metadata LIKE '%new york%' OR posting_json_metadata LIKE '%california%'
              OR posting_json_metadata LIKE '%texas%' OR posting_json_metadata LIKE '%florida%' THEN 'usa'
            WHEN posting_json_metadata LIKE '%united kingdom%' OR posting_json_metadata LIKE '%england%'
              OR posting_json_metadata LIKE '%london%' OR posting_json_metadata LIKE '%, uk%' THEN 'uk'
            ELSE 'other'
        END AS country_loc
    FROM first_post
    WHERE rn = 1
),
target AS (
    SELECT * FROM classified
    WHERE country_loc IN ('venezuela', 'cuba', 'nigeria', 'philippines', 'usa', 'uk')
),
powerups AS (
    SELECT t.[from] AS author,
           COUNT(*) AS pu_count,
           SUM(t.amount) AS pu_total_hive
    FROM TxTransfers t
    INNER JOIN target tg ON t.[from] = tg.author
    WHERE t.type = 'transfer_to_vesting'
      AND t.timestamp >= '2021-01-01' AND t.timestamp < '2025-01-01'
      AND t.timestamp >= tg.acc_created
      AND t.timestamp <= DATEADD(day, 365, tg.acc_created)
    GROUP BY t.[from]
),
powerdowns AS (
    SELECT w.account AS author,
           COUNT(*) AS pd_count
    FROM TxWithdraws w
    INNER JOIN target tg ON w.account = tg.author
    WHERE w.timestamp >= '2021-01-01' AND w.timestamp < '2025-01-01'
      AND w.timestamp >= tg.acc_created
      AND w.timestamp <= DATEADD(day, 365, tg.acc_created)
      AND w.vesting_shares > 0
    GROUP BY w.account
)
SELECT
    tg.country_loc,
    tg.is_spanish,
    COUNT(*) AS n_users,
    SUM(CASE WHEN pu.author IS NOT NULL THEN 1 ELSE 0 END) AS powered_up,
    ROUND(100.0 * SUM(CASE WHEN pu.author IS NOT NULL THEN 1 ELSE 0 END)
          / NULLIF(COUNT(*), 0), 1) AS pct_powered_up,
    ROUND(AVG(ISNULL(pu.pu_total_hive, 0)), 2) AS avg_hive_powered_up,
    ROUND(SUM(ISNULL(pu.pu_total_hive, 0)), 2) AS total_hive_powered_up,
    SUM(CASE WHEN pd.author IS NOT NULL THEN 1 ELSE 0 END) AS powered_down,
    ROUND(100.0 * SUM(CASE WHEN pd.author IS NOT NULL THEN 1 ELSE 0 END)
          / NULLIF(COUNT(*), 0), 1) AS pct_powered_down
FROM target tg
LEFT JOIN powerups pu ON pu.author = tg.author
LEFT JOIN powerdowns pd ON pd.author = tg.author
GROUP BY tg.country_loc, tg.is_spanish
ORDER BY tg.country_loc, tg.is_spanish DESC
