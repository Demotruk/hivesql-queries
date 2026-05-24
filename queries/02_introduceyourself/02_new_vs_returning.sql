WITH first_post AS (
    SELECT author, MIN(created) AS first_date
    FROM Comments
    WHERE depth = 0
      AND json_metadata LIKE '%"spanish"%'
    GROUP BY author
)
SELECT
    YEAR(c.created) AS yr,
    MONTH(c.created) AS mo,
    COUNT(DISTINCT CASE
        WHEN YEAR(f.first_date) = YEAR(c.created) AND MONTH(f.first_date) = MONTH(c.created)
        THEN c.author END) AS new_authors,
    COUNT(DISTINCT CASE
        WHEN NOT (YEAR(f.first_date) = YEAR(c.created) AND MONTH(f.first_date) = MONTH(c.created))
        THEN c.author END) AS returning_authors
FROM Comments c
JOIN first_post f ON c.author = f.author
WHERE c.depth = 0
  AND c.json_metadata LIKE '%"spanish"%'
  AND c.created >= '2020-01-01'
GROUP BY YEAR(c.created), MONTH(c.created)
ORDER BY yr, mo
