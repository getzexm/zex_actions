-- Carrying a player: only the lines of Alt. The server asks and checks, ZexM does the rest.
if not Config.Person.Carry or not SixM.GetCarriedPlayer then return end
local T = ZEX.Text
local function hands() return Free() and not SixM.GetCarriedPlayer() and not SixM.GetPlayerCarrier() end

Choices({ type = 'player' }, function()
  local l = {}
  local function add(text, manner, down)
    if not manner then return end
    l[#l + 1] = { text = T(text), icon = 'hand', distance = 2.5,
      condition = function(t)
        if not t.player or not hands() or not HasJob(Config.CarryJobs) then return false end
        local s = PlayerState(t.player)
        return s.known == true and (s.dead == true) == down
      end,
      action = function(t) TriggerServerEvent('zex_actions:carry', t.player) end }
  end
  add('carry', Config.CarryDown, true)
  add(Config.CarryStanding == 'escort' and 'escort' or 'carry', Config.CarryStanding, false)
  return l
end)

-- Wherever they aim: the one they carry is against them, too close to aim at.
Choices({ type = 'here' }, function()
  local function down() TriggerServerEvent('zex_actions:putDown') end
  return {
    { text = T('put_down'), icon = 'hand', condition = function() return Free() and SixM.GetCarriedPlayer() ~= nil end, action = down },
    { text = T('get_down'), icon = 'hand', condition = function() return Free() and SixM.GetPlayerCarrier() ~= nil end, action = down },
  }
end)

-- Not the wheel.
local function hasSeat(v)
  for i = 0, GetVehicleMaxNumberOfPassengers(v) - 1 do if IsVehicleSeatFree(v, i) then return true end end
  return false
end

Choices({ type = 'vehicle' }, function()
  return { { text = T('put_in_vehicle'), icon = 'car', distance = 3.5,
    condition = function(t)
      local who = Free() and SixM.GetCarriedPlayer()
      return who and not PlayerState(who).dead and SixM.GetVehicleNetworkId ~= nil and SixM.GetVehicleNetworkId(t.entity) ~= 0
        and hasSeat(t.entity) or false
    end,
    action = function(t) TriggerServerEvent('zex_actions:carryIn', SixM.GetVehicleNetworkId(t.entity)) end } }
end)
