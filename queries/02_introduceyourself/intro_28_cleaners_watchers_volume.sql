-- Total comment volume from @steemcleaners and @hivewatchers on intro posts per year
-- A broader measure of institutional anti-abuse engagement (not pattern-restricted)
SELECT
    YEAR(reply.created) AS yr,
    reply.author AS anti_abuse_account,
    COUNT(*) AS comments_on_intros,
    COUNT(DISTINCT reply.parent_author) AS distinct_intros
FROM Comments reply
INNER JOIN Comments intro ON intro.author = reply.parent_author
                         AND intro.permlink = reply.parent_permlink
WHERE reply.depth > 0
  AND intro.depth = 0
  AND intro.category = 'introduceyourself'
  AND reply.author IN ('steemcleaners','hivewatchers','guiltyparties','spaminator','cheetah','adm','logic','buildawhale')
GROUP BY YEAR(reply.created), reply.author
ORDER BY yr, comments_on_intros DESC
