-- Q3: Comments received per author (parent_author aggregation).
-- For depth>0 comments, parent_author is who received the reply.
-- Merge with cohort to compute comment give/receive balance by country.
SELECT parent_author AS author,
       COUNT(*) AS comments_received
FROM Comments
WHERE depth > 0
  AND created >= '2021-01-01'
  AND created < '2026-06-01'
GROUP BY parent_author
