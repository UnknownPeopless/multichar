-- ============================================================
--  SPAWN BRIDGE
--  Isolates players in a private routing bucket during
--  character selection so they don't see other players.
--  Returns them to bucket 0 once they load in.
-- ============================================================

local selectionBuckets = {}

-- Place the player in a unique routing bucket for character selection
lib.callback.register("um-multi:bucket:setRandomBucket", function(src)
    local bucket = 1000 + src
    SetPlayerRoutingBucket(src, bucket)
    selectionBuckets[src] = bucket
    Debug("Player " .. src .. " placed in selection bucket " .. bucket)
end)

-- Return the player to the main world when they finish loading
AddEventHandler(Framework.Events.loadedSP, function(player)
    local src = player and player.PlayerData and player.PlayerData.source
    if not src then src = source end
    if selectionBuckets[src] then
        SetPlayerRoutingBucket(src, 0)
        selectionBuckets[src] = nil
        Debug("Player " .. src .. " returned to bucket 0")
    end
end)

-- Clean up the bucket entry if the player drops before selecting
AddEventHandler("playerDropped", function()
    local src = source
    selectionBuckets[src] = nil
end)
