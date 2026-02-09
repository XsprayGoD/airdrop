ESX = exports["es_extended"]:getSharedObject()
local airdrops = {}
local airdropId = nil

ESX.RegisterUsableItem('goldenphone', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)

    if xPlayer then
        xPlayer.removeInventoryItem('goldenphone', 1)
        local airdropId = 'stash_' .. tostring(math.random(10000, 99999))
        print("Generated airdropId:", airdropId)
        local playerCoords = GetEntityCoords(GetPlayerPed(source))
        TriggerClientEvent("CallDropProg", xPlayer.source)
        Wait(4000)
        TriggerClientEvent('flare', xPlayer.source)
        TriggerClientEvent("flight", xPlayer.source, playerCoords)
        Wait(5000)
        TriggerClientEvent("custom:spawnCrate", xPlayer.source , playerCoords)
        TriggerClientEvent("blip", -1, playerCoords)
        exports.ox_inventory:RegisterStash(airdropId, "Airdrop Stash", 50, 100000, false)
        local items = {
            { name = 'WEAPON_SNIPERRIFLE', count = 1, type = 'weapon' },
            { name = 'WEAPON_ASSAULTRIFLE', count = 1, type = 'weapon' },
            { name = 'ammo-rifle2', count = 500 }
        }

        for _, item in ipairs(items) do
            exports.ox_inventory:AddItem(airdropId, item.name, item.count)
        end
        TriggerClientEvent("target", -1, playerCoords, airdropId)
        TriggerClientEvent('esx:showNotification', source, "You used a ~r~goldenphone~s~! An airdrop has appeared.")
    end
end)

-- Server-side
RegisterCommand('flight', function(source, args, rawCommand)
    local targetPlayerId = tonumber(args[1]) 
    if not targetPlayerId then
        TriggerClientEvent('chat:addMessage', source, { args = { "Error", "Please provide a valid player ID." } })
        return
    end
    local xPlayer = ESX.GetPlayerFromId(targetPlayerId)
    if xPlayer then
        local playerCoords = xPlayer.getCoords()
        TriggerClientEvent('flight:spawnAndFly', targetPlayerId, playerCoords.x, playerCoords.y, playerCoords.z)
    else
        TriggerClientEvent('chat:addMessage', source, { args = { "Error", "Player not found." } })
    end
end, false)


