local activeEffects = {}

local function notify(message)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(message)
    EndTextCommandThefeedPostTicker(false, false)
end

RegisterCommand('zaps', function(_, args)
    local colorId = tonumber(args[1])

    if not colorId or not Config.Colors[colorId] then
        notify('~y~Usage: /zaps [1-9]')
        notify('~r~1 Red ~o~2 Orange ~y~3 Yellow ~g~4 Green ~b~5 Blue ~p~6 Purple ~q~7 Pink ~s~8 Black ~w~9 White')
        return
    end

    TriggerServerEvent('zaps:requestEffect', colorId)
end, false)

RegisterNetEvent('zaps:startEffect', function(serverId, colorId)
    colorId = tonumber(colorId)
    serverId = tonumber(serverId)

    if not serverId or not Config.Colors[colorId] then
        return
    end

    activeEffects[serverId] = {
        colorId = colorId,
        expiresAt = GetGameTimer() + Config.EffectDuration
    }
end)

local function drawSparkle(x, y, z, size, color, alpha, rotation)
    -- Small crossed glints create a twinkling sparkle rather than long beams.
    local c, s = math.cos(rotation), math.sin(rotation)
    local half = size * 0.5
    local dx, dy = c * half, s * half
    local px, py = -s * half, c * half

    DrawLine(x - dx, y - dy, z, x + dx, y + dy, z,
        color.r, color.g, color.b, alpha)
    DrawLine(x - px, y - py, z, x + px, y + py, z,
        color.r, color.g, color.b, alpha)
end

CreateThread(function()
    while true do
        local now = GetGameTimer()
        local hasEffects = false

        for serverId, effect in pairs(activeEffects) do
            if now >= effect.expiresAt then
                activeEffects[serverId] = nil
            else
                local player = GetPlayerFromServerId(serverId)
                if player ~= -1 then
                    local ped = GetPlayerPed(player)
                    if DoesEntityExist(ped) and not IsEntityDead(ped) then
                        hasEffects = true
                        local color = Config.Colors[effect.colorId]
                        local origin = GetEntityCoords(ped)
                        local t = now / 1000.0

                        -- A halo of small, independently twinkling sparkles
                        -- moves around the player's full body. No long beams.
                        for i = 1, 22 do
                            local phase = t * (1.8 + (i % 5) * 0.17) + i * 2.399
                            local orbit = 0.48 + (math.sin(t * 2.7 + i * 1.7) * 0.16)
                            local height = -0.72 + ((i % 9) * 0.19)
                            local x = origin.x + math.cos(phase) * orbit
                            local y = origin.y + math.sin(phase) * orbit
                            local z = origin.z + height + math.sin(t * 3.2 + i) * 0.08

                            local twinkle = (math.sin(t * 10.0 + i * 2.4) + 1.0) * 0.5
                            local size = 0.035 + twinkle * 0.075
                            local alpha = math.floor(100 + twinkle * 155)

                            -- Tiny luminous points, not large glowing laser streaks.
                            DrawMarker(28, x, y, z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                                size, size, size, color.r, color.g, color.b, alpha,
                                false, false, 2, false, nil, nil, false)

                            -- Occasional crisp four-point glint.
                            if twinkle > 0.72 then
                                drawSparkle(x, y, z, size * 2.0, color,
                                    math.floor(150 + twinkle * 105), phase)
                            end
                        end

                        -- A few quick glitter pops near the shoulders and feet.
                        for i = 1, 5 do
                            local phase = -t * 4.0 + i * 1.256
                            local x = origin.x + math.cos(phase) * (0.32 + (i % 2) * 0.18)
                            local y = origin.y + math.sin(phase) * (0.32 + (i % 2) * 0.18)
                            local z = origin.z - 0.55 + ((i * 0.31) % 1.35)
                            local pulse = (math.sin(t * 14.0 + i * 3.1) + 1.0) * 0.5

                            if pulse > 0.58 then
                                drawSparkle(x, y, z, 0.13 + pulse * 0.10,
                                    color, math.floor(170 + pulse * 85), phase)
                            end
                        end

                        -- Subtle colored light gives the sparkles a charged glow.
                        DrawLightWithRange(origin.x, origin.y, origin.z + 0.0,
                            color.r, color.g, color.b, 2.0, 1.2)
                    end
                end
            end
        end

        if hasEffects then
            Wait(0)
        else
            Wait(150)
        end
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        activeEffects = {}
    end
end)
