
Config = {}
Config.UseOxLib = (GetResourceState('ox_lib') == 'started')
Config.OpenKey = 38 -- E
Config.DrawDistance = 25.0
Config.InteractDistance = 2.0

-- Global default blip settings (fallback)
Config.DefaultBlip = { sprite = 52, color = 3, scale = 0.8 }

-- Per-type defaults applied when a shop lacks sprite/color/scale
Config.TypeDefaults = {
    vehicle = { blip = { sprite = 225, color = 3,  scale = 0.9 } },
    weapon  = { blip = { sprite = 110, color = 1,  scale = 0.8 } },
    clothing= { blip = { sprite = 73,  color = 47, scale = 0.8 } },
}

-- Role mapping: 0=civ, 1=medic, 2=cop
Config.Roles = { [0]='civ', [1]='medic', [2]='cop' }

-- Helper to safely call exports with pcall
local function _tryExport(resource, fname, ...)
    if GetResourceState(resource) ~= 'started' then return nil end
    local ok, fn = pcall(function() return exports[resource][fname] end)
    if not ok or type(fn) ~= 'function' then return nil end
    local ok2, ret = pcall(fn, ...)
    if ok2 then return ret end
    return nil
end

-- fw_money adapters (attempt common export names)
Config.Money = {
    remove = function(src, amount)
        local res = 'fw_money'
        return _tryExport(res, 'RemoveMoney', src, amount)
            or _tryExport(res, 'Remove', src, amount)
            or _tryExport(res, 'Charge', src, amount)
            or _tryExport(res, 'TakeMoney', src, amount)
            or false
    end,
    add = function(src, amount)
        local res = 'fw_money'
        return _tryExport(res, 'AddMoney', src, amount)
            or _tryExport(res, 'Add', src, amount)
            or _tryExport(res, 'GiveMoney', src, amount)
            or _tryExport(res, 'Deposit', src, amount)
            or false
    end,
    has = function(src, amount)
        local res = 'fw_money'
        local ok = _tryExport(res, 'HasMoney', src, amount)
            or _tryExport(res, 'Has', src, amount)
            or _tryExport(res, 'HasCash', src, amount)
            or _tryExport(res, 'HasBalance', src, amount)
        return ok and ok == true
    end,
}

-- Item description helper
function Config.ItemDescription(item)
    return item.label or item.item
end
