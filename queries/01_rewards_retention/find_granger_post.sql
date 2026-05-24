SELECT TOP 20
    title,
    permlink,
    created,
    category
FROM Comments
WHERE author = 'demotruk'
  AND depth = 0
  AND (
    body LIKE '%granger%'
    OR body LIKE '%Granger%'
  )
  AND (
    body LIKE '%user%grow%'
    OR body LIKE '%active user%'
    OR body LIKE '%price%'
    OR body LIKE '%value%'
    OR body LIKE '%network%'
  )
ORDER BY created DESC
