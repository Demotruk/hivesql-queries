-- Engagement density on first-posts (2023 cohort): distinct voters, distinct commenters,
-- time-to-first-comment, split by Spanish-tag, country bucket, and retention outcome.
-- Tests whether density predicts retention within each language/country group,
-- or whether retention is mostly self-selection.
WITH cohort AS (
    SELECT name, created AS acc_created, posting_json_metadata
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
),
first_post AS (
    SELECT * FROM (
        SELECT
            co.name AS author, co.acc_created, co.posting_json_metadata,
            c.permlink, c.created AS post_created, c.json_metadata,
            ROW_NUMBER() OVER (PARTITION BY co.name ORDER BY c.created) AS rn
        FROM cohort co
        INNER JOIN Comments c ON c.author = co.name
        WHERE c.depth = 0
          AND c.created >= co.acc_created
          AND c.created <= DATEADD(day, 30, co.acc_created)
    ) x
    WHERE rn = 1
),
classified AS (
    SELECT
        author, acc_created, posting_json_metadata, permlink, post_created,
        CASE
            WHEN json_metadata LIKE '%"spanish"%'
              OR json_metadata LIKE '%"espanol"%'
              OR json_metadata LIKE N'%"español"%'
              OR json_metadata LIKE '%"esp"%' THEN 1 ELSE 0
        END AS is_spanish,
        CASE
            WHEN posting_json_metadata LIKE '%venezuela%' OR posting_json_metadata LIKE '%caracas%'
              OR posting_json_metadata LIKE '%maracaibo%' OR posting_json_metadata LIKE '%vzla%'
              OR posting_json_metadata LIKE '%zulia%' OR posting_json_metadata LIKE '%maracay%' THEN 'venezuela'
            WHEN posting_json_metadata LIKE '%cuba%' OR posting_json_metadata LIKE '%habana%'
              OR posting_json_metadata LIKE '%havana%' OR posting_json_metadata LIKE '%holguin%' THEN 'cuba'
            ELSE 'other'
        END AS country_bucket
    FROM first_post
),
vote_counts AS (
    SELECT v.author, v.permlink, COUNT(DISTINCT v.voter) AS n_voters
    FROM TxVotes v
    INNER JOIN classified cl ON v.author = cl.author AND v.permlink = cl.permlink
    WHERE v.timestamp >= '2023-01-01' AND v.timestamp < '2024-03-01'
    GROUP BY v.author, v.permlink
),
comment_counts AS (
    SELECT c.parent_author AS post_author, c.parent_permlink AS post_permlink,
           COUNT(DISTINCT c.author) AS n_commenters,
           MIN(DATEDIFF(MINUTE, cl.post_created, c.created)) AS first_comment_minutes
    FROM Comments c
    INNER JOIN classified cl ON c.parent_author = cl.author AND c.parent_permlink = cl.permlink
    WHERE c.depth = 1
      AND c.created >= '2023-01-01' AND c.created < '2024-03-01'
      AND c.author <> cl.author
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
    cl.is_spanish,
    cl.country_bucket,
    CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END AS retained,
    COUNT(*) AS n_posts,
    ROUND(AVG(CAST(ISNULL(vc.n_voters, 0) AS FLOAT)), 2) AS avg_voters,
    ROUND(AVG(CAST(ISNULL(cc.n_commenters, 0) AS FLOAT)), 2) AS avg_commenters,
    ROUND(AVG(CAST(cc.first_comment_minutes AS FLOAT)), 0) AS avg_first_comment_min,
    SUM(CASE WHEN cc.n_commenters >= 1 THEN 1 ELSE 0 END) AS posts_with_any_comment
FROM classified cl
LEFT JOIN vote_counts vc ON vc.author = cl.author AND vc.permlink = cl.permlink
LEFT JOIN comment_counts cc ON cc.post_author = cl.author AND cc.post_permlink = cl.permlink
LEFT JOIN retained r ON r.author = cl.author
GROUP BY cl.is_spanish, cl.country_bucket, CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END
ORDER BY cl.is_spanish DESC, cl.country_bucket, retained DESC
