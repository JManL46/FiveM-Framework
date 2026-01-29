
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fw_money'
description 'Money HUD + Server-side API + Admin Commands + Paychecks with named popups'
author 'Josh + Copilot'
version '1.5.0'

ui_page 'html/index.html'

files {
  'html/index.html',
  'html/style.css',
  'html/app.js'
}

shared_scripts { 'config.lua' }
client_scripts { 'client/main.lua' }
server_scripts { '@mysql-async/lib/MySQL.lua', 'server/main.lua' }

dependency 'mysql-async'
