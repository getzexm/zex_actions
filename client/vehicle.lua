-- A vehicle: the choices, with the state it has now.
local T = ZEX.Text
local C = Config.Vehicle
local LOCKED = { [2] = true, [3] = true, [5] = true, [7] = true, [10] = true, [20] = true }   -- the lock states that keep a player out
local HOOD, TRUNK = 4, 5
local NAMES = { [HOOD] = 'hood', [TRUNK] = 'trunk' }
local SEATS = { [0] = -1, [1] = 1, [2] = 0, [3] = 2 }   -- door → seat

-- ZexM can call an object of the street a vehicle: a real one is shared, or has doors.
local function real(v)
  if not ZexM.GetVehicleNetworkId then return false end
  return ZexM.GetVehicleNetworkId(v) ~= 0 or ZexM.GetVehicleDoors ~= nil and #(ZexM.GetVehicleDoors(v) or {}) > 0
end
local function usable(t) return Free() and real(t.entity) end
local function locked(v) return LOCKED[GetVehicleDoorLockStatus(v)] == true end
-- Its roof does not look up any more.
local function over(v) return GetOffsetFromEntityInWorldCoords(v, 0.0, 0.0, 1.0).z - GetEntityCoords(v).z < 0.4 end

-- The door the player aims at, or nil: ZexM knows where it is. 0 front left, 1 rear left, 2 front right, 3 rear right.
local function doorAt(t)
  local n = ZexM.GetVehicleDoorAt and ZexM.GetVehicleDoorAt(t.entity, t.coords)
  if not n or NAMES[n] then return n end
  local low, high = GetModelDimensions(t.model)
  local p = GetOffsetFromEntityGivenWorldCoords(t.entity, t.coords.x, t.coords.y, t.coords.z)
  return math.abs(p.x) >= (high.x - low.x) * 0.15 and n or nil   -- the roof, the windscreen: no side
end

-- The network id of a vehicle. A parked car nobody has entered is shared first.
local function shared(v)
  local id = ZexM.GetVehicleNetworkId(v)
  if id ~= 0 or not ZexM.NetworkRegisterVehicle or not ZexM.NetworkRegisterVehicle(v) then return id end
  local stop = GetGameTimer() + 5000
  repeat
    Wait(100)
    id = ZexM.GetVehicleNetworkId(v)
  until id ~= 0 or GetGameTimer() > stop
  return id
end
local function ask(what, t, ...)
  local id = shared(t.entity)
  if id == 0 then return ZEX.Notify(T('not_now'), 'error') end
  TriggerServerEvent('zex_actions:' .. what, id, ...)
end

local function door(open, name)
  return { text = T((open and 'open_' or 'close_') .. name), icon = 'door', distance = 3.5,
    condition = function(t)
      local n = AltOn('6m_portieres_alt', true) and usable(t) and doorAt(t)
      if not n or (NAMES[n] or 'door') ~= name then return false end
      return (GetVehicleDoorAngleRatio(t.entity, n) > 0.1) ~= open and not (open and locked(t.entity))
    end,
    action = function(t) ask('door', t, doorAt(t), open) end }
end

local function key(t)
  local k = usable(t) and ZexM.GetVehicleKey and ZexM.GetVehicleKey(t.entity)
  return k and Carried({ Config.KeyItem }, function(o) return o.data ~= nil and o.data.vehicle == k end) ~= nil
end

-- The seat of the door aimed at if it is free, else the first free one. -1: the driver.
local function seat(t)
  local n = SEATS[doorAt(t)]
  if n and IsVehicleSeatFree(t.entity, n) then return n end
  for i = -1, 2 do if IsVehicleSeatFree(t.entity, i) then return i end end
end

