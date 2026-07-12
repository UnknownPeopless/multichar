local particleHandle  = 0
local particleName    = nil
local particleChild   = nil
local isWeatherActive = false
local rainLevel       = 0.0
local isClearingPeds  = false

function UMShutDownNui()
    DoScreenFadeOut(0)
    SetNui(false)
    while not IsScreenFadedOut() do
        Wait(0)
    end
    lib.callback.await("um-multi:bucket:setRandomBucket")
    SetPlayerAndCamera()
end

function SetNui(state)
    SetNuiFocus(state, state)
    Debug("NUI:" .. tostring(state))
end

function ModelJoat(model)
    if model == "mp_m_freemode_01" or model == "mp_f_freemode_01" then
        local hash = joaat(model)
        if not hash then hash = model end
        return hash
    else
        local asNumber = tonumber(model)
        if asNumber ~= nil then
            return tonumber(model)
        else
            local hash = joaat(model)
            if not hash then hash = model end
            return hash
        end
    end
end

function SetModel(model)
    model = ModelJoat(model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        RequestModel(model)
        Wait(0)
    end
    SetPlayerModel(cache.playerId, model)
    SetModelAsNoLongerNeeded(model)
end

function SetTimeMultiCharacter(active)
    if Config.TimeSettings.SyncStatus then return end
    if Config.PerformanceMode then return end

    isWeatherActive = active

    if isWeatherActive then
        TriggerEvent("qb-weathersync:client:DisableSync")
    else
        TriggerEvent("qb-weathersync:client:EnableSync")
    end

    local weather = Config.TimeSettings.Weather
    if weather == "RAIN" then
        rainLevel = 0.3
    elseif weather == "THUNDER" then
        rainLevel = 0.5
    end

    CreateThread(function()
        while isWeatherActive do
            SetRainLevel(rainLevel)
            SetWeatherTypePersist(Config.TimeSettings.Weather)
            SetWeatherTypeNow(Config.TimeSettings.Weather)
            SetWeatherTypeNowPersist(Config.TimeSettings.Weather)
            NetworkOverrideClockTime(Config.TimeSettings.Time, 0, 0)
            Wait(0)
        end
    end)
end

function RandomParticleEffect()
    local index = math.random(1, #Effect.List)
    return Effect.List[index]
end

function RandomCheckEffect()
    if not Config.Effects.Random then
        particleName  = Config.Effects.Single.pName
        particleChild = Config.Effects.Single.pNameChild
    else
        local effect  = RandomParticleEffect()
        particleName  = effect.pName
        particleChild = effect.pNameChild
    end
    return particleName, particleChild
end

function Particle()
    if Config.PerformanceMode then return end
    if not Config.Effects.Status then return end

    particleName, particleChild = RandomCheckEffect()

    if DoesParticleFxLoopedExist(particleHandle) then
        RemoveParticleFx(particleHandle, false)
    end

    RequestNamedPtfxAsset(particleName)
    while not HasNamedPtfxAssetLoaded(particleName) do
        Wait(10)
    end

    UseParticleFxAssetNextCall(particleName)

    if not DoesParticleFxLoopedExist(particleHandle) then
        particleHandle = StartParticleFxLoopedOnEntity(
            particleChild, cache.ped,
            0.0, 1.0, 0.0,
            0.0, 0.0, 0.0,
            1.1, false, false, false
        )
    end
end

function AnimationPlay()
    -- Single coord: use configured anim or scenario
    if not Config.Coords.Single.anim then
        if Config.Coords.Single.scenario then
            if not Config.Coords.Random then
                TaskStartScenarioInPlace(cache.ped, Config.Coords.Single.scenario, 0, true)
                return
            end
        end
    else
        if Config.Coords.Single.anim then
            Animation.Export(Config.Coords.Single.anim)
        else
            TaskStartScenarioInPlace(cache.ped, Config.Coords.Single.scenario, 0, true)
        end
        return
    end

    -- Random coord or global animation config
    if Config.Animation.Status then
        if Config.Animation.Random then
            local index = math.random(1, #Animation.List)
            Animation.Export(Animation.List[index])
        else
            Animation.Export(Config.Animation.Single)
        end
    elseif Config.Animation.Scenario.Status then
        if Config.Animation.Scenario.Random then
            local index = math.random(1, #Animation.ScenarioList)
            TaskStartScenarioInPlace(cache.ped, Animation.ScenarioList[index], 0, true)
        else
            TaskStartScenarioInPlace(cache.ped, Config.Animation.Scenario.Single, 0, true)
        end
    end
end

function ClearPeds(active)
    if not Config.CleanZone then return end
    isClearingPeds = active
    CreateThread(function()
        while isClearingPeds do
            Wait(0)
            local ped    = PlayerPedId()
            local coords = GetEntityCoords(ped)
            ClearAreaOfPeds(coords.x, coords.y, coords.z, 100.0, false)
        end
    end)
end

function HideRadar(active)
    Config.CustomHud(active)
    if not Config.HideRadar then return end
    if active then
        DisplayRadar(false)
    else
        DisplayRadar(true)
    end
end

function DefaultRandomCoords()
    local index = math.random(1, #DefaultSpawnCoords)
    return DefaultSpawnCoords[index]
end
