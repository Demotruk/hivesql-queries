-- Verifier accounts by year with tight pattern
SELECT
    reply.author AS verifier,
    YEAR(reply.created) AS yr,
    COUNT(*) AS requests
FROM Comments reply
INNER JOIN Comments intro ON intro.author = reply.parent_author
                         AND intro.permlink = reply.parent_permlink
WHERE reply.depth > 0
  AND intro.depth = 0
  AND intro.category = 'introduceyourself'
  AND (
      reply.body LIKE '%handwritten sign%'
      OR reply.body LIKE '%handwritten note%'
      OR reply.body LIKE '%holding a sign%'
      OR reply.body LIKE '%photo of yourself holding%'
      OR reply.body LIKE '%keybase%proof%'
      OR reply.body LIKE '%confirm your authorship%'
      OR reply.body LIKE '%identity theft%'
      OR reply.body LIKE '%identity deception%'
      OR reply.body LIKE '%verify your authorship%'
      OR reply.body LIKE '%add a hyperlink to Steemit%'
      OR reply.body LIKE '%add a hyperlink to Hive%'
      OR reply.body LIKE '%mention of Steemit%'
      OR reply.body LIKE '%mention of Hive%'
      OR reply.body LIKE '%link your Twitter%'
      OR reply.body LIKE '%tweet from your%Twitter%'
      OR reply.body LIKE '%verified users tend to receive%'
  )
GROUP BY reply.author, YEAR(reply.created)
HAVING COUNT(*) >= 3
ORDER BY yr, requests DESC
