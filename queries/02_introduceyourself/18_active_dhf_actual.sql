-- Active proposals that are currently being funded
-- Must be: started, not ended, and have more votes than the return proposal
SELECT
    p.id,
    p.creator,
    p.subject,
    p.daily_pay,
    p.total_votes,
    p.start_date,
    p.end_date,
    ret.total_votes AS return_proposal_votes,
    CASE WHEN p.total_votes > ret.total_votes THEN 'FUNDED' ELSE 'NOT FUNDED' END AS funding_status
FROM Proposals p
CROSS JOIN (SELECT total_votes FROM Proposals WHERE id = 0) ret
WHERE p.id != 0
  AND p.start_date <= GETUTCDATE()
  AND p.end_date >= GETUTCDATE()
  AND p.daily_pay < 1000000  -- exclude spam
ORDER BY p.total_votes DESC
