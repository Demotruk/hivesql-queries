
WITH new_accounts AS (
    SELECT name
    FROM Accounts
    WHERE created >= '2017-01-01' AND created < '2018-01-01'
),
first_post AS (
    SELECT
        c.author,
        MIN(c.created) AS first_created
    FROM Comments c
    INNER JOIN new_accounts na ON c.author = na.name
    WHERE c.depth = 0
      AND c.created >= '2017-01-01'
    GROUP BY c.author
)
SELECT
    fp.author,
    c.pending_payout_value + c.total_payout_value + c.curator_payout_value AS first_post_payout
FROM first_post fp
INNER JOIN Comments c
    ON c.author = fp.author
    AND c.created = fp.first_created
    AND c.depth = 0
