-- Step 1: Build classified cohort (no transfer joins). Saves authors with their country/spanish-tag/acc_created.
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
            WHEN posting_json_metadata LIKE '%indonesia%' OR posting_json_metadata LIKE '%jakarta%' THEN 'indonesia'
            WHEN posting_json_metadata LIKE '%united states%' OR posting_json_metadata LIKE '%usa%'
              OR posting_json_metadata LIKE '%new york%' OR posting_json_metadata LIKE '%california%'
              OR posting_json_metadata LIKE '%texas%' OR posting_json_metadata LIKE '%florida%' THEN 'usa'
            WHEN posting_json_metadata LIKE '%united kingdom%' OR posting_json_metadata LIKE '%england%'
              OR posting_json_metadata LIKE '%london%' OR posting_json_metadata LIKE '%, uk%' THEN 'uk'
            ELSE 'other'
        END AS country_loc
    FROM first_post
    WHERE rn = 1
)
SELECT author, acc_created, is_spanish, country_loc
FROM classified
WHERE country_loc IN ('venezuela', 'cuba', 'nigeria', 'philippines', 'indonesia', 'usa', 'uk')
