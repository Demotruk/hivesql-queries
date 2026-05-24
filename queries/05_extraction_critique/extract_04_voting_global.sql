-- Q4: Voting participation per voter, run ONE YEAR at a time.
-- TxVotes is huge; avoid multi-year scans. Run separately for each year.
-- Merge yearly CSVs in pandas, then merge with cohort.
-- Usage: replace YEAR_START/YEAR_END placeholders before running.
SELECT voter,
       COUNT(*) AS total_votes
FROM TxVotes
WHERE timestamp >= '2021-01-01'
  AND timestamp < '2022-01-01'
GROUP BY voter
