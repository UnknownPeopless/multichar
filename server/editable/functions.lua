-- ============================================================
--  EDITABLE SERVER FUNCTIONS
--  Customize citizen ID generation, starter items, and logging
-- ============================================================

-- Generate a unique citizen ID in the format "ABC12345"
function GenerateCitizenId()
    local rows = MySQL.query.await('SELECT citizenid FROM players')
    local existing = {}
    if rows then
        for _, row in ipairs(rows) do
            existing[row.citizenid] = true
        end
    end

    local letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local id
    repeat
        id = ""
        for _ = 1, 3 do
            local r = math.random(1, 26)
            id = id .. letters:sub(r, r)
        end
        for _ = 1, 5 do
            id = id .. math.random(0, 9)
        end
    until not existing[id]

    return id
end

-- Give starter items to a newly created character
-- Configure items in Config.StarterItems (config.lua)
function GiveStarterItems(src, citizenId)
    if not Config.StarterItems or #Config.StarterItems == 0 then return end

    for _, item in ipairs(Config.StarterItems) do
        if item.customExport then
            pcall(function()
                if GetResourceState('qbx_idcard') == 'started' then
                    exports.qbx_idcard:AddIdCard(src, item.item, item.amount)
                elseif GetResourceState('um-idcard') == 'started' then
                    exports['um-idcard']:GiveIdCard(src, citizenId)
                elseif GetResourceState('bl_idcard') == 'started' then
                    exports['bl_idcard']:AddIdCard(src, item.item, item.amount)
                end
            end)
        else
            pcall(function()
                exports['qb-inventory']:AddItem(src, item.item, item.amount, nil, {})
            end)
        end
    end
end

-- Log a character action (create / load / delete)
-- Configure logger in Config.Logs (config.lua)
function LogEvent(src, citizenId, action)
    if not Config.Logs.Status then return end

    local playerName = GetPlayerName(src)
    local steam       = Framework:GetIdentifier(src)
    local message    = ("[um-multicharacter] %s | Player: %s | Steam: %s | CitizenID: %s"):format(
        action:upper(), playerName, tostring(steam), citizenId)

    if Config.Logs.Logger == 'discord' then
        -- Add your Discord webhook logic here
        Debug(message, "info")
    elseif Config.Logs.Logger == 'fivemerr' then
        pcall(function() exports['fivemerr']:logEvent(message) end)
    elseif Config.Logs.Logger == 'ox' then
        pcall(function() lib.logger(src, action, message) end)
    end
end
