RegisterNetEvent('zaps:requestEffect', function(colorId)
    local src = source
    colorId = tonumber(colorId)

    -- Validate on the server so clients cannot broadcast arbitrary values.
    if not colorId or not Config.Colors[colorId] then
        return
    end

    -- Broadcast the effect to every connected player, including the user.
    TriggerClientEvent('zaps:startEffect', -1, src, colorId)
end)
