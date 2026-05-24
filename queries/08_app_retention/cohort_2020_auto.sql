
WITH new_accounts AS (
    SELECT name
    FROM Accounts
    WHERE created >= '2020-01-01' AND created < '2021-01-01'
),
author_stats AS (
    SELECT
        c.author,
        MIN(c.created) AS first_post,
        MAX(c.created) AS last_post,
        COUNT(*) AS total_posts
    FROM Comments c
    INNER JOIN new_accounts na ON c.author = na.name
    WHERE c.depth = 0
      AND c.created >= '2020-01-01'
    GROUP BY c.author
)
SELECT
    a.author,
    a.first_post,
    a.last_post,
    a.total_posts,
    CASE WHEN ISJSON(fp.json_metadata) = 1
         THEN JSON_VALUE(fp.json_metadata, '$.app')
         ELSE NULL END AS app_raw
FROM author_stats a
CROSS APPLY (
    SELECT TOP 1 json_metadata
    FROM Comments
    WHERE author = a.author
      AND depth = 0
      AND created = a.first_post
) fp
