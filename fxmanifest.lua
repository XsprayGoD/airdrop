
fx_version 'cerulean'
game 'gta5'

lua54 'yes'

author 'XsprayGoD'
version '1.1.0'
description 'Script that allows Airdrops to fall and players fight over it'

shared_scripts {
    'config.lua',
    '@es_extended/imports.lua',
    '@es_extended/locale.lua',
    'locales/*.lua',
    '@ox_lib/init.lua'
}
client_script 'client.lua'
server_script 'server.lua'
