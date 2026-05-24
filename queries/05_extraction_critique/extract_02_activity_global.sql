-- Q2: Global pre-aggregate of author activity from Comments (2021-2026).
-- One row per author: last post date, last comment date, total posts, total comments.
-- Merge with extract_cohort.csv in pandas to compute per-country decay.
SELECT author,
       SUM(CASE WHEN depth = 0 THEN 1 ELSE 0 END) AS lifetime_posts,
       SUM(CASE WHEN depth > 0 THEN 1 ELSE 0 END) AS lifetime_comments,
       MAX(CASE WHEN depth = 0 THEN created END) AS last_post,
       MAX(CASE WHEN depth > 0 THEN created END) AS last_comment,
       MAX(created) AS last_activity
FROM Comments
WHERE created >= '2021-01-01'
  AND created < '2026-06-01'
GROUP BY author
