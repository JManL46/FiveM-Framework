
_G.FW_SHOPS = _G.FW_SHOPS or {}
_G.FW_SHOPS.clothing = {
    {
        name = 'Suburban',
        type = 'clothing',
        access = { role = 0, rank = 0 },
        location = { x = -1188.57, y = -763.87, z = 19.33 },
        blip = { sprite = 73, color = 47, scale = 0.8 },
        items = {
            { item = 'tshirt_basic', label = 'Basic T-Shirt', description = '', buy = 250, sell = 50, rank = 0 },
            { item = 'jeans_basic',  label = 'Basic Jeans',   description = '', buy = 400, sell = 80, rank = 0 },
        }
    },
    {
        name = 'Medical Uniforms',
        type = 'clothing',
        access = { role = 1, rank = 0 },
        location = { x = 310.0, y = -586.0, z = 43.3 },
        blip = { sprite = 73, color = 2, scale = 0.8 },
        items = {
            { item = 'ems_outfit', label = 'EMS Outfit', description = '', buy = 0, sell = 0, rank = 0 },
        }
    }
}
