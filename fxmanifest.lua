-- zex_actions: what can be done with Alt on a vehicle, a person or an object of the street. Needs zexframework; shown by zex_target.
fx_version 'cerulean'
game 'gta6'
lua54 'yes'

name 'zex_actions'
description 'Doors, keys, repairs, handcuffs, searches, bills, cash machines, vending machines, bins, seats: aim and choose'
version '1.1.1'

dependency 'zexframework'
zex_version '0.9'

shared_scripts { '@zexframework/import.lua', 'config.lua', 'defaults.lua' }
server_scripts { 'server/common.lua', 'server/vehicle.lua', 'server/person.lua', 'server/revive.lua', 'server/carry.lua', 'server/objects.lua', 'server/bins.lua', 'server/sit.lua' }
client_scripts { 'client/common.lua', 'client/vehicle.lua', 'client/person.lua', 'client/revive.lua', 'client/carry.lua', 'client/objects.lua', 'client/bins.lua', 'client/sit.lua' }
