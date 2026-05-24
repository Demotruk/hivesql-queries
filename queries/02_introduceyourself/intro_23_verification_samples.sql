-- Sample actual verification request comment texts (first 400 chars)
-- To confirm the phrase patterns caught real verification requests
SELECT TOP 30
    reply.author AS verifier,
    reply.parent_author AS flagged_account,
    reply.created,
    LEFT(reply.body, 500) AS body_snippet
FROM Comments reply
INNER JOIN Comments intro ON intro.author = reply.parent_author
                         AND intro.permlink = reply.parent_permlink
WHERE reply.depth > 0
  AND intro.depth = 0
  AND intro.category = 'introduceyourself'
  AND reply.created >= '2019-01-01'
  AND reply.created < '2020-01-01'
  AND (
      reply.body LIKE '%verif%identit%'
      OR reply.body LIKE '%please%verify%'
      OR reply.body LIKE '%handwritten%sign%'
      OR reply.body LIKE '%social%proof%'
      OR reply.body LIKE '%tweet%from%your%'
  )
ORDER BY reply.created
