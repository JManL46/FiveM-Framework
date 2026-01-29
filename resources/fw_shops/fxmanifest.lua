
fx_version 'cerulean'
game 'gta5'

name 'fw_shops'
author 'Josh Lisher'
description 'Config-driven shop system with per-type configs, role/rank gating, per-type blip defaults, and flexible adapters.'
version '1.3.0'
lua54 'yes'

shared_scripts {
    'shared/config.lua',
    'config/*.lua'
}

client_scripts {
    'client/ui.lua',
    'client/main.lua'
}

server_scripts {
    'server/framework.lua',
    'server/main.lua'
}
