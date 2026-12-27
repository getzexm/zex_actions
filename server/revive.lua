-- Helping up a player who is down. The server alone decides: who, how far, how long, and if they are really down.
-- The rule of Config.ReviveWho also counts for the items of zex_inventory that get someone up, even with Revive = false.
local said = {}
local function sayOnce(text)
  if said[text] then return end
  said[text] = true
  print('^3zex_actions: ' .. text .. '^7')
end

function CanRevive(src, to)
  local who = Config.ReviveWho
  if who == 'everyone' then return true end
  if who == 'team' then
    if not ZexM.GetPlayerTeam then
      sayOnce("Config.ReviveWho = 'team' needs a newer ZexM: nobody can help up. Write your own function instead.")
      return false
    end
    local mine = ZexM.GetPlayerTeam(src)
    return mine ~= nil and mine == ZexM.GetPlayerTeam(to)
  end
  if type(who) ~= 'function' then
    sayOnce("Config.ReviveWho: write 'everyone', 'team' or a function. Nobody can help up.")
    return false
  end
  local ok, yes = pcall(who, src, to)
  if not ok then sayOnce('Config.ReviveWho: ' .. tostring(yes)) end
  return ok and yes == true
end
exports('CanRevive', function(src, to) return CanRevive(src, to), Config.Person.Revive == true end)

if not Config.Person.Revive then return end

local function between(value, low, high, usual) return math.max(low, math.min(high, tonumber(value) or usual)) end
local SECONDS = between(Config.ReviveSeconds, 1, 60, 6)
local DISTANCE = between(Config.ReviveDistance, 1, 5, 2)
local HEALTH = between(Config.ReviveHealth, 1, 100, 50)
local helping, helped = {}, {}   -- who helps → { why }; who is down → who helps them

local function ready(src, to, metres)
  return Able(src) ~= nil and ZEX.GetPlayer(to) ~= nil and ZEX.IsDead(to) == true and Close(src, ZEX.GetPlayerCoords(to), metres)
end
-- An older zexframework does not have it: they may get up alone before the end, nothing else changes.
local function hold(to, seconds)
  local ok, held = pcall(ZEX.HoldDeath, to, seconds)
  return ok and held == true
end

RegisterNetEvent('zex_actions:revive', function(to)
  local src = source
  if helping[src] or math.type(to) ~= 'integer' or to == src or not Able(src) or not ZEX.GetPlayer(to) or not ZEX.IsDead(to) then return end
  if not Close(src, ZEX.GetPlayerCoords(to), DISTANCE + 0.5) then return Say(src, 'error', 'far') end
  if not CanRevive(src, to) then return Say(src, 'error', 'not_now') end
  if helping[src] or helped[to] then return Say(src, 'error', 'being_helped') end   -- read again: your function can wait
  local o, start, stop = {}, ZEX.GetPlayerCoords(src), GetGameTimer() + SECONDS * 1000
  helping[src], helped[to] = o, src
  local held = hold(to, SECONDS + 3)
  TriggerClientEvent('zex_actions:reviving', src, true)
  Say(src, 'info', 'reviving')
  -- The gesture of the game, seen by the others. No health is given here.
  if ZexM.AddPlayerHealth then
    ZexM.AddPlayerHealth(src, 0, { gesture = 'bandage', seconds = SECONDS, always = true }, function(state)
      if state == 'armed' then o.why = 'hands_busy' elseif state == 'stopped' or state == 'dead' then o.why = 'stopped' end
    end)
  end
  repeat
    Wait(math.max(0, math.min(200, stop - GetGameTimer())))
    if not o.why and not (ready(src, to, DISTANCE + 1.0) and Close(src, start, 1.5)) then o.why = 'stopped' end
  until o.why or GetGameTimer() >= stop
  if not o.why and not CanRevive(src, to) then o.why = 'not_now' end
  if not o.why and ZEX.Revive(to, nil, HEALTH * 2) ~= true then o.why = 'stopped' end
  helping[src], helped[to] = nil, nil
  if o.why and held then hold(to, 0) end
  if ZEX.GetPlayer(src) then
    TriggerClientEvent('zex_actions:reviving', src, false, o.why ~= nil)
    Say(src, o.why and 'error' or 'success', o.why or 'revived')
  end
  if not o.why then TriggerEvent('zex_actions:playerHelpedUp', to, src) end
end, { debit = 2 })

-- They moved or were hit: their game sees it first.
RegisterNetEvent('zex_actions:reviveStop', function()
  local o = helping[source]
  if o then o.why = o.why or 'stopped' end
end, { debit = 2 })

-- Who is down, for the players whose server has no zex_target: the card needs to know where to show.
local down = {}
local function tell(id, yes)
  id = tonumber(id)
  if not id or down[id] == yes then return end
  down[id] = yes
  TriggerClientEvent('zex_actions:down', -1, id, yes == true)
end
AddEventHandler('zex:playerDied', function(id) tell(id, true) end)
AddEventHandler('zex:playerRevived', function(id) tell(id, nil) end)
AddEventHandler('playerDropped', function() tell(source, nil) end)
ZEX.RegisterServerCallback('zex_actions:downNow', function()
  local list = {}
  for id in pairs(down) do if ZEX.IsDead(id) then list[#list + 1] = id end end
  return list
end)
