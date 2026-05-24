-- Ritual-form comparison (2023 cohort only — safe scope)
-- Tests whether the +10pp retention boost observed for intro-tag users is
-- specific to the tag, or a property of initiation rituals in general.
--
-- Groups:
--   A: first top-level post used category='introduceyourself'
--   B: first top-level post was in a welcome/onboarding community
--        (Aliento, Hive Learners, Introduce Yourself community)
--   C: first top-level post anywhere else (topical communities or bare tags)
--
-- Retention = posted any top-level post between days 90-180 after account creation.
--
-- Safety: cohort narrowed to one year; all Comments reads are joined on cohort.author
-- with a per-user date bound, no body/json_metadata scans.

WITH cohort AS (
    SELECT name, created AS acc_created
    FROM Accounts
    WHERE created >= '2023-01-01' AND created < '2024-01-01'
),
cohort_posts AS (
    -- Top-level posts by cohort members within their first 180 days.
    -- Join is author-indexed; date bound is per-user.
    SELECT co.name AS author, co.acc_created, c.category, c.created
    FROM cohort co
    INNER JOIN Comments c ON c.author = co.name
    WHERE c.depth = 0
      AND c.created >= co.acc_created
      AND c.created <= DATEADD(day, 180, co.acc_created)
),
first_post AS (
    SELECT author, acc_created, category,
           ROW_NUMBER() OVER (PARTITION BY author ORDER BY created) AS rn
    FROM cohort_posts
    WHERE created <= DATEADD(day, 30, acc_created)
),
classified AS (
    SELECT
        author,
        acc_created,
        CASE
            WHEN category = 'introduceyourself' THEN 'A_intro_tag'
            WHEN category IN ('hive-110011','hive-153850','hive-109667')
                THEN 'B_welcome_community'
            ELSE 'C_topical'
        END AS ritual_group
    FROM first_post
    WHERE rn = 1
),
retained AS (
    SELECT DISTINCT author
    FROM cohort_posts
    WHERE created >= DATEADD(day, 90, acc_created)
      AND created <= DATEADD(day, 180, acc_created)
)
SELECT
    cl.ritual_group,
    COUNT(*) AS total_posters,
    SUM(CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END) AS retained,
    ROUND(100.0 * SUM(CASE WHEN r.author IS NOT NULL THEN 1 ELSE 0 END)
          / NULLIF(COUNT(*), 0), 2) AS retention_pct
FROM classified cl
LEFT JOIN retained r ON r.author = cl.author
GROUP BY cl.ritual_group
ORDER BY cl.ritual_group
