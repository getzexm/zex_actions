-- Vehicles. ZexM shows the doors, the lock and the engine to every player.
local C = Config.Vehicle
local LOCKED = { [2] = true, [3] = true, [5] = true, [7] = true, [10] = true, [20] = true }
function IsLocked(v) return LOCKED[v.lock] == true end

-- The player and the vehicle, if they are next to it and it does not move.
function NextTo(src, id)
  local p = Able(src)
  local v = p and math.type(id) == 'integer' and SixM.GetNetworkVehicle and SixM.GetNetworkVehicle(id)
  if not v then return end
  if not Close(src, v, 7.0) then return Say(src, 'error', 'far') end
  if (v.speed or 0) > 1 then return Say(src, 'error', 'moving') end
  return p, v
end

RegisterNetEvent('zex_actions:door', function(id, n, open)
  local src = source
  if not C.Doors or not AltOn('6m_portieres_alt', true) or math.type(n) ~= 'integer' or n < 0 or n > 5 or not SixM.SetVehicleDoor then return end
  local p, v = NextTo(src, id)
  if not p then return end
  if open == true and IsLocked(v) then return Say(src, 'error', 'is_locked') end   -- ZexM does not check it
  SixM.SetVehicleDoor(id, n, open == true)
end, { debit = 4 })   -- "debit" is ZexM's own word: the most per second and per player

RegisterNetEvent('zex_actions:lock', function(id, on)
  local src = source
  if not C.Lock or not SixM.SetVehicleLock then return end
  local p, v = NextTo(src, id)
  if not p then return end
  local has = false
  for _, o in ipairs(v.key and p.getInventory() or {}) do has = has or o.name == Config.KeyItem and o.data ~= nil and o.data.vehicle == v.key end
  if not has or not SixM.SetVehicleLock(id, on == true and 2 or 1) then return Say(src, 'error', 'not_now') end
  Say(src, 'success', on == true and 'locked' or 'unlocked')
end, { debit = 4 })

RegisterNetEvent('zex_actions:flip', function(id)
  local src = source
  local p, v = NextTo(src, id)
  if not C.Flip or not p then return end
  local owner = math.tointeger(v.owner)
  TriggerClientEvent('zex_actions:upright', owner and owner > 0 and DoesPlayerExist(owner) and owner or src, id)
end, { debit = 1 })

-- The engine, for the driver only.
ZEX.RegisterServerCallback('zex_actions:engineKnown', function() return SixM.SetVehicleEngine ~= nil end)
local stopped = {}   -- ZexM does not say if it runs: network id → the key of the vehicle turned off here
RegisterNetEvent('zex_actions:engine', function(id)
  local src = source
  if not C.Engine or not SixM.SetVehicleEngine or not Able(src) or math.type(id) ~= 'integer' then return end
  local v = SixM.GetNetworkVehicle(id)
  if not v or (SixM.GetVehicleOccupants(id) or {})[0] ~= src then return end
  local on = v.engineOn == false
  if v.engineOn == nil then on = stopped[id] ~= nil and stopped[id] == v.key end
  if not SixM.SetVehicleEngine(id, on) then return Say(src, 'error', 'not_now') end
  stopped[id] = not on and v.key or nil
end, { debit = 2 })

-- The window next to the player, moving or not. Aboard, seat 0 is the driver: 1 front right, 2 rear left, 3 rear right, like the windows.
ZEX.RegisterServerCallback('zex_actions:windowKnown', function() return SixM.SetVehicleWindow ~= nil end)
RegisterNetEvent('zex_actions:window', function(id)
  local src = source
  if not C.Windows or not SixM.SetVehicleWindow or not Able(src) or math.type(id) ~= 'integer' then return end
  local v = SixM.GetNetworkVehicle(id)
  local aboard = v and SixM.GetVehicleOccupants(id) or {}
  for n = 0, 3 do
    if aboard[n] == src then
      if not SixM.SetVehicleWindow(id, n, not (v.windows and v.windows[n])) then Say(src, 'error', 'not_now') end
      return
    end
  end
end, { debit = 2 })

-- They chose to repair without the item: its name, in the language of the server.
RegisterNetEvent('zex_actions:need', function(what)
  local item = what == 'repair' and C.Repair and (ZEX.GetItems()[Config.RepairItems[1]] or {}).label
  if item then Say(source, 'error', 'needs', item) end
end, { debit = 2 })
