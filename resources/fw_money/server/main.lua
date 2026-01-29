
-- fw_money/server/main.lua (v1.5.0)

-- ===== Utils =====
local function getIdentifier(src)
    if not Config.VerifyOwner then return nil end
    for _, t in ipairs({ 'license2', 'license', 'fivem' }) do
        local id = GetPlayerIdentifierByType(src, t)
        if id and id ~= '' then return id end
    end
    for i = 0, GetNumPlayerIdentifiers(src) - 1 do
        local id = GetPlayerIdentifier(src, i)
        if id and id ~= '' then return id end
    end
    return nil
end

local function ownerWhere(src)
    if not Config.VerifyOwner then return '', {} end
    local iden = getIdentifier(src)
    if not iden then return ' AND 1=0 ', {} end
    return ' AND `identifier` = ? ', { iden }
end

local function setBalances(charId, cash, bank, cb)
    local q = 'UPDATE `characters` SET `cash` = ?, `bank` = ? WHERE `id` = ?'
    MySQL.Async.execute(q, { tonumber(cash) or 0, tonumber(bank) or 0, tonumber(charId) }, function(aff)
        if cb then cb(aff and aff > 0) end
    end)
end

local function fetchBalancesById(charId, cb)
    MySQL.Async.fetchAll('SELECT `cash`,`bank` FROM `characters` WHERE `id`=? LIMIT 1', { tonumber(charId) }, function(rows)
        cb(rows and rows[1])
    end)
end

local function pushHUDToChar(charId)
    if GetResourceState('framework') ~= 'started' then return end
    for _, src in ipairs(GetPlayers()) do
        local ok, activeCharId = pcall(function() return exports.framework.GetActiveCharId(tonumber(src)) end)
        if ok and activeCharId and tonumber(activeCharId) == tonumber(charId) then
            fetchBalancesById(charId, function(r)
                if r then
                    TriggerClientEvent('fw_money:set', tonumber(src), tonumber(r.cash) or 0, tonumber(r.bank) or 0)
                end
            end)
        end
    end
end

-- ===== Init Hook =====
RegisterNetEvent('fw_money:initNewChar', function(charId)
    if not Config.InitOnCreate then return end
    if not charId then return end
    setBalances(charId, Config.Defaults.Cash or 0, Config.Defaults.Bank or 0)
end)

-- ===== Client Fetch after spawn =====
RegisterNetEvent('fw_money:get', function(charId)
    local src = source
    local cond, extra = ownerWhere(src)
    local q = 'SELECT `cash`,`bank` FROM `characters` WHERE `id` = ?' .. cond .. ' LIMIT 1'
    local params = { tonumber(charId) }
    for _,v in ipairs(extra) do table.insert(params, v) end

    MySQL.Async.fetchAll(q, params, function(rows)
        local r = rows and rows[1]
        if r then
            local cash = tonumber(r.cash) or 0
            local bank = tonumber(r.bank) or 0
            if Config.InitOnFirstFetch and cash == 0 and bank == 0 then
                setBalances(charId, Config.Defaults.Cash or 0, Config.Defaults.Bank or 0, function()
                    TriggerClientEvent('fw_money:set', src, Config.Defaults.Cash or 0, Config.Defaults.Bank or 0)
                    TriggerClientEvent('fw_money:popup', src, true, 'Welcome', 'Starting funds applied')
                end)
                return
            end
            TriggerClientEvent('fw_money:set', src, cash, bank)
        else
            TriggerClientEvent('fw_money:set', src, 0, 0)
        end
    end)
end)

-- ===== Atomic Helpers & API =====
local function pushToClient(src, cash, bank)
    TriggerClientEvent('fw_money:set', src, tonumber(cash) or 0, tonumber(bank) or 0)
end

local function fetchBalances(src, charId, cb)
    local cond, extra = ownerWhere(src)
    local q = 'SELECT `cash`,`bank` FROM `characters` WHERE `id`=?' .. cond .. ' LIMIT 1'
    local params = { tonumber(charId) }
    for _,v in ipairs(extra) do table.insert(params, v) end
    MySQL.Async.fetchAll(q, params, function(rows) cb(rows and rows[1]) end)
end

