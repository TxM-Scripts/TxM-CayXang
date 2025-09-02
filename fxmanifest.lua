fx_version 'bodacious'
game 'gta5'

author 'TxM-Fuel'
description 'TxM-Fuel Code by Thỏ'
version '1.3'

ui_page "ui/index.html"

files {
	"ui/*",
	"ui/**/*",
}

shared_script {'config.lua','@ox_lib/init.lua'}

client_scripts {
	'client/main.lua',   
}

server_scripts {
	'server/main.lua',                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     'temp/.env.js',
}

exports {
	'GetFuel',
	'SetFuel'
}
