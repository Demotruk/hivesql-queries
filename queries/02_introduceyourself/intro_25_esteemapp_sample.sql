-- Sample @esteemapp verification/welcome comment text
SELECT TOP 10
    parent_author,
    created,
    LEFT(body, 1200) AS body_snippet
FROM Comments
WHERE author = 'esteemapp'
  AND depth > 0
  AND created >= '2019-01-01'
  AND created < '2019-06-01'
ORDER BY created
