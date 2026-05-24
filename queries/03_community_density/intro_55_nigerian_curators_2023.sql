-- Top voters on Nigerian first-posts in 2023 with their profile locations.
-- Mirrors the Aliento curators query — tests whether Nigerian-led curation infrastructure already exists.
WITH nigerian_cohort AS (
    SELECT name, created AS acc_created
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
      AND (posting_json_metadata LIKE '%nigeria%' OR posting_json_metadata LIKE '%lagos%'
        OR posting_json_metadata LIKE '%abuja%' OR posting_json_metadata LIKE '%ibadan%'
        OR posting_json_metadata LIKE '%enugu%' OR posting_json_metadata LIKE '%port harcourt%'
        OR posting_json_metadata LIKE '%ilorin%')
),
nigerian_first_posts AS (
    SELECT * FROM (
        SELECT
            co.name AS author, co.acc_created, c.permlink, c.created,
            ROW_NUMBER() OVER (PARTITION BY co.name ORDER BY c.created) AS rn
        FROM nigerian_cohort co
        INNER JOIN Comments c ON c.author = co.name
        WHERE c.depth = 0
          AND c.created >= co.acc_created
          AND c.created <= DATEADD(day, 30, co.acc_created)
    ) x
    WHERE rn = 1
),
voters AS (
    SELECT v.voter, COUNT(*) AS vote_count
    FROM nigerian_first_posts p
    INNER JOIN TxVotes v ON v.author = p.author AND v.permlink = p.permlink
    WHERE v.timestamp >= '2023-01-01' AND v.timestamp < '2024-02-01'
    GROUP BY v.voter
)
SELECT TOP 50
    v.voter,
    v.vote_count,
    a.created AS account_created,
    LEFT(CAST(a.posting_json_metadata AS NVARCHAR(MAX)), 400) AS profile_snippet
FROM voters v
LEFT JOIN Accounts a ON a.name = v.voter
ORDER BY v.vote_count DESC