-- The item does the work; zex_inventory takes the vehicle aimed at. always: shown without the item too, and it says which one.
local function with(names, text, icon, always)
  return { text = T(text), icon = icon, distance = 3.5,
    condition = function(t) return usable(t) and (always or Carried(names) ~= nil) end,
    action = function(t)
      local o = Carried(names)
      if not o then return always and TriggerServerEvent('zex_actions:need', text) end
      TriggerEvent('zex_inventory:aimedVehicle', t.entity)
      if not ZEX.UseItem(o.slot) then ZEX.Notify(T('not_now'), 'error') end
    end }
end

Choices({ type = 'vehicle' }, function()
  local l = {}
  local function add(text, icon, distance, condition, action)
    l[#l + 1] = { text = T(text), icon = icon, distance = distance, condition = condition, action = action }
  end
  if C.Doors then
    for _, name in ipairs({ 'door', 'hood', 'trunk' }) do l[#l + 1] = door(true, name) l[#l + 1] = door(false, name) end
  end
  if C.Lock then
    add('unlock', 'key', 5.0, function(t) return key(t) and locked(t.entity) end, function(t) ask('lock', t, false) end)
    add('lock', 'lock', 5.0, function(t) return key(t) and not locked(t.entity) end, function(t) ask('lock', t, true) end)
  end
  if C.Enter then
    add('enter', 'car', 3.5, function(t) return usable(t) and not locked(t.entity) and not over(t.entity) and seat(t) ~= nil end, function(t)
      local n = seat(t)
      if n then TaskEnterVehicle(PlayerPedId(), t.entity, 10000, n, 1.0, 1, 0) end
    end)
  end
  if C.Flip then add('flip', 'hand', 3.5, function(t) return usable(t) and over(t.entity) end, function(t) ask('flip', t) end) end
  if C.Repair then l[#l + 1] = with(Config.RepairItems, 'repair', 'wrench', true) end
  if C.Clean then l[#l + 1] = with(Config.CleanItems, 'clean', 'car') end
  return l
end)

-- From the driver's seat nothing can be aimed at: the engine has a key. Only with a ZexM that can stop it.
if C.Engine then
  RegisterCommand('zex_engine', function()
    local v = GetVehiclePedIsIn(PlayerPedId(), false)
    local id = v ~= 0 and not ZEX.IsCuffed() and not ZEX.IsDead() and not IsNuiFocused() and ZexM.GetVehicleNetworkId and ZexM.GetVehicleNetworkId(v) or 0
    if id ~= 0 then TriggerServerEvent('zex_actions:engine', id) end
  end, false)
  CreateThread(function()
    while not ZEX.HasTexts() do Wait(500) end
    if ZEX.AwaitServerCallback('zex_actions:engineKnown') then RegisterKeyMapping('zex_engine', T('engine'), 'keyboard', Config.EngineKey) end
  end)
end

-- The window next to them. The server lowers it, for everyone. No door: no window either (a motorbike, a boat).
if C.Windows then
  RegisterCommand('zex_window', function()
    local me = PlayerPedId()
    local v = GetVehiclePedIsIn(me, false)
    if v == 0 or ZEX.IsCuffed() or ZEX.IsDead() or IsNuiFocused() or IsEntityInAir(v) then return end
    if not ZexM.GetVehicleNetworkId or ZexM.GetVehicleDoors and #(ZexM.GetVehicleDoors(v) or {}) == 0 then return end
    local id = ZexM.GetVehicleNetworkId(v)
    if id ~= 0 then TriggerServerEvent('zex_actions:window', id) end
  end, false)
  CreateThread(function()
    while not ZEX.HasTexts() do Wait(500) end
    if ZEX.AwaitServerCallback('zex_actions:windowKnown') then RegisterKeyMapping('zex_window', T('window'), 'keyboard', Config.WindowKey) end
  end)
end

-- Back on its wheels: done by the game that moves this vehicle.
RegisterNetEvent('zex_actions:upright', function(id)
  local v = ZexM.GetVehicleFromNetworkId and ZexM.GetVehicleFromNetworkId(id) or 0
  if v == 0 or not over(v) then return end
  SetEntityHeading(v, GetEntityHeading(v))
  SetVehicleOnGroundProperly(v)
end)
