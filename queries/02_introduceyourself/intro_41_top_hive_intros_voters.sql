-- Who voted on the top Hive-era intros?
-- Joins 10 specific high-earning intro posts (2021-2022) to TxVotes
-- Very selective: only 10 posts, so the join to TxVotes is tiny.
WITH top_intros AS (
    SELECT author, permlink FROM (VALUES
        ('mickiewicz','hallo-hive-it-s-me-mickiewicz'),
        ('lapetra','let-us-please-introduce-ourselves'),
        ('ngc1559','hello-people-of-the-planet-hive'),
        ('zapf-brannigan','i-have-never-written-a-blog-before-it-s-a-pleasure-to-meet-you-all-hive-int'),
        ('aceyaan','my-introduction-on-hive'),
        ('ilysarazom','help-ukrainians-in-need'),
        ('misterrogers','kiss-me-im-irish-by-deportation-my-hive-introduction'),
        ('octopus-mtg','an-octopus-sashays-out-of-a-sunken-ship-to-introduce-himself'),
        ('dimasia','introduction-postdobrogo-vechora-mi-z-ukrayini'),
        ('xsuilx','a-mad-scientist-joins-the-fray-my-hive-introduction')
    ) AS t(author, permlink)
)
SELECT
    v.voter,
    COUNT(*) AS votes_cast,
    STRING_AGG(ti.author, ', ') WITHIN GROUP (ORDER BY ti.author) AS voted_on
FROM TxVotes v
INNER JOIN top_intros ti ON ti.author = v.author AND ti.permlink = v.permlink
WHERE v.weight > 0
GROUP BY v.voter
ORDER BY COUNT(*) DESC, v.voter
