Framework.Core(Framework)

local skinCache     = {}
local isFirstLoad   = false

RegisterNetEvent("um-clearCacheSkin", function()
    skinCache = {}
    Debug("Skin cache cleared")
end)

local function fadeOutAndWaitForNui()
    SetNui(false)
    SendNUIMessage({ ui = false, bgMusic = Config.BackgroundMusic })
    while IsNuiFocused() do
        Wait(0)
    end
    CamShake()
    DoScreenFadeOut(2000)
    while not IsScreenFadedOut() do
        Wait(0)
    end
end

RegisterNUICallback("characterGenerate", function(citizenId, cb)
    if not isFirstLoad then
        SetEntityVisible(cache.ped, false, false)
        isFirstLoad = true
    end

    if not citizenId then
        warn("Citizenid is nil")
        return
    end

    if not skinCache[citizenId] then
        local modelSM, skinData = lib.callback.await("um-multicharacter:server:getSkin", false, citizenId)
        if modelSM and skinData then
            skinCache[citizenId] = { modelSM = modelSM, skinData = skinData }
            Debug("Skin data loaded")
        else
            SetEntityVisible(cache.ped, false, false)
            warn("Failed to load skin data, check the SQL > your character skin data")
            return cb(1)
        end
    end

    if skinCache[citizenId] then
        local entry = skinCache[citizenId]
        SetModel(entry.modelSM)
        ClothingExports(PlayerPedId(), entry.skinData)
        cache:set("ped", PlayerPedId())
        AnimationPlay()
        SetEntityVisible(cache.ped, true, false)
        Debug("Character generated")
    end

    cb(1)
    Particle()
end)

RegisterNUICallback("createNewCharacter", function(data, cb)
    cb("ok")

    local isValid = lib.callback.await("um-multicharacter:callback:inputCheck", 2000, data)
    if not isValid then return end

    fadeOutAndWaitForNui()

    if data.gender == "male" then
        data.gender = 0
        SetModel("mp_m_freemode_01")
    elseif data.gender == "female" then
        data.gender = 1
        SetModel("mp_f_freemode_01")
    end

    lib.callback.await("um-multicharacter:server:createCharacter", 5000, data)
    ClearAndPlay()
end)

RegisterNUICallback("playGame", function(data, cb)
    cb("ok")
    fadeOutAndWaitForNui()
    lib.callback.await("um-multicharacter:server:loadUserData", 5000, data.data)
    ClearAndPlay()
end)

RegisterNUICallback("photoFilter", function(data, cb)
    cb("ok")
    Debug("Filter: " .. data)
    SetTimecycleModifier(data)
    SetTimecycleModifierStrength(1.0)
end)

RegisterNUICallback("deleteCharacter", function(data, cb)
    cb("ok")
    if not data then return end
    fadeOutAndWaitForNui()
    lib.callback.await("um-multicharacter:server:deleteCharacter", 5000, data)
    ClearAndPlay()
end)

RegisterNUICallback("exit", function(data, cb)
    cb("ok")
    TriggerServerEvent("um-multicharacter:server:disconnect")
end)
