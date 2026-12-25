-- Helping up: the game of the one who helps says if they moved or were hit. The server counts the time and decides.
if not Config.Person.Revive then return end
local T = ZEX.Text
local reviving = false
function IsReviving() return reviving end

RegisterNetEvent('zex_actions:reviving', function(yes, stopped)
  reviving = yes
  if not yes then
    if stopped then ClearPedTasks(PlayerPedId()) end
    return
  end
  Wait(400)   -- they were still walking when they chose
  local ped = PlayerPedId()
  local from, health = GetEntityCoords(ped), GetEntityHealth(ped)
  while reviving do
    local now = GetEntityHealth(ped)
    if now < health or #(GetEntityCoords(ped) - from) > 0.6 then
      reviving = false
      ClearPedTasks(ped)
      return TriggerServerEvent('zex_actions:reviveStop')
    end
    health = now
    Wait(100)
  end
end)

-- Without zex_target, or with one that cannot aim at players: a card and its key, next to who is down.
local down, point = {}, nil
RegisterNetEvent('zex_actions:down', function(id, yes) down[id] = yes or nil end)

local function closest()
  local me, best, at, far = GetEntityCoords(PlayerPedId()), nil, nil, Config.ReviveDistance
  local mine = GetPlayerServerId(PlayerId())
  for id in pairs(down) do
    local player = id ~= mine and GetPlayerFromServerId(id) or -1
    local ped = player ~= -1 and GetPlayerPed(player) or 0
    if ped ~= 0 then
      local p = GetEntityCoords(ped)
      if #(me - p) <= far then best, at, far = id, p, #(me - p) end
    end
  end
  return best, at
end

CreateThread(function()
  while not ZEX.HasTexts() or not ZEX.IsPlayerLoaded() do Wait(500) end
  for _, id in ipairs(ZEX.AwaitServerCallback('zex_actions:downNow') or {}) do down[id] = true end
  while true do
    local who, at
    if next(down) and not reviving and not ZEX.HasTarget('entities') then who, at = closest() end
    if who and not PlayerState(who).revive then who = nil end
    if point and (point.who ~= who or #(point.at - at) > 0.5) then
      ZEX.RemovePoint(point.id)
      point = nil
    end
    if who and not point then
      point = { who = who, at = at, id = ZEX.AddPoint({ coords = at, point = false, text = T('revive'), icon = 'heart', distance = Config.ReviveDistance + 0.5,
        condition = Free, action = function() TriggerServerEvent('zex_actions:revive', who) end }) }
    end
    Wait(next(down) and 300 or 1000)
  end
end)
