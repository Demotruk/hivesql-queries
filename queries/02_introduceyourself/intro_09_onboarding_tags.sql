-- Competing / newer onboarding tags and communities that may have replaced #introduceyourself
-- Focus on the Hive era (post March 2020)
SELECT
    category,
    YEAR(created) AS yr,
    COUNT(*) AS posts,
    COUNT(DISTINCT author) AS authors
FROM Comments
WHERE depth = 0
  AND created >= '2020-01-01'
  AND category IN (
      'introduceyourself',
      'newbie',
      'hive-onboarding',
      'hiveonboarding',
      'hive-newbie',
      'newcomers',
      'hello',
      'introduction',
      'presentacion',
      'hiveintro',
      'presentacion-oficial',
      'holahive',
      'hive-welcome',
      'hellohive',
      'firstpost',
      'welcome'
  )
GROUP BY category, YEAR(created)
ORDER BY yr, posts DESC
