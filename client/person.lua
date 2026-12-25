-- A player: only what fits them now. The server knows if they are handcuffed or down; it is asked at most once a second.
local T = ZEX.Text
local C = Config.Person
local about, asked, at = {}, nil, -1000

function PlayerState(player)
  local now = GetGameTimer()
  if asked ~= player or now - at > 1000 then
    if asked ~= player then about = {} end
    asked, at = player, now
    CreateThread(function()
      local s = ZEX.AwaitServerCallback('zex_actions:state', player)
      if asked == player then about = type(s) == 'table' and s or {} end
    end)
  end
  return about
end

Choices({ type = 'player' }, function()
  local l = {}
  local function add(text, icon, condition, action)
    l[#l + 1] = { text = T(text), icon = icon, distance = 2.5, action = action,
      condition = function(t) return t.player ~= nil and Free() and condition(PlayerState(t.player)) end }
  end
  local function ask(what) return function(t) TriggerServerEvent('zex_actions:' .. what, t.player) end end
  if C.Revive then
    add('revive', 'heart', function(s) return s.revive and not IsReviving() end, ask('revive'))
    l[#l].distance = Config.ReviveDistance
  end
  if C.Give then
    add('give', 'hand', function() return GetResourceState('zex_inventory') == 'started' end, function() exports.zex_inventory:Open() end)
  end
  if C.Cuff then
    add('cuff', 'cuffs', function(s) return s.known and not s.cuffed and not s.dead and HasJob(Config.CuffJobs) and Carried(Config.CuffItems) ~= nil end, ask('cuff'))
  end
  if C.Uncuff then add('uncuff', 'cuffs', function(s) return s.cuffed and Carried(Config.UncuffItems) ~= nil end, ask('uncuff')) end
  if C.Search then add('search', 'search', function(s) return AltOn('6m_fouille_alt', true) and s.known and HasJob(Config.SearchJobs) end, ask('search')) end
  if C.Bill then   -- the amount and the reason: in the menu of your server, or written one after the other
    add('bill', 'money', function(s) return s.known and not s.dead and JobName() ~= 'unemployed' and HasJob(Config.BillJobs) end, function(t)
      local amount, label = AskAmount({ title = T('bill_amount'), ok = T('bill'), icon = 'money', reason = T('bill_reason') })
      if amount then TriggerServerEvent('zex_actions:bill', t.player, amount, label) end
    end)
  end
  if C.ShowId then
    add('show_id', 'person', function() return Carried({ Config.IdItem }) ~= nil end, function()
      local o = Carried({ Config.IdItem })
      if o then ZEX.UseItem(o.slot) end
    end)
  end
  return l
end)
