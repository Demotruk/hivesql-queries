-- Tighter search: only high-precision verification request signatures
-- These phrases are essentially only used in identity-verification context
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
      -- Classic social-proof photo request
      reply.body LIKE '%handwritten sign%'
      OR reply.body LIKE '%handwritten note%'
      OR reply.body LIKE '%holding a sign%'
      OR reply.body LIKE '%photo of yourself holding%'
      -- Keybase / crypto proof
      OR reply.body LIKE '%keybase%proof%'
      -- Steemcleaners / Hivewatchers standardized language
      OR reply.body LIKE '%confirm your authorship%'
      OR reply.body LIKE '%identity theft%'
      OR reply.body LIKE '%identity deception%'
      OR reply.body LIKE '%verify your authorship%'
      OR reply.body LIKE '%add a hyperlink to Steemit%'
      OR reply.body LIKE '%add a hyperlink to Hive%'
      OR reply.body LIKE '%mention of Steemit%'
      OR reply.body LIKE '%mention of Hive%'
      -- Social-media cross-posting proof
      OR reply.body LIKE '%link your Twitter%'
      OR reply.body LIKE '%tweet from your%Twitter%'
      OR reply.body LIKE '%post a link%your%twitter%'
      OR reply.body LIKE '%verified users tend to receive%'
  )
GROUP BY YEAR(reply.created)
ORDER BY yr
