-- Top curators voting on Aliento community (hive-110011) first-posts in 2023.
-- Pulls voter profile.location to test the "Aliento is a Venezuelan diaspora project" hypothesis.
WITH aliento_first_posts AS (
    SELECT TOP 1000 c.author, c.permlink, c.created
    FROM Comments c
    WHERE c.created >= '2023-01-01' AND c.created < '2024-01-01'
      AND c.depth = 0
      AND c.category = 'hive-110011'
),
voters AS (
    SELECT v.voter, COUNT(*) AS vote_count, SUM(CAST(v.weight AS BIGINT)) AS total_weight_units
    FROM aliento_first_posts p
    INNER JOIN TxVotes v ON v.author = p.author AND v.permlink = p.permlink
    WHERE v.timestamp >= '2023-01-01' AND v.timestamp < '2024-02-01'
    GROUP BY v.voter
)
SELECT TOP 50
    v.voter,
    v.vote_count,
    a.created AS account_created,
    LEFT(CAST(a.posting_json_metadata AS NVARCHAR(MAX)), 500) AS profile_snippet
FROM voters v
LEFT JOIN Accounts a ON a.name = v.voter
ORDER BY v.vote_count DESC
