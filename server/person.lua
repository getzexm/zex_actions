-- Players. The four functions with a capital letter also serve carry.lua. Nobody is handcuffed, searched or billed without their word, unless they are already handcuffed.
local C = Config.Person
local REACH = 3.0
local asking, refused = {}, {}   -- the player who is asked; 'from:to' → when they can be asked again

-- Both players, if they can meet now.
function Both(src, to)
  local p, other = Able(src), math.type(to) == 'integer' and to ~= src and ZEX.GetPlayer(to)
  if not p or not other then return end
  if not Close(src, ZEX.GetPlayerCoords(to), REACH) then return Say(src, 'error', 'far') end
  return p, other
end

-- true if they accept. It waits: the caller checks everything again.
function Agrees(src, to, what)
  local pair = src .. ':' .. to
  if asking[to] or (refused[pair] or 0) > GetGameTimer() then Say(src, 'error', 'refused') return false end
  asking[to] = true
  Say(src, 'info', 'asked')
  local ok, yes = ZEX.AwaitClientCallback(to, 'zex_actions:agree', what)
  asking[to] = nil
  if ok and yes == true then return true end
  refused[pair] = GetGameTimer() + 15000
  Say(src, 'error', 'refused')
  return false
end
function MustAsk(p, to) return not ZEX.IsCuffed(to) and not IsOneOf(Config.NoAskJobs, p.job.name) end
function MayDo(jobs, p) return #jobs == 0 or IsOneOf(jobs, p.job.name) end
local function itemOf(p, names)
  for _, name in ipairs(names) do if p.getItemCount(name) > 0 then return name end end
end

-- The same rule for the handcuffs of zex_inventory: the job, then the word of the other. It waits (in a thread): true, or
-- false and why. Nothing after false: the player already knows.
exports('AllowCuff', function(src, to)
  local p = Both(src, to)
  if not p then return false end
  if not MayDo(Config.CuffJobs, p) then return false, 'not_now' end
  return not MustAsk(p, to) or Agrees(src, to, 'ask_cuff')
end)

ZEX.RegisterServerCallback('zex_actions:state', function(src, to)
  if math.type(to) ~= 'integer' or not ZEX.GetPlayer(to) or not Close(src, ZEX.GetPlayerCoords(to), 6.0) then return {} end
  local dead = ZEX.IsDead(to) == true
  return { known = true, cuffed = ZEX.IsCuffed(to) == true, dead = dead, revive = C.Revive == true and dead and CanRevive(src, to) }
end)

RegisterNetEvent('zex_actions:cuff', function(to)
  local src = source
  local function ready()
    local p = Both(src, to)
    if p and not ZEX.IsCuffed(to) and not ZEX.IsDead(to) and MayDo(Config.CuffJobs, p) then return p, itemOf(p, Config.CuffItems) end
  end
  local p, item = ready()
  if not C.Cuff or not item or MustAsk(p, to) and not Agrees(src, to, 'ask_cuff') then return end
  p, item = ready()
  if not item or not p.removeItem(item, 1) then return end
  if ZEX.SetCuffed(to, true) ~= true then p.addItem(item, 1) return Say(src, 'error', 'not_now') end
  Say(src, 'success', 'cuffed')
  Say(to, 'info', 'cuffed_you')
end, { debit = 2 })

RegisterNetEvent('zex_actions:uncuff', function(to)
  local src = source
  local p = Both(src, to)
  if not C.Uncuff or not p or not ZEX.IsCuffed(to) or not itemOf(p, Config.UncuffItems) then return end
  if ZEX.SetCuffed(to, false) ~= true then return Say(src, 'error', 'not_now') end
  Say(src, 'success', 'freed')
  Say(to, 'info', 'freed_you')
end, { debit = 2 })

RegisterNetEvent('zex_actions:search', function(to)
  local src = source
  local p = Both(src, to)
  if not C.Search or not AltOn('6m_fouille_alt', true) or not p or not MayDo(Config.SearchJobs, p) then return end
  if MustAsk(p, to) and not ZEX.IsDead(to) and not Agrees(src, to, 'ask_search') then return end
  p = Both(src, to)
  if p and not p.openPlayer(to) then Say(src, 'error', 'not_now') end
end, { debit = 2 })

RegisterNetEvent('zex_actions:bill', function(to, amount, label)
  local src = source
  local function ready()
    local p = Both(src, to)
    return p and p.job.name ~= 'unemployed' and MayDo(Config.BillJobs, p) and p
  end
  if not C.Bill or type(label) ~= 'string' or #label > 240 or not ready() then return end
  if math.type(amount) ~= 'integer' or amount < 1 then return Say(src, 'error', 'amount_wrong') end
  if ZEX.RefusesLink and ZEX.RefusesLink(src, label) then return end
  if not ZEX.IsCuffed(to) and not Agrees(src, to, 'ask_bill') then return end
  local p = ready()
  if not p then return end
  local ok, why = ZEX.CreateBill(src, to, amount, label, p.job.name)
  Say(src, ok and 'success' or 'error', ok and 'billed' or why == 'amount' and 'amount_wrong' or 'not_now')
end, { debit = 2 })

AddEventHandler('playerDropped', function()
  local src = tostring(source)
  for pair in pairs(refused) do if pair:match('^' .. src .. ':') or pair:match(':' .. src .. '$') then refused[pair] = nil end end
end)
