SELECT
    id,
    creator,
    subject,
    daily_pay,
    total_votes,
    start_date,
    end_date
FROM Proposals
ORDER BY daily_pay DESC
