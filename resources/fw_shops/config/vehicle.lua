
_G.FW_SHOPS = _G.FW_SHOPS or {}
_G.FW_SHOPS.vehicle = {
    {
        name = 'Civilian Vehicle Shop',
        type = 'vehicle',
        access = { role = 0, rank = 0 },
        location = { x = -32.73, y = -1094.19, z = 26.42 },
        blip = { sprite = 225, color = 3, scale = 0.9 },
        items = {
            { item = 'adder',  label = 'Adder',  description = '', buy = 1200000, sell = 600000, rank = 0 },
            { item = 'sultan', label = 'Sultan', description = '', buy = 12000,   sell = 6000,   rank = 0 },
        }
    },
    {
        name = 'Police Vehicle Shop',
        type = 'vehicle',
        access = { role = 2, rank = 0 },
        location = { x = 451.2, y = -975.5, z = 25.7 },
        blip = { sprite = 60, color = 38, scale = 0.8 },
        items = {
            { item = 'police',  label = 'Police Cruiser', description = '', buy = 0, sell = 0, rank = 0 },
            { item = 'police2', label = 'Police Buffalo', description = '', buy = 0, sell = 0, rank = 2 },
        }
    }
}
