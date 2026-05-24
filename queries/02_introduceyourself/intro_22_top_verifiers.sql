-- Top accounts posting verification requests on intro posts
SELECT TOP 40
    reply.author AS verifier,
    COUNT(*) AS requests,
    COUNT(DISTINCT reply.parent_author) AS distinct_intros_flagged,
    MIN(reply.created) AS first_request,
    MAX(reply.created) AS last_request
FROM Comments reply
INNER JOIN Comments intro ON intro.author = reply.parent_author
                         AND intro.permlink = reply.parent_permlink
WHERE reply.depth > 0
  AND intro.depth = 0
  AND intro.category = 'introduceyourself'
  AND (
      reply.body LIKE '%verif%identit%'
      OR reply.body LIKE '%verify%yourself%'
      OR reply.body LIKE '%verify%account%'
      OR reply.body LIKE '%prove%your%identity%'
      OR reply.body LIKE '%handwritten%sign%'
      OR reply.body LIKE '%handwritten%note%'
      OR reply.body LIKE '%photo%holding%sign%'
      OR reply.body LIKE '%keybase%proof%'
      OR reply.body LIKE '%social%proof%'
      OR reply.body LIKE '%tweet%from%your%'
      OR reply.body LIKE '%link%your%twitter%'
      OR reply.body LIKE '%please%verify%'
      OR reply.body LIKE '%prove%you%are%'
      OR reply.body LIKE '%we%need%verification%'
      OR reply.body LIKE '%can%you%verify%'
      OR reply.body LIKE '%identity%confirm%'
      OR reply.body LIKE '%confirm%your%identity%'
  )
GROUP BY reply.author
ORDER BY COUNT(*) DESC
