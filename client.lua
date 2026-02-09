
local parachute, pilot, aircraft, soundID

local blip = nil
RegisterNetEvent("blip")
AddEventHandler("blip", function(playercoords)
    if blip then
        RemoveBlip(blip)
    end
    blip = AddBlipForCoord(playercoords.x, playercoords.y, playercoords.z)
    SetBlipSprite(blip, 94)                 -- Set the blip icon
    SetBlipDisplay(blip, 4)                 -- Set the blip display type
    SetBlipScale(blip, 1.0)                 -- Set the blip scale
    SetBlipColour(blip, 2)                  -- Set the blip color
    SetBlipAsShortRange(blip, true)         -- Set the blip to be short range
end)

RegisterNetEvent("custom:spawnCrate")
AddEventHandler("custom:spawnCrate", function(coords)
    local dropDuration = 10000
    local spawnHeight = 100.0
    local crateCoords = vector3(coords.x, coords.y, coords.z + spawnHeight)


    local crateModel = GetHashKey("mc_airdrop")
    local parachuteModel = GetHashKey(Config.ParachuteModel)
    RequestModel(crateModel)
    while not HasModelLoaded(crateModel) do
        Wait(10)
    end

    RequestAnimDict(Config.ParachuteModel)
    while not HasAnimDictLoaded(Config.ParachuteModel) do
        Wait(0)
    end

    local crate = CreateObject(crateModel, crateCoords.x, crateCoords.y, crateCoords.z, true, true, true)
    
    parachute = CreateObject(parachuteModel, obj, true, true, true)
    
    AttachEntityToEntity(parachute, crate, 0, 0.0, 0.0, 1.1, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
    --soundID = GetSoundId()
    --PlaySoundFromEntity(soundID, "Crate_Beeps", crate, "MP_CRATE_DROP_SOUNDS", false, 0)

    FreezeEntityPosition(crate, true)

    local startTime = GetGameTimer()
    local endTime = startTime + dropDuration

    Citizen.CreateThread(function()
        while GetGameTimer() < endTime do
            local progress = (GetGameTimer() - startTime) / dropDuration
            local currentZ = crateCoords.z - (progress * spawnHeight)
            SetEntityCoords(crate, crateCoords.x, crateCoords.y, currentZ, false, false, false, true)
            Wait(0)
        end
        SetEntityCoords(crate, coords.x, coords.y, coords.z-1.0, false, false, false, true)
        FreezeEntityPosition(crate, true)
        if Config.Airdrops.UseFlareParticles then
            RequestNamedPtfxAsset('core')
            while not HasNamedPtfxAssetLoaded('core') do Citizen.Wait(10) end
    
            if Config.Debug then print('Particles Loaded') end
    
            UseParticleFxAssetNextCall("core")
            SetParticleFxNonLoopedColour(1.0, 0.0, 0.0)
            StartParticleFxLoopedOnEntity('exp_grd_flare', crate, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0)
            
        end
        Wait(2000)
        DetachEntity(parachute, true, true)            
        DeleteEntity(parachute)
    end)
end)

RegisterNetEvent("CallDropProg")
AddEventHandler("CallDropProg", function()
    lib.progressBar({
        duration = 4000,
        label = 'Calling AirDrop',
        useWhileDead = false,
        canCancel = false,
        disable = {
            car = true,
        },
        anim = {
            dict = 'random@arrests',
            clip = 'generic_radio_chatter'
        },
    })
end)

RegisterNetEvent("flare")
AddEventHandler("flare", function()
    RequestWeaponAsset(GetHashKey("weapon_flare"))
    while not HasWeaponAssetLoaded(GetHashKey("weapon_flare")) do
        Wait(0)
    end
    local player = PlayerPedId()
    local playerCoords = GetEntityCoords(player)
    local handPosition = GetPedBoneCoords(player, SKEL_R_Hand, 0, 0, 0.2)
    local rootPosition = GetPedBoneCoords(player, SKEL_ROOT, 0, 0, 0)

    local startX = handPosition.x
    local startY = handPosition.y
    local startZ = handPosition.z


    local targetX = rootPosition.x
    local targetY = rootPosition.y
    local targetZ = rootPosition.z
    ShootSingleBulletBetweenCoords(
        startX, startY, startZ,
        targetX, targetY, targetZ,
        100,
        true,
        GetHashKey("weapon_flare"),
        player,
        true,
        true,
        1000.0
    )
    SetTimeout(10000, function()
        local clearRadius = 5.0 
        ClearAreaOfProjectiles(startX, startY, startZ, clearRadius, false)
        RemoveParticleFxInRange(startX, startY, startZ, clearRadius)
    end)
end)

RegisterNetEvent("flight")
AddEventHandler("flight", function(coords, planeSpawnDistance)
    for i = 1, #Config.LoadModels do
        RequestModel(GetHashKey(Config.LoadModels[i]))
        while not HasModelLoaded(GetHashKey(Config.LoadModels[i])) do
            Wait(0)
        end
    end
    
    local rHeading = math.random(0, 360) + 0.0
    local planeSpawnDistance = (planeSpawnDistance and tonumber(planeSpawnDistance) + 0.0) or 400.0
    local theta = (rHeading / 180.0) * 3.14
    local rPlaneSpawn = vector3(coords.x, coords.y, coords.z) -
    vector3(math.cos(theta) * planeSpawnDistance, math.sin(theta) * planeSpawnDistance, -10.0)
    local dx = coords.x - rPlaneSpawn.x
    local dy = coords.y - rPlaneSpawn.y
    local heading = GetHeadingFromVector_2d(dx, dy)
    aircraft = CreateVehicle(GetHashKey(Config.PlaneModel), rPlaneSpawn, heading, true, true)
    SetEntityHeading(aircraft, heading)
    SetVehicleDoorsLocked(aircraft, 2)
    SetEntityDynamic(aircraft, true)
    ActivatePhysics(aircraft)
    SetVehicleForwardSpeed(aircraft, 60.0)
    SetHeliBladesFullSpeed(aircraft)
    SetVehicleEngineOn(aircraft, true, true, false)
    ControlLandingGear(aircraft, 3)
    OpenBombBayDoors(aircraft)
    SetEntityProofs(aircraft, true, false, true, false, false, false, false, false)
    pilot = CreatePedInsideVehicle(aircraft, 1, GetHashKey(Config.PlanePilotModel), -1, true, true)
    SetBlockingOfNonTemporaryEvents(pilot, true)
    SetPedRandomComponentVariation(pilot, false)
    SetPedKeepTask(pilot, true)
    SetPlaneMinHeightAboveTerrain(aircraft, 50)
    TaskVehicleDriveToCoord(pilot, aircraft, vector3(coords.x, coords.y, coords.z) + vector3(0.0, 0.0, 20.0), 60.0, 0,
        GetHashKey(Config.PlaneModel), 262144, 15.0, -1.0)                                                                                                                        -- to the dropsite, could be replaced with a task sequence
    local droparea = vector2(coords.x, coords.y)
    local planeLocation = vector2(GetEntityCoords(aircraft).x, GetEntityCoords(aircraft).y)
    while not IsEntityDead(pilot) and #(planeLocation - droparea) > 5.0 do
        Wait(100)
        planeLocation = vector2(GetEntityCoords(aircraft).x, GetEntityCoords(aircraft).y)
    end
    if IsEntityDead(pilot) then
        exports['SY_Notify']:Alert("OOMFII", "piolet crashed", 5000, 'error')    
        return
    end
    TaskVehicleDriveToCoord(pilot, aircraft, 0.0, 0.0, 500.0, 60.0, 0, GetHashKey(Config.PlaneModel), 262144, -1.0, -1.0)
    SetEntityAsNoLongerNeeded(pilot)
    SetEntityAsNoLongerNeeded(aircraft)
    for i = 1, #Config.LoadModels do
        Wait(0)
        SetModelAsNoLongerNeeded(GetHashKey(Config.LoadModels[i]))
    end
end)

local createdTargetss = {}
RegisterNetEvent("target")
AddEventHandler("target", function(coords, aid)
    print(coords)
    local x = coords.x
    local y = coords.y
    local z = coords.z
    local airid = aid
    print(airid)
    local id = exports.ox_target:addBoxZone({
        coords = vector3(x, y, z),
        size = vector3(3.0, 3.0, 3.0),
        drawSprite = true,
        options = {
            {
                name = "Airdropss",
                icon = "Fa fa-solid fa-gun",
                label = "Loot The Airdrop",
                onSelect = function()
                    print("Airdrop selected")
                    TriggerServerEvent('startera')
                    print(airid)
                    exports.ox_inventory:openInventory('stash', { id = airid })
                end
            }

        }
    })
    createdTargetss[airid] = id
    
    print("Target zone created with ID:", id)
end)

