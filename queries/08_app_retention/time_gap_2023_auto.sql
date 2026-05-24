
WITH new_accounts AS (
    SELECT name
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
),
numbered AS (
    SELECT
        c.author,
        c.created,
        ROW_NUMBER() OVER (PARTITION BY c.author ORDER BY c.created) AS rn,
        CASE WHEN ISJSON(c.json_metadata) = 1
             THEN JSON_VALUE(c.json_metadata, '$.app')
             ELSE NULL END AS app_raw
    FROM Comments c
    INNER JOIN new_accounts na ON c.author = na.name
    WHERE c.depth = 0
      AND c.created >= '2023-01-01'
)
SELECT
    p1.author,
    p1.created AS first_post,
    p1.app_raw AS app1,
    p2.created AS second_post
FROM numbered p1
LEFT JOIN numbered p2 ON p1.author = p2.author AND p2.rn = 2
WHERE p1.rn = 1
