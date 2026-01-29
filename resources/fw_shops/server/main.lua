
local Framework = require 'server/framework'

local function canAccessShop(src, shop)
    local role = Framework.getRole(src)
    local rank = Framework.getRank(src)
    local reqRoleStr = Config.Roles[shop.access.role] or 'civ'
    local reqRank = tonumber(shop.access.rank or 0) or 0
    if role ~= reqRoleStr then return false, 'You do not have access to this shop.' end
    if rank < reqRank then return false, 'Your rank is too low for this shop.' end
    return true
end

local function canAccessItem(src, item)
    local rank = Framework.getRank(src)
    local reqRank = tonumber(item.rank or 0) or 0
    return rank >= reqRank
end

RegisterNetEvent('fw_shops:server:buy', function(shopType, shopName, itemCode)
    local src = source
    local shops = _G.FW_SHOPS and _G.FW_SHOPS[shopType]
    if not shops then return end

    local shop
    for _, s in ipairs(shops) do if s.name == shopName then shop = s break end end
    if not shop then return end

    local ok, err = canAccessShop(src, shop)
    if not ok then TriggerClientEvent('fw_shops:client:notify', src, err, 'error'); return end

    local item
    for _, i in ipairs(shop.items) do if i.item == itemCode then item = i break end end
    if not item then return end
    if not canAccessItem(src, item) then
        TriggerClientEvent('fw_shops:client:notify', src, 'Your rank is too low for this item.', 'error')
        return
    end

    local price = tonumber(item.buy) or 0
    if price <= 0 then TriggerClientEvent('fw_shops:client:notify', src, 'Item cannot be purchased.', 'error'); return end
    if not Config.Money.has(src, price) then TriggerClientEvent('fw_shops:client:notify', src, 'Insufficient funds.', 'error'); return end
    if not Config.Money.remove(src, price) then TriggerClientEvent('fw_shops:client:notify', src, 'Payment failed.', 'error'); return end

    local grant = Config.Grant and Config.Grant[shop._type or shopType] or (Config.Grant and Config.Grant.default)
    if not grant then grant = function() end end
    grant(src, shop, item)

    TriggerClientEvent('fw_shops:client:notify', src, ('Purchased %s for $%d.'):format(Config.ItemDescription(item), price), 'success')
end)

RegisterNetEvent('fw_shops:server:sell', function(shopType, shopName, itemCode)
    local src = source
    local shops = _G.FW_SHOPS and _G.FW_SHOPS[shopType]
    if not shops then return end

    local shop
    for _, s in ipairs(shops) do if s.name == shopName then shop = s break end end
    if not shop then return end

    local ok, err = canAccessShop(src, shop)
    if not ok then TriggerClientEvent('fw_shops:client:notify', src, err, 'error'); return end

    local item
    for _, i in ipairs(shop.items) do if i.item == itemCode then item = i break end end
    if not item then return end
    if not canAccessItem(src, item) then
        TriggerClientEvent('fw_shops:client:notify', src, 'Your rank is too low for this item.', 'error')
        return
    end

    local price = tonumber(item.sell) or 0
    if price <= 0 then TriggerClientEvent('fw_shops:client:notify', src, 'This item cannot be sold back.', 'error'); return end
    if not Config.Money.add(src, price) then TriggerClientEvent('fw_shops:client:notify', src, 'Payout failed.', 'error'); return end

    TriggerClientEvent('fw_shops:client:notify', src, ('Sold %s for $%d.'):format(Config.ItemDescription(item), price), 'success')
end)

-- Grant examples; replace with garage/clothing/inventory integrations
AddEventHandler('fw_shops:internal:grantVehicle', function(src, item)
    TriggerClientEvent('fw_shops:client:spawnVehicle', src, item.item)
end)
AddEventHandler('fw_shops:internal:grantWeapon', function(src, item)
    TriggerClientEvent('fw_shops:client:giveWeapon', src, item.item)
end)
AddEventHandler('fw_shops:internal:grantClothing', function(src, item)
    TriggerClientEvent('fw_shops:client:notify', src, 'Clothing granted: '..Config.ItemDescription(item), 'inform')
end)
AddEventHandler('fw_shops:internal:grantGeneric', function(src, item)
    TriggerClientEvent('fw_shops:client:notify', src, 'Granted: '..Config.ItemDescription(item), 'inform')
end)
