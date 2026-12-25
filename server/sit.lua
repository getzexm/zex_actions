-- Two players never on the same place. The place is kept from the moment they choose it until they stand up, leave or walk away.
local REACH, SAME, AWAY = 4.0, 0.6, 3.0   -- metres: to the seat; between two seats; the place is free again
local seats = {}                          -- player → { at, instance }

local function taken(src, at, instance)
  for other, place in pairs(seats) do
    if not Close(other, place.at, AWAY) then seats[other] = nil
    elseif other ~= src and place.instance == instance and #(place.at - at) < SAME then return true end
  end
end
local function keep(src, at)
  local instance = ZEX.GetInstance(src) or 0
  if taken(src, at, instance) then seats[src] = nil return 'seat_taken' end
  seats[src] = { at = at, instance = instance }
  return true
end

-- true, or the name of the text that says why.
ZEX.RegisterServerCallback('zex_actions:sit', function(src, place)
  if not AltOn('6m_asseoir_alt', Config.Sit) or not Able(src) or type(place) ~= 'table' then return 'not_now' end
  if not Close(src, place, REACH) then return 'far' end
  return keep(src, vector3(place.x + 0.0, place.y + 0.0, place.z + 0.0))
end)
-- Sitting now: where the server sees them, not where they aimed.
ZEX.RegisterServerCallback('zex_actions:seated', function(src)
  local at = seats[src] and ZEX.GetPlayerCoords(src)
  return at and keep(src, at) or 'not_now'
end)
RegisterNetEvent('zex_actions:stand', function() seats[source] = nil end, { debit = 5 })
AddEventHandler('playerDropped', function() seats[tonumber(source)] = nil end)
