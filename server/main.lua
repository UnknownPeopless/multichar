Framework.Core(Framework)

-- Disconnect: drop player when they exit via the character selection screen
RegisterNetEvent("um-multicharacter:server:disconnect", function()
    local src = source
    DropPlayer(src, "Disconnected from character selection")
end)

-- GetCharacters: return all saved characters for this player plus the total slot count
lib.callback.register("um-multicharacter:server:GetCharacters", function(src)
    local rows = Framework:GetPlayerQuery(src)
    if not rows or #rows == 0 then
        return false, Config.DefaultSlots
    end

    local characters = {}
    for _, row in ipairs(rows) do
        local charInfo = type(row.charinfo)  == "string" and json.decode(row.charinfo)  or row.charinfo
        local position = type(row.position)  == "string" and json.decode(row.position)  or row.position
        local money    = type(row.money)     == "string" and json.decode(row.money)     or row.money
        local job      = type(row.job)       == "string" and json.decode(row.job)       or row.job

        table.insert(characters, {
            citizenid = row.citizenid,
            cid       = row.cid,
            charinfo  = charInfo,
            position  = position,
            money     = money,
            job       = job,
        })
    end

    return characters, Config.DefaultSlots
end)

-- inputCheck: validate name and date of birth before character creation
lib.callback.register("um-multicharacter:callback:inputCheck", function(src, data)
    if not data or not data.firstname or not data.lastname or not data.birthdate then
        return false
    end

    local year = tonumber(data.birthdate:match("%d%d%d%d$"))
    if year and (year > Config.Dob.Lowest or year < Config.Dob.Highest) then
        TriggerClientEvent("QBCore:Notify", src, Config.Dob.Notify.invalid:format(data.birthdate), "error")
        return false
    end

    local badChar = data.firstname:match("[^%a%s%-']") or data.lastname:match("[^%a%s%-']")
    if badChar then
        TriggerClientEvent("QBCore:Notify", src, Config.Dob.Notify.exploit:format(badChar), "error")
        return false
    end

    return true
end)

-- CustomDeleteCharacterAccess: return true to force-enable delete regardless of Config.DeleteButton
lib.callback.register("um-multicharacter:callback:CustomDeleteCharacterAccess", function(src)
    return false
end)

-- createCharacter: insert a new character and send the player to the default spawn
lib.callback.register("um-multicharacter:server:createCharacter", function(src, data)
    local steam = Framework:GetIdentifier(src)
    if not steam then return end

    local citizenId   = GenerateCitizenId()
    local existing    = Framework:GetPlayerQuery(src)
    local cid         = existing and (#existing + 1) or 1
    local spawnCoords = Config.NewPlayerNoApartmentStartCoords

    local charInfo = {
        firstname   = data.firstname,
        lastname    = data.lastname,
        birthdate   = data.birthdate,
        gender      = data.gender,
        nationality = data.nationality or "USA",
        phone       = tostring(math.random(1000000, 9999999)),
        account     = tostring(math.random(10000000, 99999999)),
    }

    MySQL.insert.await(
        'INSERT INTO players (citizenid, cid, steam, charinfo, position, metadata) VALUES (?, ?, ?, ?, ?, ?)',
        {
            citizenId,
            cid,
            steam,
            json.encode(charInfo),
            json.encode({ x = spawnCoords.x, y = spawnCoords.y, z = spawnCoords.z, w = spawnCoords.w }),
            json.encode({
                inside      = {},
                hunger      = 100,
                thirst      = 100,
                stress      = 0,
                armor       = 0,
                isDead      = false,
                inlaststand = false,
            }),
        }
    )

    LogEvent(src, citizenId, "create")
    GiveStarterItems(src, citizenId)
    Framework:Login(src, citizenId, true)
    Framework:RefreshCommand(src)
    TriggerClientEvent("um-multicharacter:client:defaultSpawn", src)
end)

-- loadUserData: log the player into their selected character and spawn at last known position
lib.callback.register("um-multicharacter:server:loadUserData", function(src, data)
    if not data or not data.citizenid then return end

    Framework:Login(src, data.citizenid, false)
    Framework:RefreshCommand(src)

    local pos = data.position
    if pos then
        local coords = type(pos) == "string" and json.decode(pos) or pos
        TriggerClientEvent("um-multicharacter:client:spawnLastCoords", src, coords)
    else
        TriggerClientEvent("um-multicharacter:client:defaultSpawn", src)
    end

    LogEvent(src, data.citizenid, "load")
end)

-- deleteCharacter: remove all character data from the database
lib.callback.register("um-multicharacter:server:deleteCharacter", function(src, citizenId)
    if not citizenId then return end

    MySQL.query.await('DELETE FROM players WHERE citizenid = ?',      { citizenId })
    MySQL.query.await('DELETE FROM playerskins WHERE citizenid = ?',   { citizenId })

    LogEvent(src, citizenId, "delete")
    TriggerClientEvent("um-multicharacter:client:GetCharacters", src)
end)
