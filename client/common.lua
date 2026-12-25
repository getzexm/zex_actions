-- The game of the player shows the choices and asks; the server checks and does. zex_target shows them: without it, nothing.
local T = ZEX.Text

function Free() return not ZEX.IsCuffed() and not ZEX.IsDead() and not IsPedInAnyVehicle(PlayerPedId(), false) end

-- What they carry and their job, read again only when they change: the conditions are called while the player aims.
local items, job
AddEventHandler('zex:onSlots', function(which) if which == 'player' then items = nil end end)
AddEventHandler('zex:onInventory', function(which) if which == 'player' then items = nil end end)
AddEventHandler('zex:onPlayerLoaded', function() items, job = nil, nil end)
AddEventHandler('zex:onJob', function() job = nil end)

-- The first item with one of these names, or nil. test(item), optional.
function Carried(names, test)
  if not items then
    local inventory = ZEX.GetInventory()
    items = inventory and inventory.items or {}
  end
  for _, name in ipairs(names) do
    for _, o in ipairs(items) do if o.name == name and (not test or test(o)) then return o end end
  end
end

function JobName()
  job = job or (ZEX.GetPlayerData() or {}).job
  return job and job.name or 'unemployed'
end
function HasJob(names)
  if #names == 0 then return true end
  for _, name in ipairs(names) do if JobName() == name then return true end end
  return false
end

-- The menu of your server asks for the amounts (README.md of zexframework, "Your own menu"). Without one, WriteAmount.
-- Asked while the player aims: read again three times a second at most.
local menu, looked = false, -1000
function AsksAmounts()
  if GetGameTimer() - looked > 300 then menu, looked = ZEX.HasMenu('amount'), GetGameTimer() end
  return menu
end

-- Without a menu: the text entry of ZexM, the amount then the reason. nil: they gave up, or cannot write any more.
local writing = false
local function write(title, most)
  DisplayOnscreenKeyboard(1, title, '', '', '', '', '', most)
  local state = UpdateOnscreenKeyboard()
  while state == 0 do
    Wait(100)
    if not Free() then CancelOnscreenKeyboard() return nil end
    state = UpdateOnscreenKeyboard()
  end
  local text = state == 1 and GetOnscreenKeyboardResult() or ''
  return text:find('%S') and text or nil
end
local function WriteAmount(o)
  if writing or IsNuiFocused() or IsPauseMenuActive() or UpdateOnscreenKeyboard() == 0 then return nil, 'busy' end
  writing = true
  -- Only digits, by the place of the key: the top row of a French keyboard too, without Shift. They see the number they send.
  if SixM.SetOnscreenKeyboardDigits then SixM.SetOnscreenKeyboardDigits(true) end
  local n, reason = write(o.title, 12), nil
  if n then
    n = math.tointeger(tonumber(n))
    if not n or n < 1 then writing = false return nil, 'wrong' end
    reason = write(o.reason, 80)
  end
  writing = false
  if not reason then return nil, 'closed' end
  return n, reason
end
AddEventHandler('onClientResourceStop', function(name)
  if writing and name == GetCurrentResourceName() then CancelOnscreenKeyboard() end
end)

function AskAmount(o)
  o.condition, o.owner = Free, GetCurrentResourceName()
  local n, reason
  if AsksAmounts() then n, reason = ZEX.AskAmount(o) else n, reason = WriteAmount(o) end
  if not n and reason ~= 'closed' then ZEX.Notify(T(reason == 'wrong' and 'amount_wrong' or 'not_now'), 'error') end
  return n, reason
end

-- The choices of the config, once the texts are here. on(): the line of config.cfg, asked each time the player aims.
local waiting = {}
function Choices(what, list, on) waiting[#waiting + 1] = { what, list, on } end
local function only(on, l)
  for _, c in ipairs(on and l or {}) do
    local rest = c.condition
    c.condition = function(t) return on() and (rest == nil or rest(t)) end
  end
  return l
end
CreateThread(function()
  Wait(0)   -- the files after this one add theirs first: at a restart, the texts are already here
  while not ZEX.HasTexts() or not ZEX.IsPlayerLoaded() do Wait(500) end
  for _, w in ipairs(waiting) do
    local list = only(w[3], w[2]())
    if #list > 0 then ZEX.AddTarget(w[1], list) end
  end
end)

-- Someone asks: Config.AcceptKey (E) to accept. Doing nothing refuses.
local ACCEPT = Config.AcceptKey or 38
ZEX.RegisterClientCallback('zex_actions:agree', function(what)
  local text = T(what) .. ' ' .. T('accept')
  local stop, yes = GetGameTimer() + 9500, false
  local shown = ZEX.ShowPrompt({ key = ACCEPT, text = text, vehicle = true })
  while GetGameTimer() < stop and not yes do
    if not shown then
      BeginTextCommandDisplayHelp('STRING')
      AddTextComponentSubstringPlayerName('~INPUT_CONTEXT~ ' .. text)
      EndTextCommandDisplayHelp(0, false, false, 600)
    end
    yes = IsControlJustPressed(0, ACCEPT) and not IsNuiFocused()
    Wait(0)
  end
  if shown then ZEX.HidePrompt() end
  return yes
end)
