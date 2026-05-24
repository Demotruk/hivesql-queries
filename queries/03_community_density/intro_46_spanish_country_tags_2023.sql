-- Country-tag distribution among Spanish-tagged first-posters in the 2023 cohort.
-- Question: how much of "Spanish Hive" is actually Venezuelan?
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
      AND c.created <= DATEADD(day, 30, co.acc_created)
),
first_post AS (
    SELECT author, acc_created, category, json_metadata,
           ROW_NUMBER() OVER (PARTITION BY author ORDER BY created) AS rn
    FROM cohort_posts
),
spanish_first AS (
    SELECT *
    FROM first_post
    WHERE rn = 1
      AND (json_metadata LIKE '%"spanish"%'
        OR json_metadata LIKE '%"espanol"%'
        OR json_metadata LIKE N'%"español"%'
        OR json_metadata LIKE '%"esp"%')
)
SELECT
    COUNT(*) AS total_spanish_first_posts,
    SUM(CASE WHEN json_metadata LIKE '%"venezuela"%' THEN 1 ELSE 0 END) AS venezuela,
    SUM(CASE WHEN json_metadata LIKE '%"mexico"%' OR json_metadata LIKE N'%"méxico"%' THEN 1 ELSE 0 END) AS mexico,
    SUM(CASE WHEN json_metadata LIKE '%"argentina"%' THEN 1 ELSE 0 END) AS argentina,
    SUM(CASE WHEN json_metadata LIKE '%"colombia"%' THEN 1 ELSE 0 END) AS colombia,
    SUM(CASE WHEN json_metadata LIKE '%"spain"%' OR json_metadata LIKE N'%"españa"%' THEN 1 ELSE 0 END) AS spain,
    SUM(CASE WHEN json_metadata LIKE '%"peru"%' OR json_metadata LIKE N'%"perú"%' THEN 1 ELSE 0 END) AS peru,
    SUM(CASE WHEN json_metadata LIKE '%"chile"%' THEN 1 ELSE 0 END) AS chile,
    SUM(CASE WHEN json_metadata LIKE '%"cuba"%' THEN 1 ELSE 0 END) AS cuba,
    SUM(CASE WHEN json_metadata LIKE '%"ecuador"%' THEN 1 ELSE 0 END) AS ecuador,
    SUM(CASE WHEN json_metadata LIKE '%"uruguay"%' THEN 1 ELSE 0 END) AS uruguay,
    SUM(CASE WHEN json_metadata LIKE '%"bolivia"%' THEN 1 ELSE 0 END) AS bolivia,
    SUM(CASE WHEN json_metadata LIKE '%"dominicana"%' OR json_metadata LIKE N'%"república-dominicana"%' THEN 1 ELSE 0 END) AS dominicana,
    SUM(CASE WHEN json_metadata LIKE '%"caracas"%' OR json_metadata LIKE '%"maracaibo"%' OR json_metadata LIKE '%"valencia-vzla"%' OR json_metadata LIKE '%"chavismo"%' OR json_metadata LIKE '%"bolivar"%' THEN 1 ELSE 0 END) AS venezuela_body_markers
FROM spanish_first
