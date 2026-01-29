
_G.FW_SHOPS = _G.FW_SHOPS or {}
_G.FW_SHOPS.vehicle = {
    {
        name = 'Civilian Vehicle Shop',
        access = { role = 0, rank = 0 },
        location = { x = -32.73, y = -1094.19, z = 26.42 },
        blip = { sprite = 225, color = 3, scale = 0.9 },
        items = {
            { item = 'adder',  label = 'Adder',  buy = 1200000, sell = 600000, rank = 0 },
            { item = 'sultan', label = 'Sultan', buy = 12000,   sell = 6000,   rank = 0 },
        }
    },
    {
        name = 'Police Vehicle Shop',
        access = { role = 2, rank = 0 },
        location = { x = 451.2, y = -975.5, z = 25.7 },
        -- blip not set here; will fall back to type defaults (car icon)
        items = {
            { item = 'police',  label = 'Police Cruiser', buy = 0, sell = 0, rank = 0 },
            { item = 'police2', label = 'Police Buffalo', buy = 0, sell = 0, rank = 2 },
        }
    }
}
