-- DHF treasury balance
SELECT name, balance, hbd_balance, savings_balance, savings_hbd_balance, vesting_shares
FROM Accounts
WHERE name IN ('hive.fund', 'steem.dao')
