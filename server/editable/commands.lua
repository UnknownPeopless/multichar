if Config.Relog and Config.Relog.Status then
    lib.addCommand(Config.Relog.Command, { help = 'Relog Character' }, function(source)
        local src = source
        local checkPlayerDead = lib.callback.await('um-multicharacter:callback:checkPlayerDead', src)
        if checkPlayerDead then return end

        Framework:Logout(src)

        TriggerClientEvent('um-multicharacter:client:chooseChar', src)
    end)
end

lib.addCommand('getbucketCheck', { help = 'Get Bucket Check', restricted = 'group.admin' }, function(source)
    local bucket = GetPlayerRoutingBucket(source)
    Debug(('Bucket %s - %s'):format(source, bucket))
end)