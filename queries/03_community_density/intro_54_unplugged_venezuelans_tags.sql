-- What tags/categories are non-Spanish-tagged Venezuelan first-posters using?
-- 2023 cohort, Venezuela location, but no Spanish/espanol tag in their first post.
-- Tells us if they're addressable (posting Spanish content via other tags)
-- or genuinely posting for non-Hispanic audiences.
WITH cohort AS (
    SELECT name, created AS acc_created, posting_json_metadata
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
      AND (posting_json_metadata LIKE '%venezuela%' OR posting_json_metadata LIKE '%caracas%'
        OR posting_json_metadata LIKE '%maracaibo%' OR posting_json_metadata LIKE '%vzla%'
        OR posting_json_metadata LIKE '%zulia%' OR posting_json_metadata LIKE '%maracay%')
),
first_post AS (
    SELECT * FROM (
        SELECT
            co.name AS author, co.acc_created, c.permlink, c.created,
            c.category, c.json_metadata, c.body,
            ROW_NUMBER() OVER (PARTITION BY co.name ORDER BY c.created) AS rn
        FROM cohort co
        INNER JOIN Comments c ON c.author = co.name
        WHERE c.depth = 0
          AND c.created >= co.acc_created
          AND c.created <= DATEADD(day, 30, co.acc_created)
    ) x
    WHERE rn = 1
),
unplugged AS (
    SELECT * FROM first_post
    WHERE NOT (json_metadata LIKE '%"spanish"%'
        OR json_metadata LIKE '%"espanol"%'
        OR json_metadata LIKE N'%"español"%'
        OR json_metadata LIKE '%"esp"%')
)
SELECT
    category,
    COUNT(*) AS n_posts,
    SUM(CASE WHEN body LIKE N'% el %' OR body LIKE N'% la %' OR body LIKE N'% que %'
              OR body LIKE N'% los %' OR body LIKE N'% para %' OR body LIKE N'% una %' THEN 1 ELSE 0 END) AS likely_spanish_body,
    SUM(CASE WHEN json_metadata LIKE '%"hive-110011"%' OR category = 'hive-110011' THEN 1 ELSE 0 END) AS aliento_community,
    SUM(CASE WHEN json_metadata LIKE '%venezuela%' THEN 1 ELSE 0 END) AS has_venezuela_tag
FROM unplugged
GROUP BY category
ORDER BY COUNT(*) DESC
