-- What is the current HBD in savings earning interest?
SELECT
    savings_balance AS hbd_in_savings,
    balance AS hbd_liquid
FROM Accounts
WHERE savings_balance > 0
ORDER BY savings_balance DESC
