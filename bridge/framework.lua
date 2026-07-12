-- Shared Events

Framework = {
    Events = {
        -- Character
        loadedC = 'QBCore:Client:OnPlayerLoaded',
        loadedS = 'QBCore:Server:OnPlayerLoaded',
        loadedSP = 'QBCore:Server:PlayerLoaded',
        unload = 'QBCore:Server:OnPlayerUnload',

        -- House / Apartment
        house = 'qb-houses:client:LastLocationHouse',
        houseS = 'qb-houses:server:SetInsideMeta',
        apart = 'qb-apartments:client:LastLocationHouse',
        apartS = 'qb-apartments:server:SetInsideMeta',
        logout = 'qb-houses:server:LogoutLocation',
    }
}


-- Functions Shared [um-multicharacter\framework\custom.lua]

if GetResourceState('qbx_core') ~= 'started' then
    Debug('QBCore running')

    function Framework:Core()
        QBCore = exports['qb-core']:GetCoreObject()
        return QBCore
    end

    function Framework:GetPlayerData()
        return QBCore?.Functions.GetPlayerData() or Debug('GetPlayerData ?')
    end

    -- Functions Server [um-multicharacter\framework\custom.lua]
    if IsDuplicityVersion() then
        Debug('Framework Func() Start for Server')

        function Framework:GetPlayer(src)
            return QBCore?.Functions.GetPlayer(src) or Debug('GetPlayer ?')
        end

        function Framework:GetIdentifier(src)
            return QBCore?.Functions.GetIdentifier(src, 'license') or Debug('Getidentifier ?')
        end

        function Framework:GetPlayerQuery(src)
            return MySQL.query.await(
                'SELECT citizenid, cid, charinfo, money, job, position FROM players WHERE license = ?',
                { Framework:GetIdentifier(src) })
        end

        function Framework:Login(src, any, new)
            return QBCore?.Player.Login(src, any, new) or Debug('Login ?')
        end

        function Framework:RefreshCommand(src)
            QBCore?.Commands.Refresh(src)
            Debug('Refreshed Commands')
        end

        function Framework:Logout(src)
            QBCore?.Player.Logout(src)
            Debug('Logout Character')
        end
    end
else
    -- Functions Shared [um-multicharacter\framework\custom.lua]

    Debug('QBox running')

    function Framework:Core()
        QBX = exports['qbx_core']
        return QBX
    end

    function Framework:GetPlayerData()
        return exports['qbx_core']:GetPlayerData() or Debug('GetPlayerData ?')
    end

    -- Functions Server [um-multicharacter\framework\custom.lua]
    if IsDuplicityVersion() then
        Debug('Framework Func() Start for Server')

        function Framework:GetPlayer(src)
            return exports['qbx_core']:GetPlayer(src) or Debug('GetPlayer ?')
        end

        function Framework:GetIdentifier(src)
            -- qbx_core stores players by steam identifier (license dropped), so
            -- multicharacter must look characters up by steam too.
            local steam = GetPlayerIdentifierByType(src, 'steam')
            return steam
        end

        function Framework:GetPlayerQuery(src)
            return MySQL.query.await(
                'SELECT citizenid, cid, charinfo, money, job, position FROM players WHERE steam = ?',
                { GetPlayerIdentifierByType(src, 'steam') })
        end

        function Framework:Login(src, any, new)
            return exports['qbx_core']:Login(src, any, new) or Debug('Login ?')
        end

        function Framework:RefreshCommand(src)
            Debug('Refreshed Commands')
        end

        function Framework:Logout(src)
            exports['qbx_core']:Logout(src)
            Debug('Logout Character')
        end
    end
end
