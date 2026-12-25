-- Sitting down on what is aimed at, and standing up: Alt, or a step. The server keeps two players off the same place.
local T = ZEX.Text
local mine = 0   -- the last time they sat down: an older one stops watching

local function stand(sat)
  if sat ~= mine then return end
  mine = mine + 1
  SixM.StandUp()
  TriggerServerEvent('zex_actions:stand')
end
local function moves()
  for control = 32, 35 do if IsControlPressed(0, control) then return true end end   -- forward, back, left, right
end

local function sit(t)
  local why = ZEX.AwaitServerCallback('zex_actions:sit', { x = t.coords.x, y = t.coords.y, z = t.coords.z })
  if why ~= true then return ZEX.Notify(T(why or 'not_now'), 'error') end
  mine = mine + 1
  local sat = mine
  SixM.SitNearest(t.coords, 2.0)
  -- ZexM does not say if it found a place: they have fourteen seconds to walk to it and be still.
  local stop = GetGameTimer() + 14000
  repeat Wait(250) until sat ~= mine or SixM.IsSitting() and GetEntitySpeed(PlayerPedId()) < 0.1 or GetGameTimer() > stop
  if sat ~= mine then return end
  if not SixM.IsSitting() then stand(sat) return ZEX.Notify(T('no_seat'), 'error') end
  -- The place found is not always the one aimed at: checked again where they really are.
  why = ZEX.AwaitServerCallback('zex_actions:seated')
  if why ~= true then stand(sat) return ZEX.Notify(T(why or 'not_now'), 'error') end
  while sat == mine and SixM.IsSitting() and Free() and not moves() do Wait(100) end
  stand(sat)
end

if SixM.SitNearest and SixM.StandUp and SixM.IsSitting then
  Choices({ model = Config.SeatModels }, function()
    return {
      { text = T('sit'), icon = 'person', distance = 2.0, condition = function() return AltOn('6m_asseoir_alt', Config.Sit) and Free() and not SixM.IsSitting() end, action = sit },
      { text = T('stand_up'), icon = 'person', distance = 2.0, condition = function() return SixM.IsSitting() end, action = function() stand(mine) end },
    }
  end, function() return AltOn('6m_asseoir_alt', Config.Sit) or SixM.IsSitting() end)   -- someone already sitting can always stand up
  AddEventHandler('onClientResourceStop', function(name) if name == GetCurrentResourceName() and SixM.IsSitting() then SixM.StandUp() end end)
end
