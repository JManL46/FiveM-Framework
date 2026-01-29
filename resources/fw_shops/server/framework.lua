
local Framework = {}

local function _tryExport(resource, fname, ...)
    if GetResourceState(resource) ~= 'started' then return nil end
    local ok, fn = pcall(function() return exports[resource][fname] end)
    if not ok or type(fn) ~= 'function' then return nil end
    local ok2, ret = pcall(fn, ...)
    if ok2 then return ret end
    return nil
end

local function normalizeRole(role)
    if type(role) == 'number' then
        return Config.Roles[role] or 'civ'
    end
    if type(role) == 'string' then return role end
    return 'civ'
end

function Framework.getRole(src)
    local res = 'framework'
    local role = _tryExport(res, 'GetRole', src)
              or _tryExport(res, 'GetPlayerRole', src)
              or _tryExport(res, 'GetGroup', src)
              or _tryExport(res, 'GetJobType', src)
              or 'civ'
    return normalizeRole(role)
end

function Framework.getRank(src)
    local res = 'framework'
    local rank = _tryExport(res, 'GetRank', src)
              or _tryExport(res, 'GetPlayerRank', src)
              or _tryExport(res, 'GetJobGrade', src)
              or 0
    if type(rank) ~= 'number' then
        rank = tonumber(rank) or 0
    end
    return rank
end

return Framework
