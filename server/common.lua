-- The player asks, the server checks: the hands, the distance, the right, the item, the money.
local T = ZEX.Text
function Say(src, kind, name, ...) ZEX.Notify(src, T(name, ...), kind) end

-- The player who asks, if they can do something now; else nil.
function Able(src)
  local p = ZEX.GetPlayer(src)
  return p and not ZEX.IsDead(src) and not ZEX.IsCuffed(src) and p or nil
end

function Close(src, at, metres)
  local p = ZEX.GetPlayerCoords(src)
  if not p or not at or type(at.x) ~= 'number' or type(at.y) ~= 'number' or type(at.z) ~= 'number' then return false end
  return #(p - vector3(at.x + 0.0, at.y + 0.0, at.z + 0.0)) <= metres   -- false too for a number that is not one
end

-- Next to one of these places? None written: everywhere.
function AtOneOf(src, places, metres)
  for _, at in ipairs(places) do if Close(src, at, metres) then return true end end
  return #places == 0
end

function IsOneOf(list, name)
  for _, v in ipairs(list) do if v == name then return true end end
  return false
end
