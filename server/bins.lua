-- The bins: a stash of the framework for each one, never written in the database. What is thrown stays in THIS bin, for everyone,
-- until its time is over. The framework moves the items and checks them, like for any stash (RegisterStash, README.md of zexframework).
-- ZexM does not tell the server where the objects of the street are: the place comes from the game of the player, and only counts
-- next to them. A bin holds what was put in it, and what BinItems gives.
local REACH, SAME = 4.0, 0.5   -- metres: to the bin; between two places given for the same bin
local MOST, EACH = 500, 20     -- bins remembered, in all and for the player who opened them first; the oldest leaves, its items stay until their time is over
local T = ZEX.Text
local ON = Config.BinThrow or Config.BinSearch
local models, bins = {}, {}    -- hash → true; { at, model, instance, name, by, seen }
for _, name in ipairs(Config.BinModels) do models[GetHashKey(name)] = true end

local function stash(name)
  return ZEX.RegisterStash(name, { label = T('bin_label'), slots = Config.BinSlots, weight = Config.BinWeight, temporary = true,
    minutes = Config.BinKeepMinutes, refused = Config.BinForbidden, put = Config.BinThrow, take = Config.BinSearch })
end

-- One place less: the bin nobody opened for the longest time. by: among those of this player, so nobody makes the others lose theirs.
local function forget(most, by)
  local n, old = 0, nil
  for i, b in ipairs(bins) do
    if not by or b.by == by then
      n = n + 1
      if not old or b.seen < bins[old].seen then old = i end
    end
  end
  if n >= most then table.remove(bins, old) end
end

