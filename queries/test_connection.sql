SELECT TOP 5 author, created, title
FROM Comments
WHERE depth = 0
  AND json_metadata LIKE '%"spanish"%'
ORDER BY created DESC
