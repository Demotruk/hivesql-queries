-- Top commenters on Filipino first-posts in 2023.
-- Tests whether comment engagement is community-driven or bot/generic.
WITH cohort AS (
    SELECT name, created AS acc_created
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
      AND (posting_json_metadata LIKE '%philippines%' OR posting_json_metadata LIKE '%manila%'
        OR posting_json_metadata LIKE '%cebu%' OR posting_json_metadata LIKE '%davao%')
),
first_post AS (
    SELECT * FROM (
        SELECT
            co.name AS author, co.acc_created, c.permlink, c.created AS post_created,
            ROW_NUMBER() OVER (PARTITION BY co.name ORDER BY c.created) AS rn
        FROM cohort co
        INNER JOIN Comments c ON c.author = co.name
        WHERE c.depth = 0
          AND c.created >= '2023-01-01' AND c.created < '2024-02-01'
          AND c.created >= co.acc_created
          AND c.created <= DATEADD(day, 30, co.acc_created)
    ) x
    WHERE rn = 1
),
commenters AS (
    SELECT c.author AS commenter, COUNT(DISTINCT c.parent_author) AS posts_commented
    FROM Comments c
    INNER JOIN first_post fp ON c.parent_author = fp.author AND c.parent_permlink = fp.permlink
    WHERE c.depth = 1
      AND c.created >= '2023-01-01' AND c.created < '2024-03-01'
      AND c.author <> fp.author
    GROUP BY c.author
)
SELECT TOP 50
    cm.commenter,
    cm.posts_commented,
    a.created AS account_created,
    LEFT(CAST(a.posting_json_metadata AS NVARCHAR(MAX)), 400) AS profile_snippet
FROM commenters cm
LEFT JOIN Accounts a ON a.name = cm.commenter
ORDER BY cm.posts_commented DESC
