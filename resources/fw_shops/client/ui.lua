
local hasOx = (GetResourceState('ox_lib') == 'started')

local function helpText(msg)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandDisplayHelp(0, false, true, -1)
end

local UI = {}

function UI.notify(opts)
    if hasOx then
        lib.notify({ title = opts.title or 'Shop', description = opts.description or '', type = opts.type or 'inform' })
    else
        print(('SHOP [%s] %s'):format(opts.type or 'info', opts.description or ''))
    end
end

function UI.openMenu(shop, items, typeName)
    if hasOx then
        local ctxId = ('fw_shops_%s_%s'):format(typeName or (shop._type or 'unknown'), shop.name)
        local options = {}
        for _, i in ipairs(items) do
            options[#options+1] = {
                title = (i.label or i.item),
                description = ('Buy: $%d  |  Sell: $%d  |  Rank≥%d'):format(tonumber(i.buy) or 0, tonumber(i.sell) or 0, tonumber(i.rank or 0) or 0),
                onSelect = function()
                    local action = lib.inputDialog(shop.name, {
                        {type='select', label='Action', options={ {value='buy', label='Buy'}, {value='sell', label='Sell'} }},
                    })
                    if action and action[1] then
                        if action[1] == 'buy' then
                            TriggerServerEvent('fw_shops:server:buy', typeName or shop._type, shop.name, i.item)
                        else
                            TriggerServerEvent('fw_shops:server:sell', typeName or shop._type, shop.name, i.item)
                        end
                    end
                end
            }
        end
        lib.registerContext({ id = ctxId, title = shop.name, options = options })
        lib.showContext(ctxId)
    else
        print(('--- %s ---'):format(shop.name))
        for idx, i in ipairs(items) do
            print(('[%d] %s | Buy: $%d | Sell: $%d | Rank≥%d'):format(idx, (i.label or i.item), tonumber(i.buy) or 0, tonumber(i.sell) or 0, tonumber(i.rank or 0) or 0))
        end
        helpText('Use /shopbuy <item> or /shopsell <item> while near the shop.')
    end
end

UI.helpText = helpText

return UI