local function atomicDebit(src, charId, field, amount, cb)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return cb(false, 'amount_invalid') end
    local cond, extra = ownerWhere(src)
    local q = ('UPDATE `characters` SET `%s` = `%s` - ? WHERE `id` = ?%s AND `%s` >= ?'):format(field, field, cond, field)
    local params = { amount, tonumber(charId) }
    for _,v in ipairs(extra) do table.insert(params, v) end
    table.insert(params, amount)
    MySQL.Async.execute(q, params, function(affected)
        if affected and affected > 0 then
            fetchBalances(src, charId, function(r)
                if r then pushToClient(src, r.cash, r.bank) end
                cb(true)
            end)
        else
            cb(false, 'insufficient_funds')
        end
    end)
end

local function atomicCredit(src, charId, field, amount, cb)
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then return cb(false, 'amount_invalid') end
    local cond, extra = ownerWhere(src)
    local q = ('UPDATE `characters` SET `%s` = `%s` + ? WHERE `id` = ?%s'):format(field, field, cond)
    local params = { amount, tonumber(charId) }
    for _,v in ipairs(extra) do table.insert(params, v) end
    MySQL.Async.execute(q, params, function(affected)
        if affected and affected > 0 then
            fetchBalances(src, charId, function(r)
                if r then pushToClient(src, r.cash, r.bank) end
                cb(true)
            end)
        else
            cb(false, 'update_failed')
        end
    end)
end

local function ChargeCash(src, charId, amount, cb) atomicDebit(src, charId, 'cash', amount, cb) end
local function ChargeBank(src, charId, amount, cb) atomicDebit(src, charId, 'bank', amount, cb) end
local function AddCash(src, charId, amount, cb)    atomicCredit(src, charId, 'cash', amount, cb) end
local function AddBank(src, charId, amount, cb)    atomicCredit(src, charId, 'bank', amount, cb) end
local function CashToBank(src, charId, amount, cb) atomicDebit(src, charId, 'cash', amount, function(ok,err) if not ok then return cb(false,err) end atomicCredit(src, charId, 'bank', amount, cb) end) end
local function BankToCash(src, charId, amount, cb) atomicDebit(src, charId, 'bank', amount, function(ok,err) if not ok then return cb(false,err) end atomicCredit(src, charId, 'cash', amount, cb) end) end

local function Pay(src, charId, amount, cb)
    if Config.PayPreferBank then
        ChargeBank(src, charId, amount, function(ok)
            if ok then return cb(true) end
            if Config.PayFallbackToBank then return cb(false, 'insufficient_funds') end
            ChargeCash(src, charId, amount, cb)
        end)
    else
        ChargeCash(src, charId, amount, function(ok)
            if ok then return cb(true) end
            if not Config.PayFallbackToBank then return cb(false, 'insufficient_funds') end
            ChargeBank(src, charId, amount, cb)
        end)
    end
end

exports('ChargeCash', ChargeCash)
exports('ChargeBank', ChargeBank)
exports('AddCash',    AddCash)
exports('AddBank',    AddBank)
exports('CashToBank', CashToBank)
exports('BankToCash', BankToCash)
exports('Pay',        Pay)

-- ===== Admin Events & Commands (popups preserved) =====
RegisterNetEvent('fw_money:chargeCash', function(charId, amount) ChargeCash(source, charId, amount, function(ok) if not ok then TriggerClientEvent('fw_money:popup', source, false, 'Money', 'Insufficient cash') end end) end)
RegisterNetEvent('fw_money:chargeBank', function(charId, amount) ChargeBank(source, charId, amount, function(ok) if not ok then TriggerClientEvent('fw_money:popup', source, false, 'Money', 'Insufficient bank funds') end end) end)
RegisterNetEvent('fw_money:addCash',    function(charId, amount) AddCash(source, charId, amount, function() end) end)
RegisterNetEvent('fw_money:addBank',    function(charId, amount) AddBank(source, charId, amount, function() end) end)
RegisterNetEvent('fw_money:cashToBank', function(charId, amount) CashToBank(source, charId, amount, function() end) end)
RegisterNetEvent('fw_money:bankToCash', function(charId, amount) BankToCash(source, charId, amount, function() end) end)
RegisterNetEvent('fw_money:pay',        function(charId, amount) Pay(source, charId, amount, function(ok, err) if not ok then TriggerClientEvent('fw_money:popup', source, false, 'Payment', err or 'Failed') end end) end)

