-- Query 1: For accounts created Jan-Sep 2023, get their first-month posting stats
-- Join Accounts to Comments for top-level posts in first 30 days
SELECT
    c.author,
    u.created AS account_created,
    COUNT(*) AS first_month_posts,
    AVG(c.total_payout_value + c.curator_payout_value) AS avg_total_payout,
    SUM(c.total_payout_value + c.curator_payout_value) AS sum_total_payout,
    MAX(c.total_payout_value + c.curator_payout_value) AS max_post_payout
FROM Accounts u
JOIN Comments c
    ON c.author = u.name
    AND c.depth = 0
    AND c.created >= u.created
    AND c.created < DATEADD(day, 30, u.created)
WHERE u.created >= '2023-01-01'
  AND u.created < '2023-10-01'
GROUP BY c.author, u.created
