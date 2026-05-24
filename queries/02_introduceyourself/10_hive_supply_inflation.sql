-- Track HBD in the DHF treasury over time using DynamicGlobalProperties snapshots
-- This checks current state
SELECT
    current_supply,
    current_hbd_supply,
    virtual_supply,
    total_vesting_fund_hive,
    hbd_interest_rate,
    hbd_print_rate
FROM DynamicGlobalProperties
