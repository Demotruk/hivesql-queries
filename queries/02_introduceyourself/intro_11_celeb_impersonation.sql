-- Look for likely celebrity/organization impersonation on intro posts
-- Common impersonated figures in Steem/Hive era: Elon Musk, Kanye, Trump, Obama, etc.
SELECT
    author,
    permlink,
    title,
    created,
    CAST(total_payout_value AS float) + CAST(curator_payout_value AS float) AS total_payout,
    net_votes,
    net_rshares
FROM Comments
WHERE depth = 0
  AND category = 'introduceyourself'
  AND (
      author LIKE '%elonmusk%'
      OR author LIKE '%kanye%'
      OR author LIKE '%obama%'
      OR author LIKE '%trump%'
      OR author LIKE '%vitalik%'
      OR author LIKE '%satoshi%'
      OR author LIKE '%coinbase%'
      OR author LIKE '%winklevoss%'
      OR author LIKE '%zuckerberg%'
      OR author LIKE '%bieber%'
      OR author LIKE '%mcaffee%'
      OR author LIKE '%mcafee%'
      OR author LIKE '%nakamoto%'
      OR author LIKE '%taylorswift%'
      OR author LIKE '%billgates%'
      OR author LIKE '%jkrowling%'
      OR author LIKE '%ladygaga%'
      OR author LIKE '%rihanna%'
      OR title LIKE '%Elon Musk%'
      OR title LIKE '%Satoshi%'
      OR title LIKE '%Vitalik%'
  )
ORDER BY ABS(net_rshares) DESC
