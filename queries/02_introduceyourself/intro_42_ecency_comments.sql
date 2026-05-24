-- Did @ecency (post-rebrand from eSteem/@esteemapp) continue the automated
-- welcome-comment behaviour on intro posts? Narrow, fast query.
SELECT
    reply.author,
    YEAR(reply.created) AS yr,
    COUNT(*) AS comments_on_intros,
    COUNT(DISTINCT reply.parent_author) AS distinct_intros,
    MIN(reply.created) AS first_comment,
    MAX(reply.created) AS last_comment
FROM Comments reply
INNER JOIN Comments intro ON intro.author = reply.parent_author
                         AND intro.permlink = reply.parent_permlink
WHERE reply.depth > 0
  AND intro.depth = 0
  AND intro.category = 'introduceyourself'
  AND reply.author IN ('esteemapp','ecency','good-karma','ecency-points','ecency.stats')
GROUP BY reply.author, YEAR(reply.created)
ORDER BY reply.author, yr
