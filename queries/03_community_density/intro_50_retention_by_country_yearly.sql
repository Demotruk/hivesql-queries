-- Retention by country (profile.location) and Spanish-tag, broken out by cohort year 2017-2022.
-- Tests when the Spanish/Venezuelan retention boost emerged — pre-Aliento (2017) baseline vs Hive-era growth.
WITH cohort AS (
    SELECT name, created AS acc_created, posting_json_metadata,
           YEAR(created) AS yr
    FROM Accounts
    WHERE created >= '2017-01-01' AND created < '2023-01-01'
),
cohort_posts AS (
    SELECT
        co.name AS author, co.acc_created, co.posting_json_metadata, co.yr,
        c.category, c.created, c.json_metadata
    FROM cohort co
    INNER JOIN Comments c ON c.author = co.name
    WHERE c.depth = 0
      AND c.created >= '2017-01-01' AND c.created < '2023-07-01'
      AND c.created >= co.acc_created
      AND c.created <= DATEADD(day, 180, co.acc_created)
),
first_post AS (
    SELECT author, acc_created, posting_json_metadata, yr, category, json_metadata,
           ROW_NUMBER() OVER (PARTITION BY author ORDER BY created) AS rn
    FROM cohort_posts
    WHERE created <= DATEADD(day, 30, acc_created)
),
classified AS (
    SELECT
        author, acc_created, yr,
        CASE
            WHEN json_metadata LIKE '%"spanish"%'
              OR json_metadata LIKE '%"espanol"%'
              OR json_metadata LIKE N'%"español"%'
              OR json_metadata LIKE '%"esp"%' THEN 1 ELSE 0
        END AS is_spanish,
        CASE
            WHEN posting_json_metadata LIKE '%venezuela%'
              OR posting_json_metadata LIKE '%caracas%'
              OR posting_json_metadata LIKE '%maracaibo%'
              OR posting_json_metadata LIKE '%barquisimeto%'
              OR posting_json_metadata LIKE '%maracay%'
              OR posting_json_metadata LIKE '%vzla%'
              OR posting_json_metadata LIKE '%zulia%' THEN 'venezuela'
            WHEN posting_json_metadata LIKE '%cuba%'
              OR posting_json_metadata LIKE '%habana%'
              OR posting_json_metadata LIKE '%havana%'
              OR posting_json_metadata LIKE '%holguin%' THEN 'cuba'
            WHEN posting_json_metadata LIKE N'%españa%'
              OR posting_json_metadata LIKE '%spain%'
              OR posting_json_metadata LIKE '%madrid%'
              OR posting_json_metadata LIKE '%barcelona%' THEN 'spain'
            WHEN posting_json_metadata LIKE N'%méxico%'
              OR posting_json_metadata LIKE '%mexico%'
              OR posting_json_metadata LIKE '%guadalajara%'
              OR posting_json_metadata LIKE '%cdmx%' THEN 'mexico'
            WHEN posting_json_metadata LIKE '%argentina%'
              OR posting_json_metadata LIKE '%buenos aires%' THEN 'argentina'
            WHEN posting_json_metadata LIKE '%colombia%'
              OR posting_json_metadata LIKE N'%bogotá%'
              OR posting_json_metadata LIKE '%bogota%'
              OR posting_json_metadata LIKE N'%medellín%'
              OR posting_json_metadata LIKE '%medellin%' THEN 'colombia'
            WHEN posting_json_metadata LIKE '%peru%'
              OR posting_json_metadata LIKE N'%perú%' THEN 'peru'
            WHEN posting_json_metadata LIKE '%chile%' THEN 'chile'
            WHEN posting_json_metadata LIKE '%location%' THEN 'other_location'
            ELSE 'no_location'
        END AS country_loc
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
    cl.yr,
    cl.is_spanish,
    cl.country_loc,
    COUNT(*) AS n,
    SUM(CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END) AS retained,
    ROUND(100.0 * SUM(CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END)
          / NULLIF(COUNT(*), 0), 2) AS retention_pct
FROM classified cl
LEFT JOIN retained r ON r.author = cl.author
GROUP BY cl.yr, cl.is_spanish, cl.country_loc
ORDER BY cl.yr, cl.is_spanish DESC, n DESC
