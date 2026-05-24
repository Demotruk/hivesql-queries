-- Sample @wang (2016) and @andyluy (2017) comment content to see if they were verifiers
SELECT TOP 4
    author,
    parent_author,
    created,
    LEFT(body, 600) AS body_snippet
FROM Comments
WHERE author = 'wang'
  AND depth > 0
  AND created >= '2016-07-01'
  AND created < '2016-08-01'
ORDER BY created
