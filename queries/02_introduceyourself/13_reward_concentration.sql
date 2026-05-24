-- Reward distribution: how much do top earners take vs everyone else?
-- Per year, rank authors by total payout and show distribution
SELECT yr, total_authors, total_payout,
    top_50_payout, top_50_payout * 100.0 / NULLIF(total_payout, 0) AS top_50_pct,
    top_200_payout, top_200_payout * 100.0 / NULLIF(total_payout, 0) AS top_200_pct
FROM (
    SELECT
        yr,
        COUNT(*) AS total_authors,
        SUM(author_pay) AS total_payout,
        SUM(CASE WHEN rn <= 50 THEN author_pay ELSE 0 END) AS top_50_payout,
        SUM(CASE WHEN rn <= 200 THEN author_pay ELSE 0 END) AS top_200_payout
    FROM (
        SELECT
            YEAR(created) AS yr,
            author,
            SUM(pending_payout_value + total_payout_value + curator_payout_value) AS author_pay,
            ROW_NUMBER() OVER (PARTITION BY YEAR(created) ORDER BY SUM(pending_payout_value + total_payout_value + curator_payout_value) DESC) AS rn
        FROM Comments
        WHERE depth = 0
          AND json_metadata LIKE '%"spanish"%'
          AND created >= '2020-01-01'
        GROUP BY YEAR(created), author
    ) ranked
    GROUP BY yr
) summary
ORDER BY yr
