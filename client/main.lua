Framework.Core(Framework)

local isNuiReady = false
local nuiConfig = {
    pages          = Config.Pages,
    speech         = Config.Speech,
    bgMusic        = Config.BackgroundMusic,
    cinematicMode  = Config.CinematicMode,
    deleteButtonStatus = Config.DeleteButton,
    lang           = require("locales." .. Config.Lang)
}

-- Wait for network session to start and NUI to be ready, then begin character selection
CreateThread(function()
    while true do
        Wait(0)
        if NetworkIsSessionStarted() then
            if isNuiReady then
                Wait(300)
                pcall(function()
                    exports.spawnmanager:setAutoSpawn(false)
                end)
                Debug("Network Player Active | Auto Spawn False |" .. PlayerId())
                TriggerEvent("qb-multicharacter:client:chooseChar")
                break
            end
        end
    end
end)

RegisterNUICallback("jsReady", function(data, cb)
    isNuiReady = true
    Debug("JS Ready")
    cb("ok")
end)

RegisterNetEvent("qb-multicharacter:client:chooseChar", function()
    UMShutDownNui()
end)

RegisterNetEvent("um-multicharacter:client:GetCharacters", function()
    SetNui(false)
    SetFollowPedCamViewMode(2)

    local characters, totalSlots = lib.callback.await("um-multicharacter:server:GetCharacters", 5000)

    if characters then
        local customDeleteAccess = lib.callback.await("um-multicharacter:callback:CustomDeleteCharacterAccess")

        local deleteStatus = customDeleteAccess
        if not customDeleteAccess then
            deleteStatus = nuiConfig.deleteButtonStatus
        end

        SendNUIMessage({
            ui              = true,
            myCharacters    = characters,
            Lang            = nuiConfig.lang,
            totalSlots      = totalSlots,
            deleteButtonStatus = deleteStatus,
            pagesList       = nuiConfig.pages,
            speechList      = nuiConfig.speech,
            bgMusic         = nuiConfig.bgMusic,
            cinematicMode   = nuiConfig.cinematicMode
        })
        Debug("Characters Received")
        Debug("Total Number of Slots:" .. totalSlots)
        SetNui(true)
    else
        SendNUIMessage({
            ui            = true,
            Lang          = nuiConfig.lang,
            totalSlots    = totalSlots,
            pagesList     = nuiConfig.pages,
            bgMusic       = nuiConfig.bgMusic,
            cinematicMode = nuiConfig.cinematicMode
        })
        Debug("Character Not Found | New Character Screen Introduced", "warn")
        Debug("Character Not Found | Number of Slots:" .. totalSlots, "warn")
        SetNui(true)
    end

    SetUseHideDofLoop()
end)

RegisterNetEvent("um-multicharacter:client:defaultSpawn", function()
    if GetInvokingResource() then return end

    SetNui(false)
    DoScreenFadeOut(500)
    Wait(2000)

    local spawnCoords = Config.NewPlayerNoApartmentStartCoords
    SetEntityCoords(PlayerPedId(), spawnCoords.x, spawnCoords.y, spawnCoords.z)
    SetEntityHeading(PlayerPedId(), spawnCoords.w)

    TriggerServerEvent(Framework.Events.loadedS)
    TriggerEvent(Framework.Events.loadedC)
    TriggerServerEvent(Framework.Events.houseS, 0, false)
    TriggerServerEvent(Framework.Events.apartS, 0, 0, false)

    Wait(500)
    SetEntityVisible(PlayerPedId(), true)
    Wait(500)
    DoScreenFadeIn(500)
    TriggerEvent("qb-weathersync:client:EnableSync")
    TriggerEvent(Config.NewPlayerNoApartmentStartClothingUI)
end)

