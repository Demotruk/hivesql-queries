SELECT TOP 20
    name,
    hbd_interest_rate,
    votes,
    hbd_exchange_rate_base,
    hbd_exchange_rate_quote
FROM Witnesses
WHERE signing_key != 'STM1111111111111111111111111111111114T1Anm'
ORDER BY votes DESC
