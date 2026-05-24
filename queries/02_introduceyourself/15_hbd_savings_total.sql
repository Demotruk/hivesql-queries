SELECT
    SUM(CAST(REPLACE(savings_hbd_balance, ' HBD', '') AS FLOAT)) AS total_hbd_in_savings,
    COUNT(CASE WHEN CAST(REPLACE(savings_hbd_balance, ' HBD', '') AS FLOAT) > 0 THEN 1 END) AS accounts_with_savings
FROM Accounts
