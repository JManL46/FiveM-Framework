
local SHOW = false
local MONEY = { cash = 0, bank = 0 }
local ACTIVE_CHAR_ID = nil

local function toast(success, title, message)
    SendNuiMessage(json.encode({ action = 'money_toast', success = success, title = title, message = message }))
end

local function drawText(x,y,scale,text,col)
    SetTextColour(col.r or 255, col.g or 255, col.b or 255, col.a or 255)
    if Config.DropShadow then SetTextDropShadow(0,0,0,255) end
    if Config.Edge       then SetTextEdge(1,0,0,255) end
    if Config.Outline    then SetTextOutline() end
    SetTextFont(Config.Font or 4)
    SetTextScale(scale, scale)
    SetTextEntry('STRING')
    AddTextComponentString(text)
    DrawText(x, y)
end

local function formatMoney(n)
    local amount = tonumber(n) or 0
    local sign = amount < 0 and '-' or ''
    amount = math.abs(amount)
    local intPart = math.floor(amount)
    local frac = ''
    if Config.UseDecimals then
        local dp = Config.DecimalPlaces or 2
        local scaled = math.floor((amount - intPart) * (10^dp) + 0.5)
        frac = string.format('.%0'..dp..'d', scaled)
    end
    local s = tostring(intPart)
    local out = ''
    while #s > 3 do out = (Config.ThousandsSep or ',') .. s:sub(-3) .. out; s = s:sub(1, #s-3) end
    out = s .. out .. frac
    local cur = Config.Currency or '£'
    if Config.ShowCurrencyBefore then return sign .. cur .. out else return sign .. out .. cur end
end

RegisterNetEvent('mychars:selectResult', function(success, message, character)
    if success and character and character.id then ACTIVE_CHAR_ID = tonumber(character.id) end
end)
RegisterNetEvent('mychars:appearanceSaved', function(success, message, character)
    if success and character and character.id then ACTIVE_CHAR_ID = tonumber(character.id) end
end)
RegisterNetEvent('framework:spawnMenuOpen', function()
    if Config.HideDuringMenu then SHOW = false end
end)
RegisterNetEvent('framework:spawnSelected', function()
    if not Config.EnableHUD then return end
    if ACTIVE_CHAR_ID then TriggerServerEvent('fw_money:get', ACTIVE_CHAR_ID); SHOW = true end
end)

RegisterNetEvent('fw_money:set', function(cash, bank)
    MONEY.cash = tonumber(cash) or 0
    MONEY.bank = tonumber(bank) or 0
end)
RegisterNetEvent('fw_money:popup', function(success, title, message)
    toast(success, title or 'Money', message or '')
end)

exports('getCash', function() return MONEY.cash end)
exports('getBank', function() return MONEY.bank end)
exports('isVisible', function() return SHOW end)

CreateThread(function()
    while true do
        Wait(0)
        if SHOW and Config.EnableHUD then
            local base = Config.Color or { r=255,g=255,b=255,a=255 }
            local cashCol = Config.CashColor or base
            local bankCol = Config.BankColor or base
            local cashText = (Config.Labels.Cash or 'Cash') .. ': ~g~' .. formatMoney(MONEY.cash)
            local bankText = (Config.Labels.Bank or 'Bank') .. ': ~b~' .. formatMoney(MONEY.bank)
            drawText(Config.CashPos.x, Config.CashPos.y, Config.Scale or 0.40, cashText, cashCol)
            drawText(Config.BankPos.x, Config.BankPos.y, Config.Scale or 0.40, bankText, bankCol)
        end
    end
end)

-- Paycheck timer (client) — every Config.PaycheckIntervalMs, if alive, request paycheck
CreateThread(function()
    local interval = (Config.PaycheckIntervalMs and tonumber(Config.PaycheckIntervalMs)) or (10 * 60 * 1000)
    while true do
        Wait(interval)
        if ACTIVE_CHAR_ID and not IsEntityDead(PlayerPedId()) then
            TriggerServerEvent('fw_money:requestPaycheck', ACTIVE_CHAR_ID)
        end
    end
end)