local function playSpawnCutscene()
    SetTimeout(1000, function()
        local animDict = "anim@scripted@heist@ig25_beach@male@"
        lib.requestAnimDict(animDict)

        local pedCoords = GetEntityCoords(cache.ped)
        local pedHeading = GetEntityHeading(cache.ped)
        local sceneCoords = vector4(pedCoords.x, pedCoords.y, pedCoords.z - 1, pedHeading)

        local sceneHandle = NetworkCreateSynchronisedScene(
            sceneCoords.x, sceneCoords.y, sceneCoords.z,
            0.0, 0.0, sceneCoords.w,
            2, false, false, 8.0, 1000.0, 1.0
        )

        NetworkAddPedToSynchronisedScene(cache.ped, sceneHandle, animDict, "action", 1000.0, 8.0, 0, 0, 1000.0, 8192)

        local cam = CreateCam("DEFAULT_ANIMATED_CAMERA", true)
        PlayCamAnim(cam, "action_camera", animDict, sceneCoords.x, sceneCoords.y, sceneCoords.z, 0.0, 0.0, sceneCoords.w, false, 2)
        RenderScriptCams(true, false, 0, true, false)
        NetworkStartSynchronisedScene(sceneHandle)

        local localScene = NetworkGetLocalSceneFromNetworkId(sceneHandle)
        while localScene == -1 do
            Wait(0)
            localScene = NetworkGetLocalSceneFromNetworkId(sceneHandle)
        end

        repeat
            Wait(0)
        until GetSynchronizedScenePhase(localScene) > 0.85

        StopRenderingScriptCamsUsingCatchUp(false, 4.0, 3)
        DestroyCam(cam, false)
        FreezeEntityPosition(cache.ped, false)
        RemoveAnimDict(animDict)
    end)
end

local function switchInWithCutscene()
    FreezeEntityPosition(cache.ped, true)
    DoScreenFadeOut(0)
    TriggerScreenblurFadeIn(10)

    if not IsPlayerSwitchInProgress() then
        SwitchOutPlayer(cache.ped, 0, 1)
    end

    while GetPlayerSwitchState() ~= 5 do
        Wait(0)
    end

    DoScreenFadeIn(1000)

    while not IsScreenFadedIn() do
        Wait(0)
    end

    playSpawnCutscene()
    SwitchInPlayer(cache.ped)

    while GetPlayerSwitchState() ~= 12 do
        Wait(0)
    end

    TriggerScreenblurFadeOut(100)
    FreezeEntityPosition(cache.ped, false)
end

RegisterNetEvent("um-multicharacter:client:spawnLastCoords", function(spawnData)
    if GetInvokingResource() then return end

    SetNui(false)
    Wait(1000)

    if GetResourceState("ps-housing") == "started" then
        local citizenId = spawnData and spawnData.citizenid
        local apartment = lib.callback.await("ps-housing:cb:GetOwnedApartment", source, citizenId)
        if apartment then
            TriggerEvent("apartments:client:SetHomeBlip", apartment and apartment.type)
        end
    end

    local playerData = Framework:GetPlayerData()
    local insideData = playerData and playerData.metadata and playerData.metadata.inside

    SetEntityCoords(PlayerPedId(), spawnData.x, spawnData.y, spawnData.z - 1)
    SetEntityHeading(PlayerPedId(), (spawnData and spawnData.w) or 0.0)

    if insideData and insideData.house ~= nil then
        TriggerEvent(Framework.Events.house, insideData.house)
    else
        local apartType = insideData and insideData.apartment and insideData.apartment.apartmentType
        local apartId   = insideData and insideData.apartment and insideData.apartment.apartmentId

        if apartType ~= nil or apartId ~= nil then
            TriggerEvent(Framework.Events.apart, insideData.apartment.apartmentType, insideData.apartment.apartmentId)
        else
            local propertyId = (insideData and insideData.propertyId) or (insideData and insideData.property_id)
            if propertyId then
                TriggerServerEvent("ps-housing:server:enterProperty", tostring(propertyId))
            end
        end
    end

    TriggerServerEvent(Framework.Events.loadedS)
    TriggerEvent(Framework.Events.loadedC)

    RequestCollisionAtCoord(spawnData.x, spawnData.y, spawnData.z)
    while not HasCollisionLoadedAroundEntity(PlayerPedId()) do
        RequestCollisionAtCoord(spawnData.x, spawnData.y, spawnData.z)
        Debug("Colission Loading Last Location")
        Wait(0)
    end

    Wait(500)

    if Config.NoSpawnMenuOnlyLastLocation.gtaVNativeAndCutScene then
        switchInWithCutscene()
        return
    end

    DoScreenFadeIn(1000)
end)

RegisterNetEvent("um-multicharacter:client:logout", function()
    if GetInvokingResource() then return end
    TriggerEvent("um-clearCacheSkin")
    TriggerEvent("qb-multicharacter:client:chooseChar")
end)
