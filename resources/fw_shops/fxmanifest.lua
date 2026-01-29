
fx_version 'cerulean'
game 'gta5'

name 'fw_shops'
author 'Josh Lisher'
description 'Config-driven shop system (vehicle/weapon/clothing/etc) with role & rank gating and optional ox_lib UI.'
version '1.0.0'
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
