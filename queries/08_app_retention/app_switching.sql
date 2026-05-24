-- For accounts created in a given year, get the app used on their
-- first post and their second post (if any), plus retention stats.
-- This lets us detect app-switching behavior.

WITH new_accounts AS (
    SELECT name
    FROM Accounts
    WHERE created >= '__YEAR_START__' AND created < '__YEAR_END__'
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
      AND c.created >= '__YEAR_START__'
)
SELECT
    p1.author,
    p1.created AS first_post,
    p1.app_raw AS app1,
    p2.created AS second_post,
    p2.app_raw AS app2,
    (SELECT MAX(c2.created) FROM Comments c2
     WHERE c2.author = p1.author AND c2.depth = 0) AS last_post,
    (SELECT COUNT(*) FROM Comments c3
     WHERE c3.author = p1.author AND c3.depth = 0) AS total_posts
FROM numbered p1
LEFT JOIN numbered p2 ON p1.author = p2.author AND p2.rn = 2
WHERE p1.rn = 1
