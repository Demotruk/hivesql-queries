-- Retention by country tag within 2023 Spanish-tagged first-posters.
-- Tests whether the "Spanish retention boost" is actually a Venezuela/Cuba effect.
WITH cohort AS (
    SELECT name, created AS acc_created
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
),
cohort_posts AS (
    SELECT
        co.name AS author, co.acc_created, c.category, c.created,
        c.json_metadata
    FROM cohort co
    INNER JOIN Comments c ON c.author = co.name
    WHERE c.depth = 0
      AND c.created >= co.acc_created
      AND c.created <= DATEADD(day, 180, co.acc_created)
),
first_post AS (
    SELECT author, acc_created, category, json_metadata,
           ROW_NUMBER() OVER (PARTITION BY author ORDER BY created) AS rn
    FROM cohort_posts
    WHERE created <= DATEADD(day, 30, acc_created)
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
            WHEN json_metadata LIKE '%"venezuela"%' THEN 'venezuela'
            WHEN json_metadata LIKE '%"cuba"%' THEN 'cuba'
            WHEN json_metadata LIKE '%"argentina"%' THEN 'argentina'
            WHEN json_metadata LIKE '%"colombia"%' THEN 'colombia'
            WHEN json_metadata LIKE '%"mexico"%' OR json_metadata LIKE N'%"méxico"%' THEN 'mexico'
            WHEN json_metadata LIKE '%"peru"%' OR json_metadata LIKE N'%"perú"%' THEN 'peru'
            WHEN json_metadata LIKE '%"spain"%' OR json_metadata LIKE N'%"españa"%' THEN 'spain'
            WHEN json_metadata LIKE '%"chile"%' THEN 'chile'
            WHEN json_metadata LIKE '%"ecuador"%' THEN 'ecuador'
            ELSE 'no_country_tag'
        END AS country_group,
        category
    FROM first_post
    WHERE rn = 1
),
retained AS (
    SELECT DISTINCT author
    FROM cohort_posts
    WHERE created >= DATEADD(day, 90, acc_created)
      AND created <= DATEADD(day, 180, acc_created)
)
SELECT
    cl.is_spanish,
    cl.country_group,
    COUNT(*) AS n,
    SUM(CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END) AS retained,
    ROUND(100.0 * SUM(CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END)
          / NULLIF(COUNT(*), 0), 2) AS retention_pct
FROM classified cl
LEFT JOIN retained r ON r.author = cl.author
GROUP BY cl.is_spanish, cl.country_group
ORDER BY cl.is_spanish DESC, n DESC
