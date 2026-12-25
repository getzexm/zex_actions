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

-- What nobody threw there: Config.BinItems, one at most, not twice in a row in the same place.
local places, players = {}, {}   -- a place, a player → when they can find something again
local function find(src, p)
  if #Config.BinItems == 0 then return end
  local now, me = GetGameTimer(), ZEX.GetPlayerCoords(src)
  local here = ('%d:%d:%d'):format(math.floor(me.x / 4), math.floor(me.y / 4), math.floor(me.z / 4))   -- where they stand, not what they say
  if (players[p.identifier] or 0) > now or (places[here] or 0) > now then return 'bin_wait' end
  for _, l in ipairs({ places, players }) do for k, stop in pairs(l) do if stop <= now then l[k] = nil end end end
  players[p.identifier], places[here] = now + math.floor(Config.BinSeconds * 1000), now + math.floor(Config.BinMinutes * 60000)
  local draw = math.random() * 100
  for _, o in ipairs(Config.BinItems) do
    draw = draw - o[2]
    if draw < 0 then
      if p.addItem(o[1], 1) ~= true then return 'no_room' end
      return Say(src, 'success', 'bin_found', (ZEX.GetItems()[o[1]] or {}).label or o[1])
    end
  end
end

-- Can the inventory of this server open a bin? Another one needs RegisterStash and OpenStash. The console says it once, at the start.
ZEX.RegisterServerCallback('zex_actions:bins', function() return ON and (ZEX.HasStashes()) end)
if ON then
  SetTimeout(11000, function()   -- the other inventory may start after this resource
    local yes, why = ZEX.HasStashes()
    if not yes then print(('^3zex_actions: the bins are not offered, %s. README.md of zexframework, "Another inventory".^7'):format(why)) end
  end)
end

-- Opens the bin. Returns true, or false; and the name of a text, if there is something to say.
ZEX.RegisterServerCallback('zex_actions:bin', function(src, model, at)
  local p = Able(src)
  if not p or not ON or not AltOn('6m_poubelles_alt', true) or not models[model] or type(at) ~= 'table' then return false, 'not_now' end
  if not Close(src, at, REACH) then return false, 'far' end
  local name = binAt(model, vector3(at.x + 0.0, at.y + 0.0, at.z + 0.0), ZEX.GetInstance(src) or 0, p.identifier)
  stash(name)
  local why = Config.BinSearch and find(src, p) or nil
  if p.openStash(name, ZEX.GetPlayerCoords(src)) == false then return false, 'not_now' end
  return true, why
end)
