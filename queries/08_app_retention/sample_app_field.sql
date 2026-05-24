-- Sample json_metadata app field to understand format across eras
SELECT TOP 50
    author,
    created,
    JSON_VALUE(json_metadata, '$.app') AS app_raw,
    LEFT(json_metadata, 200) AS meta_preview
FROM Comments
WHERE depth = 0
  AND created >= '2024-01-01' AND created < '2024-02-01'
ORDER BY created
