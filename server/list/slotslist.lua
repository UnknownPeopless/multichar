local Slots = {}

-- Add the user's steam identifier and how many slots they want to have in total
-- Example: steam:110000100xxxxxx (use the raw value without the "steam:" prefix)
-- Replace to (delete prefix): 110000100xxxxxx

-- @ If Slots.DiscordPerm.status is false | for manual steam identifier setup
-- This does not include Config.DefaultSlots, it sets the direct slot limit of the character

Slots.List = {
    -- {steam = "xxxx1", totalSlot = 9},
    -- {steam = "xxxx2", totalSlot = 7},
    -- {steam = "xxxx3", totalSlot = 3},
    -- {steam = "xxxx4", totalSlot = 4},
    -- {steam = "xxxx5", totalSlot = 1},
}

-- This structure configures extra slot allocations based on Discord roles.
-- The `Slots.DiscordPerm` structure allows you to assign additional slots to users
-- based on specific Discord roles that they possess

Slots.DiscordPerm = {
    status = false,                           -- Set to true to enable this feature, or false to disable it.
    role = {
        { id = "roleid", addExtraSlot = 20 }, -- Example: Users with this role will have 20 + Config.DefaultSlots = 25 in total.
        { id = "roleid", addExtraSlot = 3 },  -- Replace 'roleid' with your Discord role ID and specify the total extra slots.
        { id = "roleid", addExtraSlot = 4 },  -- Repeat this pattern for as many roles as you need.
        { id = "roleid", addExtraSlot = 5 },
        { id = "roleid", addExtraSlot = 6 },
    }
}

Slots.CustomDeleteCharacterAccess = {
    status = false, -- Set to true to enable this feature, or false to disable it.
    list = {
        --"xxxxxxxxxxxxxxx1", -- steam identifier without the "steam:" prefix
        --"xxxxxxxxxxxxxxx2",
    }
}

return Slots
