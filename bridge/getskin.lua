-- ============================================================
--  SKIN BRIDGE
--  Returns model (string) + skinData (table) for a given
--  citizenId. Supports all major clothing resources.
-- ============================================================

lib.callback.register("um-multicharacter:server:getSkin", function(src, citizenId)
    if not citizenId then return false, false end

    -- bl_appearance
    if GetResourceState('bl_appearance') == 'started' then
        local result = MySQL.query.await(
            'SELECT model, skin FROM player_appearances WHERE citizenid = ?', { citizenId })
        if result and result[1] then
            local skinData = type(result[1].skin) == "string"
                and json.decode(result[1].skin) or result[1].skin
            return result[1].model or "mp_m_freemode_01", skinData
        end

    -- illenium-appearance
    elseif GetResourceState('illenium-appearance') == 'started' then
        local result = MySQL.query.await(
            'SELECT model, skin FROM playerskins WHERE citizenid = ? AND active = 1 ORDER BY id DESC LIMIT 1',
            { citizenId })
        if result and result[1] then
            local skinData = type(result[1].skin) == "string"
                and json.decode(result[1].skin) or result[1].skin
            return result[1].model or "mp_m_freemode_01", skinData
        end

    -- crm-appearance
    elseif GetResourceState('crm-appearance') == 'started' then
        local result = MySQL.query.await(
            'SELECT model, skin FROM playerskins WHERE citizenid = ?', { citizenId })
        if result and result[1] then
            local skinData = type(result[1].skin) == "string"
                and json.decode(result[1].skin) or result[1].skin
            return result[1].model or "mp_m_freemode_01", skinData
        end

    -- rcore_clothing
    elseif GetResourceState('rcore_clothing') == 'started' then
        local result = MySQL.query.await(
            'SELECT model, skin FROM playerskins WHERE citizenid = ?', { citizenId })
        if result and result[1] then
            local skinData = type(result[1].skin) == "string"
                and json.decode(result[1].skin) or result[1].skin
            return result[1].model or "mp_m_freemode_01", skinData
        end

    -- Default: qb-clothing / fivem-appearance (playerskins table)
    else
        local result = MySQL.query.await(
            'SELECT skin FROM playerskins WHERE citizenid = ?', { citizenId })
        if result and result[1] then
            local skinData = type(result[1].skin) == "string"
                and json.decode(result[1].skin) or result[1].skin
            local model = (skinData and skinData.model) or "mp_m_freemode_01"
            return model, skinData
        end
    end

    return false, false
end)
