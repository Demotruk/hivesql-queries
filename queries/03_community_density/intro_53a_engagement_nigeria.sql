-- Engagement density for Nigerian first-posters, 2023 cohort only.
-- Lighter version of intro_53: single country, single year, location-filtered upfront.
WITH cohort AS (
    SELECT name, created AS acc_created
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
      AND (posting_json_metadata LIKE '%nigeria%' OR posting_json_metadata LIKE '%lagos%'
        OR posting_json_metadata LIKE '%abuja%' OR posting_json_metadata LIKE '%ibadan%'
        OR posting_json_metadata LIKE '%enugu%' OR posting_json_metadata LIKE '%port harcourt%'
        OR posting_json_metadata LIKE '%ilorin%')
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
vote_counts AS (
    SELECT v.author, v.permlink, COUNT(DISTINCT v.voter) AS n_voters
    FROM TxVotes v
    INNER JOIN first_post fp ON v.author = fp.author AND v.permlink = fp.permlink
    WHERE v.timestamp >= '2023-01-01' AND v.timestamp < '2024-02-01'
    GROUP BY v.author, v.permlink
),
comment_counts AS (
    SELECT c.parent_author, c.parent_permlink,
           COUNT(DISTINCT c.author) AS n_commenters,
           MIN(DATEDIFF(MINUTE, fp.post_created, c.created)) AS first_comment_minutes
    FROM Comments c
    INNER JOIN first_post fp ON c.parent_author = fp.author AND c.parent_permlink = fp.permlink
    WHERE c.depth = 1
      AND c.created >= '2023-01-01' AND c.created < '2024-03-01'
      AND c.author <> fp.author
    GROUP BY c.parent_author, c.parent_permlink
),
retained AS (
    SELECT DISTINCT co.name AS author
    FROM cohort co
    INNER JOIN Comments c ON c.author = co.name
    WHERE c.depth = 0
      AND c.created >= DATEADD(day, 90, co.acc_created)
      AND c.created <= DATEADD(day, 180, co.acc_created)
)
SELECT
    'nigeria' AS country,
    CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END AS retained,
    COUNT(*) AS n_posts,
    ROUND(AVG(CAST(ISNULL(vc.n_voters, 0) AS FLOAT)), 2) AS avg_voters,
    ROUND(AVG(CAST(ISNULL(cc.n_commenters, 0) AS FLOAT)), 2) AS avg_commenters,
    ROUND(AVG(CAST(cc.first_comment_minutes AS FLOAT)), 0) AS avg_first_comment_min,
    SUM(CASE WHEN cc.n_commenters >= 1 THEN 1 ELSE 0 END) AS posts_with_any_comment
FROM first_post fp
LEFT JOIN vote_counts vc ON vc.author = fp.author AND vc.permlink = fp.permlink
LEFT JOIN comment_counts cc ON cc.parent_author = fp.author AND cc.parent_permlink = fp.permlink
LEFT JOIN retained r ON r.author = fp.author
GROUP BY CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END
ORDER BY retained DESC
