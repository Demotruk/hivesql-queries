-- Verification / social-proof requests left as comments on #introduceyourself posts
-- Match common phrases used by abuse fighters (steemcleaners, hivewatchers, guiltyparties, adm, etc.)
-- and capture the year + author of the intro post and commenter
SELECT
    YEAR(reply.created) AS yr,
    COUNT(*) AS verification_comments,
    COUNT(DISTINCT reply.parent_author) AS distinct_intros_flagged,
    COUNT(DISTINCT reply.author) AS distinct_verifiers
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
GROUP BY YEAR(reply.created)
ORDER BY yr
