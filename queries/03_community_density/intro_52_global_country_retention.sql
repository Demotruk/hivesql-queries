-- Multi-country retention test: 2x2 design across language community × economic motivation.
-- Pools 2021-2023 cohorts. Uses location-string vocabulary derived from User Profile Locations.csv.
WITH cohort AS (
    SELECT name, created AS acc_created, posting_json_metadata,
           YEAR(created) AS yr
    FROM Accounts
    WHERE created >= '2021-01-01' AND created < '2024-01-01'
),
cohort_posts AS (
    SELECT
        co.name AS author, co.acc_created, co.posting_json_metadata, co.yr,
        c.category, c.created, c.json_metadata
    FROM cohort co
    INNER JOIN Comments c ON c.author = co.name
    WHERE c.depth = 0
      AND c.created >= '2021-01-01' AND c.created < '2024-07-01'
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
            -- Hispanic distressed (already characterized)
            WHEN posting_json_metadata LIKE '%venezuela%' OR posting_json_metadata LIKE '%caracas%'
              OR posting_json_metadata LIKE '%maracaibo%' OR posting_json_metadata LIKE '%vzla%'
              OR posting_json_metadata LIKE '%zulia%' OR posting_json_metadata LIKE '%maracay%'
              OR posting_json_metadata LIKE '%barquisimeto%' OR posting_json_metadata LIKE '%cumana%'
              OR posting_json_metadata LIKE N'%cumaná%' THEN 'venezuela'
            WHEN posting_json_metadata LIKE '%cuba%' OR posting_json_metadata LIKE '%habana%'
              OR posting_json_metadata LIKE '%havana%' OR posting_json_metadata LIKE '%holguin%' THEN 'cuba'
            -- Hispanic non-distressed
            WHEN posting_json_metadata LIKE N'%españa%' OR posting_json_metadata LIKE '%spain%'
              OR posting_json_metadata LIKE '%madrid%' OR posting_json_metadata LIKE '%barcelona%' THEN 'spain'
            WHEN posting_json_metadata LIKE N'%méxico%' OR posting_json_metadata LIKE '%mexico%'
              OR posting_json_metadata LIKE '%guadalajara%' OR posting_json_metadata LIKE '%cdmx%' THEN 'mexico'
            WHEN posting_json_metadata LIKE '%argentina%' OR posting_json_metadata LIKE '%buenos aires%' THEN 'argentina'
            WHEN posting_json_metadata LIKE '%colombia%' OR posting_json_metadata LIKE '%bogota%'
              OR posting_json_metadata LIKE N'%bogotá%' OR posting_json_metadata LIKE '%medellin%'
              OR posting_json_metadata LIKE N'%medellín%' THEN 'colombia'
            -- English-distressed (the missing 2x2 cell)
            WHEN posting_json_metadata LIKE '%nigeria%' OR posting_json_metadata LIKE '%lagos%'
              OR posting_json_metadata LIKE '%abuja%' OR posting_json_metadata LIKE '%ilorin%'
              OR posting_json_metadata LIKE '%enugu%' OR posting_json_metadata LIKE '%ibadan%'
              OR posting_json_metadata LIKE '%port harcourt%' OR posting_json_metadata LIKE '%uyo,%'
              OR posting_json_metadata LIKE '%kwara%' OR posting_json_metadata LIKE '%kano%' THEN 'nigeria'
            WHEN posting_json_metadata LIKE '%pakistan%' OR posting_json_metadata LIKE '%karachi%'
              OR posting_json_metadata LIKE '%lahore%' OR posting_json_metadata LIKE '%islamabad%' THEN 'pakistan'
            WHEN posting_json_metadata LIKE '%bangladesh%' OR posting_json_metadata LIKE '%dhaka%' THEN 'bangladesh'
            WHEN posting_json_metadata LIKE '%philippines%' OR posting_json_metadata LIKE '%manila%'
              OR posting_json_metadata LIKE '%cebu%' OR posting_json_metadata LIKE '%davao%' THEN 'philippines'
            WHEN posting_json_metadata LIKE '%ghana%' THEN 'ghana'
            WHEN posting_json_metadata LIKE '%kenya%' OR posting_json_metadata LIKE '%nairobi%' THEN 'kenya'
            WHEN posting_json_metadata LIKE '%sri lanka%' OR posting_json_metadata LIKE '%colombo%' THEN 'sri_lanka'
            WHEN posting_json_metadata LIKE '%zimbabwe%' OR posting_json_metadata LIKE '%harare%' THEN 'zimbabwe'
            WHEN posting_json_metadata LIKE '%india%' AND posting_json_metadata NOT LIKE '%indiana%' THEN 'india'
            -- English-affluent (control)
            WHEN posting_json_metadata LIKE '%united states%' OR posting_json_metadata LIKE '%usa%'
              OR posting_json_metadata LIKE '%new york%' OR posting_json_metadata LIKE '%california%'
              OR posting_json_metadata LIKE '%texas%' OR posting_json_metadata LIKE '%florida%'
              OR posting_json_metadata LIKE '%los angeles%' OR posting_json_metadata LIKE '%chicago%'
              OR posting_json_metadata LIKE '%seattle%' OR posting_json_metadata LIKE '%atlanta%' THEN 'usa'
            WHEN posting_json_metadata LIKE '%united kingdom%' OR posting_json_metadata LIKE '%england%'
              OR posting_json_metadata LIKE '%london%' OR posting_json_metadata LIKE '%scotland%'
              OR posting_json_metadata LIKE '%, uk%' OR posting_json_metadata LIKE '"uk"%' THEN 'uk'
            WHEN posting_json_metadata LIKE '%canada%' OR posting_json_metadata LIKE '%toronto%'
              OR posting_json_metadata LIKE '%vancouver%' OR posting_json_metadata LIKE '%montreal%' THEN 'canada'
            WHEN posting_json_metadata LIKE '%australia%' OR posting_json_metadata LIKE '%sydney%'
              OR posting_json_metadata LIKE '%melbourne%' OR posting_json_metadata LIKE '%brisbane%' THEN 'australia'
            WHEN posting_json_metadata LIKE '%ireland%' OR posting_json_metadata LIKE '%dublin%' THEN 'ireland'
            WHEN posting_json_metadata LIKE '%new zealand%' THEN 'new_zealand'
            WHEN posting_json_metadata LIKE '%germany%' OR posting_json_metadata LIKE '%deutschland%'
              OR posting_json_metadata LIKE '%berlin%' THEN 'germany'
            -- Non-English non-Hispanic distressed (third leg)
            WHEN posting_json_metadata LIKE '%iran%' OR posting_json_metadata LIKE '%tehran%' THEN 'iran'
            WHEN posting_json_metadata LIKE '%turkey%' OR posting_json_metadata LIKE '%istanbul%'
              OR posting_json_metadata LIKE N'%türkiye%' THEN 'turkey'
            WHEN posting_json_metadata LIKE '%egypt%' OR posting_json_metadata LIKE '%cairo%' THEN 'egypt'
            WHEN posting_json_metadata LIKE '%lebanon%' OR posting_json_metadata LIKE '%beirut%' THEN 'lebanon'
            WHEN posting_json_metadata LIKE '%indonesia%' OR posting_json_metadata LIKE '%jakarta%'
              OR posting_json_metadata LIKE '%aceh%' THEN 'indonesia'
            WHEN posting_json_metadata LIKE '%vietnam%' OR posting_json_metadata LIKE N'%việt nam%' THEN 'vietnam'
            WHEN posting_json_metadata LIKE '%ukraine%' OR posting_json_metadata LIKE '%kyiv%' THEN 'ukraine'
            ELSE 'unclassified'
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
    cl.country_loc,
    cl.is_spanish,
    COUNT(*) AS n,
    SUM(CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END) AS retained,
    ROUND(100.0 * SUM(CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END)
          / NULLIF(COUNT(*), 0), 2) AS retention_pct
FROM classified cl
LEFT JOIN retained r ON r.author = cl.author
GROUP BY cl.country_loc, cl.is_spanish
ORDER BY cl.country_loc, cl.is_spanish DESC
