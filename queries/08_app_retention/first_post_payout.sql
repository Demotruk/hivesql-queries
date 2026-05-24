-- Get first-post payout for accounts created in a given year
-- Merges with cohort data in Python to add app field

WITH new_accounts AS (
    SELECT name
    FROM Accounts
    WHERE created >= '__YEAR_START__' AND created < '__YEAR_END__'
),
first_post AS (
    SELECT
        c.author,
        MIN(c.created) AS first_created
    FROM Comments c
    INNER JOIN new_accounts na ON c.author = na.name
    WHERE c.depth = 0
      AND c.created >= '__YEAR_START__'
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