-- The name of the stash of this bin. Two players do not give exactly the same place: the closest known one of this model.
local function binAt(model, at, instance, by)
  local found, far = nil, SAME
  for _, b in ipairs(bins) do
    local d = b.model == model and b.instance == instance and #(b.at - at) or math.huge
    if d < far then found, far = b, d end
  end
  if not found then
    forget(EACH, by)
    forget(MOST)
    found = { at = at, model = model, instance = instance, by = by,
      name = ('bin:%d:%x:%d:%d:%d'):format(instance, model & 0xffffffff, math.floor(at.x * 10), math.floor(at.y * 10), math.floor(at.z * 10)) }
    bins[#bins + 1] = found
  end
  found.seen = GetGameTimer()
  return found.name
end

-- What nobody threw there: Config.BinItems, not twice in a row in the same place. The server alone draws.
local TOP = 10                   -- items in one search, at most, whatever is written
local list = {}                  -- { name, chance, least, most }

-- One line of the list, checked. nil and why: 'item' (its name), 'chance' or 'count'.
local function line(name, chance, least, most)
  if type(name) ~= 'string' or name == '' then return nil, 'item' end
  if type(chance) ~= 'number' or not (chance > 0 and chance <= 1000000) then return nil, 'chance' end
  least = least == nil and 1 or type(least) == 'number' and math.tointeger(least)
  most = most == nil and least or type(most) == 'number' and math.tointeger(most)
  if not least or not most or least < 1 or most < least or most > 1000000 then return nil, 'count' end
  return { name, chance, least, most }
end
local function read(lines)
  if type(lines) ~= 'table' then return nil, 'list' end
  local l = {}
  for i, o in ipairs(lines) do
    local good, why = line(table.unpack(type(o) == 'table' and o or {}, 1, 4))
    if not good then return nil, why, i end
    l[#l + 1] = good
  end
  return l
end
for i, o in ipairs(type(Config.BinItems) == 'table' and Config.BinItems or {}) do
  local good, why = line(table.unpack(type(o) == 'table' and o or {}, 1, 4))
  if good then list[#list + 1] = good
  else print(('^3zex_actions: Config.BinItems, line %d is not used, wrong %s. Write { \'water\', 10 } or { \'water\', 10, 1, 3 }.^7'):format(i, why)) end
end

-- Cash that is not an item on this server is still money. An inventory that does not give its list: it says itself what it refuses.
local function exists(items, name) return name == 'money' or next(items) == nil or items[name] ~= nil end
local told = {}
local function sayUnknown(items)
  local l, some = {}, false
  for _, o in ipairs(list) do
    if exists(items, o[1]) then some = some or o[1] ~= 'money'
    elseif not told[o[1]] then told[o[1]], l[#l + 1] = true, o[1] end
  end
  if #l == 0 then return end
  -- Not one of them: no inventory here, or one with its own names. Nothing is written wrong.
  if not some then print(('zex_actions: none of the items of Config.BinItems is on this server, the bins do not give them: %s.'):format(table.concat(l, ', ')))
  else print(('^3zex_actions: the bins never give these, no item has this name on this server: %s. See Config.BinItems.^7'):format(table.concat(l, ', '))) end
end

-- { { name =, count = } }, all different. The chances are out of 100; more than 100 in all, they share it.
local function draw(items)
  if math.random() * 100 < (tonumber(Config.BinNothing) or 0) then return {} end
  local left, got = {}, {}
  for _, o in ipairs(list) do if exists(items, o[1]) then left[#left + 1] = o end end
  local most = math.max(1, math.min(TOP, math.floor(tonumber(Config.BinMost) or 1)))
  for _ = 1, math.random(1, most) do
    local all = 0
    for _, o in ipairs(left) do all = all + o[2] end
    local at = math.random() * math.max(100, all)
    for i, o in ipairs(left) do
      at = at - o[2]
      if at < 0 then
        got[#got + 1] = { name = o[1], count = math.random(o[3], o[4]) }
        table.remove(left, i)
        break
      end
    end
  end
  return got
end

-- In the bin that is open. What it cannot take (full, a bag, nothing can be thrown in it, another inventory) goes to the player.
local function give(p, items, name, o)
  if o.name == 'money' and not items.money then   -- a simple account
    return p.addMoney(o.count, 'bin') == true and 'player'
  end
  local bin = ZEX.GetStash and ZEX.GetStash(name)
  if bin and bin.addItem(o.name, o.count) == true then return 'bin' end
  return p.addItem(o.name, o.count) == true and 'player'
end

-- Returns the name of a text, if there is something to say. name: the stash of the bin, open.
local places, players = {}, {}   -- a place, a player → when they can find something again
local function find(src, p, name, at)
  if #list == 0 then return end
  local now, me = GetGameTimer(), ZEX.GetPlayerCoords(src)
  local here = ('%d:%d:%d'):format(math.floor(me.x / 4), math.floor(me.y / 4), math.floor(me.z / 4))   -- where they stand, not what they say
  if (players[p.identifier] or 0) > now or (places[here] or 0) > now then return 'bin_wait' end
  TriggerEvent('zex_actions:binSearch', src, at)
  if WasEventCanceled() then return end   -- another script says no: nothing is drawn, and they can try again
  for _, l in ipairs({ places, players }) do for k, stop in pairs(l) do if stop <= now then l[k] = nil end end end
  players[p.identifier], places[here] = now + math.floor(Config.BinSeconds * 1000), now + math.floor(Config.BinMinutes * 60000)
  local items = ZEX.GetItems() or {}
  sayUnknown(items)
  local found, words, lost = {}, {}, false
  for _, o in ipairs(draw(items)) do
    o.where = give(p, items, name, o)
    if o.where then
      found[#found + 1] = o
      local label = o.name == 'money' and ZEX.FormatMoney(o.count) or (items[o.name] or {}).label or o.name
      words[#words + 1] = o.name ~= 'money' and o.count > 1 and ('%d × %s'):format(o.count, label) or label
    else lost = true end
  end
  if #found > 0 then
    Say(src, 'success', 'bin_found', table.concat(words, ', '))
    TriggerEvent('zex_actions:binFound', src, found, at)
  end
  return lost and 'no_room' or nil
end

-- For the other scripts of the server. The changes last until this resource starts again; config.lua is not written.
local function copy()
  local l = {}
  for i, o in ipairs(list) do l[i] = { o[1], o[2], o[3], o[4] } end
  return l
end
local function drop(name)
  for i, o in ipairs(list) do if o[1] == name then table.remove(list, i) return true end end
  return false
end
exports('GetBinItems', copy)
exports('SetBinItems', function(lines)          -- the same lines as Config.BinItems. All, or nothing
  local l, why, i = read(lines)
  if not l then return false, why, i end
  list = l
  sayUnknown(ZEX.GetItems() or {})
  return true
end)
exports('AddBinItem', function(name, chance, least, most)   -- already there: this one replaces it
  local o, why = line(name, chance, least, most)
  if not o then return false, why end
  if not exists(ZEX.GetItems() or {}, name) then return false, 'item' end
  drop(name)
  list[#list + 1] = o
  return true
end)
exports('RemoveBinItem', drop)

-- Can the inventory of this server open a bin? Another one needs RegisterStash and OpenStash. The console says it once, at the start.
ZEX.RegisterServerCallback('zex_actions:bins', function() return ON and (ZEX.HasStashes()) end)
if ON then
  SetTimeout(11000, function()   -- the other inventory may start after this resource
    local yes, why = ZEX.HasStashes()
    if yes then sayUnknown(ZEX.GetItems() or {}) else print(('^3zex_actions: the bins are not offered, %s. README.md of zexframework, "Another inventory".^7'):format(why)) end
  end)
end

-- Opens the bin. Returns true, or false; and the name of a text, if there is something to say.
ZEX.RegisterServerCallback('zex_actions:bin', function(src, model, at)
  local p = Able(src)
  if not p or not ON or not AltOn('6m_poubelles_alt', true) or not models[model] or type(at) ~= 'table' then return false, 'not_now' end
  if not Close(src, at, REACH) then return false, 'far' end
  local name = binAt(model, vector3(at.x + 0.0, at.y + 0.0, at.z + 0.0), ZEX.GetInstance(src) or 0, p.identifier)
  stash(name)
  if p.openStash(name, ZEX.GetPlayerCoords(src)) == false then return false, 'not_now' end
  return true, Config.BinSearch and find(src, p, name, vector3(at.x + 0.0, at.y + 0.0, at.z + 0.0)) or nil
end)
