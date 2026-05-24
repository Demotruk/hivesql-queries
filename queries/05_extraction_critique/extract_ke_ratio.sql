SELECT
    a.name AS author,
    a.posting_rewards,
    a.curation_rewards,
    a.vesting_shares,
    a.delegated_vesting_shares,
    a.received_vesting_shares
FROM Accounts a
WHERE a.name IN (
    'a4d','aadae20','aanieves','aapi','aapiqa','aarin-adebiyi','aarolita',
    'aaroncobain','aaronm04','aaronsant5','aaroonjlarab','aatele','abaddon15',
    'abaeze','abangbray','abatoms','abbandonato98','abbydays','abbyswizabby'
)
