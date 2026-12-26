-- The objects of the street. ZexM does not tell the server where they are: the place comes from the game of the player.
-- Config.BankPlaces: the places the server accepts for the bank.
-- Config.BankPlaces stops that: there, the server only believes its own places.
local REACH = 4.0
local function at(src, on, place)
  local p = on and Able(src)
  if not p then return end
  if type(place) ~= 'table' or not Close(src, place, REACH) then return Say(src, 'error', 'far') end
  return p
end

-- Cash machines
if AltOn('6m_distributeurs_alt', Config.Bank) and #Config.BankPlaces == 0 and GetConvarInt('sv_maxclients', 32) > 1 then   -- alone, nobody to protect from
  print('^3zex_actions: Config.BankPlaces is empty: write the places of your machines there.^7')
  print('^3To stop that: stand at each cash machine, type /coords, and write the place in zex_actions/config.lua.^7')
end
local deposited = {}   -- player → when they can put money in the bank again
local WAYS = { deposit = { 'money', 'bank' }, withdraw = { 'bank', 'money' } }
RegisterNetEvent('zex_actions:bank', function(how, place, amount)
  local src = source
  local p, way = at(src, AltOn('6m_distributeurs_alt', Config.Bank), place), WAYS[how]
  if not p then return end
  if not AtOneOf(src, Config.BankPlaces, REACH) then return Say(src, 'error', 'far') end
  if way then
    local now = GetGameTimer()
    for id, stop in pairs(deposited) do if stop <= now then deposited[id] = nil end end
    if how == 'deposit' and deposited[p.identifier] then return Say(src, 'error', 'not_now') end
    if amount == 'all' then amount = p.getAccountMoney(way[1]) end
    if math.type(amount) ~= 'integer' or amount < 1 then return Say(src, 'error', 'amount_wrong') end
    if not p.removeAccountMoney(way[1], amount, how) then return Say(src, 'error', 'no_money') end
    if not p.addAccountMoney(way[2], amount, how) then
      p.addAccountMoney(way[1], amount, how)
      return Say(src, 'error', 'not_now')
    end
    if how == 'deposit' then deposited[p.identifier] = now + math.floor(Config.BankSeconds * 1000) end
  elseif how ~= 'balance' then return end
  Say(src, 'money', 'balance_is', ZEX.FormatMoney(p.getAccountMoney('bank') or 0))
end, { debit = 2 })

-- Vending machines
ZEX.RegisterServerCallback('zex_actions:goods', function(_, number)
  local l, items, machine = {}, ZEX.GetItems(), Config.Machines[number]
  for i, g in ipairs(machine and machine.items or {}) do
    if items[g[1]] then l[#l + 1] = { i = i, text = ('%s · %s'):format(items[g[1]].label, ZEX.FormatMoney(g[2])) } end
  end
  return l
end)
RegisterNetEvent('zex_actions:buy', function(number, i, place)
  local src = source
  local machine = number ~= nil and Config.Machines[number]
  local g, p = machine and i ~= nil and machine.items[i], at(src, AltOn('6m_machines_alt', Config.Vending), place)
  if not p or not g then return end
  if not p.canCarryItem(g[1], 1) then return Say(src, 'error', 'no_room') end
  if not p.removeMoney(g[2], 'vending ' .. g[1]) then return Say(src, 'error', 'no_money') end
  if not p.addItem(g[1], 1) then
    p.addMoney(g[2], 'vending ' .. g[1])
    Say(src, 'error', 'no_room')
  end
end, { debit = 3 })
