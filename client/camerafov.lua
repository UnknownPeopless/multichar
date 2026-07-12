local activeCam       = nil
local randomCoordIndex = nil
local currentPedCoords = nil
local coordMode       = nil  -- "single" | "random" | nil

function SetCoords()
    if not Config.Coords.Random then
        currentPedCoords = Config.Coords.Single.pedCoords
        if Config.Coords.Single.camCoords then
            coordMode = "single"
        end
    else
        randomCoordIndex = math.random(#Coords.List)

        -- Re-roll if the chosen coord has a scenario or anim (those are handled separately)
        while Coords.List[randomCoordIndex].scenario or Coords.List[randomCoordIndex].anim do
            randomCoordIndex = math.random(#Coords.List)
            Debug("Scenario or Anim Found | New Index: " .. randomCoordIndex, "warn")
        end

        currentPedCoords = Coords.List[randomCoordIndex].pedCoords
        if Coords.List[randomCoordIndex].camCoords then
            coordMode = "random"
        end
    end

    return currentPedCoords
end

function SetPlayerAndCamera()
    local ped = PlayerPedId()
    SetTimeMultiCharacter(true)

    local pedCoords = SetCoords()
    SetEntityCoordsNoOffset(ped, pedCoords.x, pedCoords.y, pedCoords.z, false, false, false)
    FreezeEntityPosition(ped, true)
    SetEntityHeading(ped, pedCoords.w)

    RequestCollisionAtCoord(pedCoords.x, pedCoords.y, pedCoords.z)
    while not HasCollisionLoadedAroundEntity(ped) do
        RequestCollisionAtCoord(pedCoords.x, pedCoords.y, pedCoords.z)
        Debug("Colission Loading")
        Wait(0)
    end

    SetEntityVisible(ped, false, false)
    Debug("Colission is loaded!!")
    Debug("Func: SetPlayerAndCamera() User and camera positions are set.")
    CreateCamera(ped)
end

function CreateCamera(ped)
    local heading = GetEntityHeading(ped) + 180.0
    local camCoords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 2.0, 0.0)

    if coordMode == "single" then
        camCoords = Config.Coords.Single.camCoords
    elseif coordMode == "random" then
        camCoords = Coords.List[randomCoordIndex].camCoords
    end

    Wait(10)

    activeCam = CreateCamWithParams(
        "DEFAULT_SCRIPTED_CAMERA",
        camCoords.x, camCoords.y - 0.3, camCoords.z + 0.4,
        2.5, 0.0, heading,
        30.0, false, 0
    )

    ShakeCam(activeCam, "HAND_SHAKE", 0.2)
    Debug("CreateCamera() Camera created.")
    CameraDOF(activeCam)
end

function CameraDOF(cam)
    SetCamUseShallowDofMode(cam, true)
    SetCamNearDof(cam, 1.0)
    SetCamFarDof(cam, 20.0)
    SetCamDofStrength(cam, 10.0)
    SetCamActive(cam, true)
    RenderScriptCams(true, false, 1, true, true)
    Debug("CameraDOF Set")

    Wait(100)
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()

    while GetIsLoadingScreenActive() do
        ShutdownLoadingScreen()
        ShutdownLoadingScreenNui()
        Wait(0)
    end

    Debug("Loading Screen OFF")
    TriggerEvent("um-multicharacter:client:GetCharacters")
    DoScreenFadeIn(500)

    while not IsScreenFadedIn() do
        Wait(0)
    end

    ClearPeds(true)
    HideRadar(true)
end

function SetUseHideDofLoop()
    if Config.PerformanceMode then return end
    if not activeCam then return end

    CreateThread(function()
        while DoesCamExist(activeCam) do
            SetUseHiDof()
            Wait(0)
        end
    end)
end

function ClearAndPlay()
    SendNUIMessage({ ui = false, bgMusic = Config.BackgroundMusic })
    SetNui(false)
    SetTimecycleModifier("default")
    SetCamActive(activeCam, false)
    DestroyCam(activeCam, true)
    RenderScriptCams(false, false, 1, true, true)
    ClearPeds(false)
    SetTimeMultiCharacter(false)
    FreezeEntityPosition(PlayerPedId(), false)
    HideRadar(false)
    Animation.Stop()

    activeCam        = nil
    randomCoordIndex = nil
    currentPedCoords = nil
    coordMode        = nil

    Debug("ClearAndPlay() Camera and player positions are cleared.")
    TriggerEvent("um-clearCacheSkin")
end

function CamShake()
    if activeCam then
        ShakeCam(activeCam, "DEATH_FAIL_IN_EFFECT_SHAKE", 0.5)
    end
end
