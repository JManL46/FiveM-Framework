
_G.FW_SHOPS = _G.FW_SHOPS or {}
_G.FW_SHOPS.weapon = {
    {
        name = 'Ammu-Nation',
        access = { role = 0, rank = 0 },
        location = { x = 17.49, y = -1114.13, z = 29.8 },
        blip = { sprite = 110, color = 1, scale = 0.8 },
        items = {
            { item = 'WEAPON_PISTOL',       label = 'Pistol',        buy = 2500, sell = 1250, rank = 0 },
            { item = 'WEAPON_SMG',          label = 'SMG',           buy = 9000, sell = 4500, rank = 2 },
        }
    },
    {
        name = 'Police Armoury',
        access = { role = 2, rank = 0 },
        location = { x = 452.0, y = -980.0, z = 30.7 },
        items = {
            { item = 'WEAPON_STUNGUN',      label = 'Taser',         buy = 0, sell = 0, rank = 0 },
            { item = 'WEAPON_CARBINERIFLE', label = 'Carbine Rifle', buy = 0, sell = 0, rank = 2 },
        }
    }
}
