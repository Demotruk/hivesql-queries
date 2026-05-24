-- Get first-post app and retention stats for accounts created in a given year
-- Usage: replace YEAR_START/YEAR_END placeholders before running
-- Strategy: use Accounts table for cohort (small), then join Comments for posts

WITH new_accounts AS (
    SELECT name
    FROM Accounts
    WHERE created >= '__YEAR_START__' AND created < '__YEAR_END__'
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
      AND c.created >= '__YEAR_START__'
    GROUP BY c.author
)
SELECT
    a.author,
    a.first_post,
    a.last_post,
    a.total_posts,
    JSON_VALUE(fp.json_metadata, '$.app') AS app_raw
FROM author_stats a
CROSS APPLY (
    SELECT TOP 1 json_metadata
    FROM Comments
    WHERE author = a.author
      AND depth = 0
      AND created = a.first_post
) fp
