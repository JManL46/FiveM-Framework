
local UI = require 'client/ui'

local function createBlip(shop, typeName)
    local blipCfg = shop.blip or {}
    local typed = (Config.TypeDefaults and Config.TypeDefaults[typeName]) and Config.TypeDefaults[typeName].blip or {}
    local sprite = blipCfg.sprite or typed.sprite or Config.DefaultBlip.sprite
    local color  = blipCfg.color  or typed.color  or Config.DefaultBlip.color
    local scale  = blipCfg.scale  or typed.scale  or Config.DefaultBlip.scale

    local blip = AddBlipForCoord(shop.location.x, shop.location.y, shop.location.z)
    SetBlipSprite(blip, sprite)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, scale)
    SetBlipColour(blip, color)
    SetBlipAsShortRange(blip, true)

    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(shop.name)
    EndTextCommandSetBlipName(blip)

    return blip
end

-- Build blips on start (ensures configs are loaded)
AddEventHandler('onClientResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    CreateThread(function()
        Wait(500)
        local shopsByType = _G.FW_SHOPS or {}
        for typeName, shops in pairs(shopsByType) do
            for _, shop in ipairs(shops) do
                shop._type = typeName
                createBlip(shop, typeName)
            end
        end
    end)
end)

-- Also build once for safety
CreateThread(function()
    local shopsByType = _G.FW_SHOPS or {}
    for typeName, shops in pairs(shopsByType) do
        for _, shop in ipairs(shops) do
            shop._type = typeName
            createBlip(shop, typeName)
        end
    end
end)

local function drawPrompt(shop)
    UI.helpText(('Press ~INPUT_PICKUP~ to Open the %s'):format(shop.name))
end

-- Interaction loop
CreateThread(function()
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        for typeName, shops in pairs(_G.FW_SHOPS or {}) do
            for _, shop in ipairs(shops) do
                local dist = #(pos - vector3(shop.location.x, shop.location.y, shop.location.z))
                if dist < Config.DrawDistance then
                    sleep = 0
                    DrawMarker(1, shop.location.x, shop.location.y, shop.location.z-1.0, 0.0,0.0,0.0, 0.0,0.0,0.0, 1.0,1.0,0.5, 0,150,255, 120, false,true,2, false,nil,nil,false)
                    if dist < Config.InteractDistance then
                        drawPrompt(shop)
                        if IsControlJustPressed(0, Config.OpenKey) then
                            UI.openMenu(shop, shop.items, typeName)
                        end
                    end
                end
            end
        end
        Wait(sleep)
    end
end)

-- Client-side grant examples
RegisterNetEvent('fw_shops:client:spawnVehicle', function(model)
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local mhash = GetHashKey(model)
    RequestModel(mhash)
    while not HasModelLoaded(mhash) do Wait(10) end
    local veh = CreateVehicle(mhash, pos.x+2.0, pos.y+2.0, pos.z, heading, true, false)
    SetVehicleOnGroundProperly(veh)
    SetPedIntoVehicle(ped, veh, -1)
    SetModelAsNoLongerNeeded(mhash)
end)

RegisterNetEvent('fw_shops:client:giveWeapon', function(weaponName)
    local ped = PlayerPedId()
    local weaponHash = GetHashKey(weaponName)
    GiveWeaponToPed(ped, weaponHash, 250, false, true)
end)

RegisterNetEvent('fw_shops:client:notify', function(msg, type)
    if type == nil then type = 'inform' end
    if GetResourceState('ox_lib') == 'started' then
        lib.notify({title='Shop', description=msg, type=type})
    else
        print(('[%s] %s'):format(type, msg))
    end
end)

-- Chat fallback commands
RegisterCommand('shopbuy', function(_, args)
    local code = args[0] or args[1]
    if not code then return end
    local ped = PlayerPedId(); local pos = GetEntityCoords(ped)
    local closest
    for t, shops in pairs(_G.FW_SHOPS or {}) do
        for _, s in ipairs(shops) do
            local dist = #(pos - vector3(s.location.x, s.location.y, s.location.z))
            if not closest or dist < closest.dist then closest = {shop=s, dist=dist, type=t} end
        end
    end
    if closest and closest.dist < Config.InteractDistance+0.5 then
        TriggerServerEvent('fw_shops:server:buy', closest.type, closest.shop.name, code)
    end
end, false)

RegisterCommand('shopsell', function(_, args)
    local code = args[0] or args[1]
    if not code then return end
    local ped = PlayerPedId(); local pos = GetEntityCoords(ped)
    local closest
    for t, shops in pairs(_G.FW_SHOPS or {}) do
        for _, s in ipairs(shops) do
            local dist = #(pos - vector3(s.location.x, s.location.y, s.location.z))
            if not closest or dist < closest.dist then closest = {shop=s, dist=dist, type=t} end
        end
    end
    if closest and closest.dist < Config.InteractDistance+0.5 then
        TriggerServerEvent('fw_shops:server:sell', closest.type, closest.shop.name, code)
    end
end, false)