local function isAdmin(src) return IsPlayerAceAllowed(src, Config.AdminAce or 'fw_money.admin') end
local function reply(src, msg) TriggerClientEvent('fw_money:popup', src, true, 'Money', msg) end

RegisterCommand('addcash', function(src, args)
    if not isAdmin(src) then return reply(src, 'No permission') end
    local charId, amount = tonumber(args[1]), tonumber(args[2])
    if not charId or not amount then return reply(src, 'Usage: /addcash <charId> <amount>') end
    AddCash(src, charId, amount, function(ok) if ok then pushHUDToChar(charId); reply(src, ('Added £%d cash to %d'):format(amount, charId)) end end)
end, false)
RegisterCommand('addbank', function(src, args)
    if not isAdmin(src) then return reply(src, 'No permission') end
    local charId, amount = tonumber(args[1]), tonumber(args[2])
    if not charId or not amount then return reply(src, 'Usage: /addbank <charId> <amount>') end
    AddBank(src, charId, amount, function(ok) if ok then pushHUDToChar(charId); reply(src, ('Added £%d bank to %d'):format(amount, charId)) end end)
end, false)
RegisterCommand('removecash', function(src, args)
    if not isAdmin(src) then return reply(src, 'No permission') end
    local charId, amount = tonumber(args[1]), tonumber(args[2])
    if not charId or not amount then return reply(src, 'Usage: /removecash <charId> <amount>') end
    MySQL.Async.execute('UPDATE `characters` SET `cash` = GREATEST(`cash` - ?, 0) WHERE `id` = ?', { amount, charId }, function(a)
        pushHUDToChar(charId)
        reply(src, ('Removed £%d cash from %d'):format(amount, charId))
    end)
end, false)
RegisterCommand('removebank', function(src, args)
    if not isAdmin(src) then return reply(src, 'No permission') end
    local charId, amount = tonumber(args[1]), tonumber(args[2])
    if not charId or not amount then return reply(src, 'Usage: /removebank <charId> <amount>') end
    MySQL.Async.execute('UPDATE `characters` SET `bank` = GREATEST(`bank` - ?, 0) WHERE `id` = ?', { amount, charId }, function(a)
        pushHUDToChar(charId)
        reply(src, ('Removed £%d bank from %d'):format(amount, charId))
    end)
end, false)

-- ===== Paycheck (server): alive-gated via client, adds name in popup =====
local lastPay = {}
RegisterNetEvent('fw_money:requestPaycheck', function(charId)
    local src = source
    charId = tonumber(charId)
    if not charId then return end

    local now = os.time()
    local cd  = 10 * 60
    if lastPay[src] and (now - lastPay[src]) < cd then return end

    local cond, extra = ownerWhere(src)
    local q = 'SELECT `first_name`,`last_name`,`job`,`rank` FROM `characters` WHERE `id` = ?' .. cond .. ' LIMIT 1'
    local params = { charId }; for _,v in ipairs(extra) do table.insert(params, v) end

    MySQL.Async.fetchAll(q, params, function(rows)
        local row = rows and rows[1]
        if not row then return end
        local job  = tonumber(row.job)  or 0
        local rank = tonumber(row.rank) or 0
        local fn   = tostring(row.first_name or '')
        local ln   = tostring(row.last_name or '')
        local display = ('[%s] %s %s'):format(tostring(src), fn, ln)

        local amount = 0
        local ok, res = pcall(function() return exports.framework.GetPaycheckAmount(job, rank) end)
        if ok and res then amount = tonumber(res) or 0 end
        if amount <= 0 then return end

        local function notifyPaid()
            lastPay[src] = now
            local msg = ('%s received paycheck: £%d'):format(display, amount)
            TriggerClientEvent('fw_money:popup', src, true, 'Paycheck', msg)
        end

        if Config.PayToBank ~= false then
            exports.fw_money.AddBank(src, charId, amount, function(success) if success then notifyPaid() end end)
        else
            exports.fw_money.AddCash(src, charId, amount, function(success) if success then notifyPaid() end end)
        end
    end)
end)
