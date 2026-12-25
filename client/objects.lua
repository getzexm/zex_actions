-- The objects of the street, recognised by their model.
local T = ZEX.Text
local function choice(text, icon, action, condition) return { text = text, icon = icon, distance = 2.0, condition = condition or Free, action = action } end
local function place(t) return { x = t.coords.x, y = t.coords.y, z = t.coords.z } end

do
  local function here()
    local me, places = GetEntityCoords(PlayerPedId()), Config.BankPlaces
    for _, at in ipairs(places) do if #(me - at) <= 4.0 then return Free() end end
    return #places == 0 and Free()
  end
  -- What they own, read again three times a second at most.
  local accounts, looked = {}, -1000
  local function owns(account)
    if GetGameTimer() - looked > 300 then accounts, looked = (ZEX.GetPlayerData() or {}).accounts or {}, GetGameTimer() end
    return accounts[account] or 0
  end
  Choices({ model = Config.BankModels }, function()
    local l = { choice(T('balance'), 'money', function(t) TriggerServerEvent('zex_actions:bank', 'balance', place(t)) end, here) }
    for _, way in ipairs({ { 'withdraw', 'bank', T('withdraw_amount') }, { 'deposit', 'money', T('deposit_amount') } }) do
      local how, account = way[1], way[2]
      -- With the menu of the server: one line, it asks for the amount. Without one: a line for each sum they can pay.
      l[#l + 1] = choice(T(how), 'money', function(t)
        local have = owns(account)
        local amount = AskAmount({ title = way[3], ok = T(how), icon = 'money', have = have, note = account == 'bank' and T('balance_is', ZEX.FormatMoney(have)) or nil })
        if amount then TriggerServerEvent('zex_actions:bank', how, place(t), amount) end
      end, function() return AsksAmounts() and here() end)
      local function line(text, amount, least)
        l[#l + 1] = choice(T(how) .. ' · ' .. text, 'money', function(t) TriggerServerEvent('zex_actions:bank', how, place(t), amount) end,
          function() return not AsksAmounts() and owns(account) >= least and here() end)
      end
      for _, sum in ipairs(Config.BankAmounts) do line(ZEX.FormatMoney(sum), sum, sum) end
      if Config.BankAll then line(T('bank_all'), 'all', 1) end
    end
    for _, c in ipairs(l) do c.keep = true end   -- more than the six lines of zex_target: the list slides
    return l
  end, function() return AltOn('6m_distributeurs_alt', Config.Bank) end)
end

for number, machine in ipairs(Config.Machines) do
  Choices({ model = machine.models }, function()
    local l = {}
    for _, g in ipairs(ZEX.AwaitServerCallback('zex_actions:goods', number) or {}) do
      l[#l + 1] = choice(g.text, 'bag', function(t) TriggerServerEvent('zex_actions:buy', number, g.i, place(t)) end)
    end
    return l
  end, function() return AltOn('6m_machines_alt', Config.Vending) end)
end
