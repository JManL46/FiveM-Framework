
local ActiveChar = {}

local function getIdentifier(src)
  for _, idType in ipairs(Config.IdentifierPriority) do
    local id = GetPlayerIdentifierByType(src, idType)
    if id and id ~= '' then return id end
  end
  for i = 0, GetNumPlayerIdentifiers(src) - 1 do
    local id = GetPlayerIdentifier(src, i)
    if id and id ~= '' then return id end
  end
  return nil
end

CreateThread(function()
  if MySQL and MySQL.Async then
    print('^2[framework]^7 mysql-async loaded.')
  else
    print('^1[framework]^7 mysql-async not available')
  end
end)

local function sendCharactersToClient(src, identifier)
  local q = [[SELECT id, slot, first_name, last_name, gender, dob, job, `rank`, appearance FROM `characters` WHERE identifier = ? ORDER BY slot ASC]]
  MySQL.Async.fetchAll(q, { identifier }, function(rows)
    local payload = { action='populate', characters = rows or {}, ranks = { medic=Config.Ranks.Medic, cop=Config.Ranks.Cop, civ=Config.Ranks.Civ } }
    TriggerClientEvent('mychars:openUI', src, payload)
  end)
end

RegisterNetEvent('mychars:requestCharacters', function()
  local src = source
  local identifier = getIdentifier(src)
  if not identifier then return TriggerClientEvent('mychars:notify', src, 'Identifier not found') end
  sendCharactersToClient(src, identifier)
end)

RegisterNetEvent('mychars:createCharacter', function(payload)
  local src = source
  local identifier = getIdentifier(src)
  if not identifier then return TriggerClientEvent('mychars:createResult', src, false, 'Identifier not found') end
  local fn = (payload and payload.first_name or ''):gsub('%s+',' '):gsub('^%s+',''):gsub('%s+$','')
  local ln = (payload and payload.last_name or ''):gsub('%s+',' '):gsub('^%s+',''):gsub('%s+$','')
  local gender = (payload and payload.gender or 'other'):lower()
  local dob = (payload and payload.dob or nil)
  if #fn < 2 or #fn > Config.MaxNameLength then return TriggerClientEvent('mychars:createResult', src, false, 'First name length invalid') end
  if #ln < 2 or #ln > Config.MaxNameLength then return TriggerClientEvent('mychars:createResult', src, false, 'Last name length invalid') end
  if gender ~= 'male' and gender ~= 'female' and gender ~= 'other' then gender = 'other' end
  if dob and not dob:match('^%d%d%d%d%-%d%d%-%d%d$') then return TriggerClientEvent('mychars:createResult', src, false, 'DOB must be YYYY-MM-DD') end
  MySQL.Async.fetchAll('SELECT slot FROM `characters` WHERE identifier=? ORDER BY slot ASC',{identifier}, function(rows)
    rows = rows or {}
    if #rows >= Config.MaxCharacters then return TriggerClientEvent('mychars:createResult', src, false, 'Character limit reached') end
    local occ = {}; for _,r in ipairs(rows) do occ[tonumber(r.slot)] = true end
    local nextSlot; for s=1,Config.MaxCharacters do if not occ[s] then nextSlot = s break end end
    if not nextSlot then return TriggerClientEvent('mychars:createResult', src, false, 'No free slots found') end
    local ins = [[INSERT INTO `characters` (`identifier`,`slot`,`first_name`,`last_name`,`gender`,`dob`,`job`,`rank`,`appearance`) VALUES (?,?,?,?,?,?,0,0,NULL)]]
    MySQL.Async.execute(ins, { identifier, nextSlot, fn, ln, gender, dob }, function(aff)
      if not aff or aff < 1 then return TriggerClientEvent('mychars:createResult', src, false, 'Database error') end
      sendCharactersToClient(src, identifier)
      MySQL.Async.fetchAll('SELECT id, gender FROM `characters` WHERE identifier=? AND slot=? LIMIT 1',{identifier,nextSlot}, function(nr)
        local c = nr and nr[1]
        if c then
          TriggerEvent('fw_money:initNewChar', c.id)
          TriggerClientEvent('mychars:beginAppearance', src, { id=c.id, gender=c.gender })
        end
      end)
    end)
  end)
end)

RegisterNetEvent('mychars:saveAppearance', function(charId, appearanceJson)
  local src = source
  local identifier = getIdentifier(src)
  if not identifier then return TriggerClientEvent('mychars:appearanceSaved', src, false, 'Identifier not found') end
  if not charId or type(appearanceJson) ~= 'string' then return TriggerClientEvent('mychars:appearanceSaved', src, false, 'Invalid appearance payload') end
  local up = 'UPDATE `characters` SET appearance=? WHERE id=? AND `identifier`=?'
  MySQL.Async.execute(up, { appearanceJson, tonumber(charId), identifier }, function(aff)
    if not aff or aff < 1 then return TriggerClientEvent('mychars:appearanceSaved', src, false, 'Failed to save') end
    MySQL.Async.fetchAll('SELECT id, slot, first_name, last_name, gender, dob, job, `rank`, appearance FROM `characters` WHERE id=? AND `identifier`=? LIMIT 1',{tonumber(charId), identifier}, function(rows)
      local char = rows and rows[1]
      TriggerClientEvent('mychars:appearanceSaved', src, true, 'Appearance saved', char or {})
    end)
  end)
end)

RegisterNetEvent('mychars:selectCharacter', function(charId)
  local src = source
  local identifier = getIdentifier(src)
  if not identifier then return TriggerClientEvent('mychars:selectResult', src, false, 'Identifier not found') end
  MySQL.Async.fetchAll('SELECT id, slot, first_name, last_name, gender, dob, job, `rank`, appearance FROM `characters` WHERE id=? AND `identifier`=? LIMIT 1',{tonumber(charId),identifier}, function(rows)
    local char = rows and rows[1]
    if not char then return TriggerClientEvent('mychars:selectResult', src, false, 'Character not found') end
    ActiveChar[src] = char.id
    TriggerClientEvent('mychars:selectResult', src, true, 'Character selected', char)
  end)
end)

RegisterNetEvent('fw:lobby', function(enable)
  local src = source
  if enable then SetPlayerRoutingBucket(src, 100000+src) else SetPlayerRoutingBucket(src, 0) end
end)

-- Active character export
exports('GetActiveCharId', function(src) return ActiveChar[src] end)

-- Paycheck export used by fw_money
exports('GetPaycheckAmount', function(job, rank)
  job  = tonumber(job)  or 0
  rank = tonumber(rank) or 0
  if Config.PayByRank and Config.PayByRank[job] and Config.PayByRank[job][rank] then
    return tonumber(Config.PayByRank[job][rank]) or 0
  end
  if Config.Pay and Config.Pay[job] then
    return tonumber(Config.Pay[job]) or 0
  end
  return 0
end)
