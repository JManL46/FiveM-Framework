
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'framework'
description 'Character selection, appearance, spawn selection, mouse camera, lobby isolation, ActiveChar export, paycheck config'
author 'Josh + Copilot'
version '1.3.2'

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
