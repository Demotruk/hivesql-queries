-- Try to get historical HBD supply data from account history or operations
-- The Accounts table only has current state, but we can look at
-- the hive.fund balance over time through transfer operations

-- Alternative: check if there's a DynamicGlobalProperties history
-- Let's try to estimate from the Comments payout data and known HBD creation sources

-- Simplest approach: get the current hive.fund HBD balance, and the total HBD supply
-- Then look at historical data from @arcange or @dalz posts

-- Actually, let's check if there's a VOFundHistory or similar table
SELECT TOP 5 * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME LIKE '%Global%' OR TABLE_NAME LIKE '%Supply%' OR TABLE_NAME LIKE '%Fund%'
