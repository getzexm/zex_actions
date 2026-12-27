-- Carrying a player. ZexM does it all: who carries whom, the attachment, what the others see, and when it ends by itself.
-- Here: who may do it, and the word of the other one.
if not Config.Person.Carry then return end
local told = false

-- What ZexM answered, in words.
local function answer(src, ok, why)
  if ok then return end
  if why == 'off' and not told then
    told = true
    print('^3zex_actions: Carry = true also needs this line in config.cfg: setr 6m_porter 1^7')
  end
  Say(src, 'error', why == 'far' and 'far' or why == 'busy' and 'carry_busy' or 'not_now')
end

RegisterNetEvent('zex_actions:carry', function(to)
  local src = source
  if not ZexM.CarryPlayer then return end
  local function ready()
    local p = Both(src, to)
    if not p or not MayDo(Config.CarryJobs, p) then return end
    local down = ZEX.IsDead(to) == true
    if down then return Config.CarryDown, p, true end
    return Config.CarryStanding, p, false
  end
  local manner, p, down = ready()
  if not manner then return end
  if not down and Config.CarryAsk and MustAsk(p, to) and not Agrees(src, to, 'ask_carry') then return end
  manner = ready()   -- they may have moved, or fallen, while they answered
  if manner then answer(src, ZexM.CarryPlayer(src, to, manner)) end
end, { debit = 2 })

-- By the one who carries; or by the one carried, if they are up and not handcuffed: nobody stays held against their will.
RegisterNetEvent('zex_actions:putDown', function()
  local src = source
  if Able(src) and ZexM.PutDownPlayer then ZexM.PutDownPlayer(src) end
end, { debit = 2 })

-- Handcuffed, they can no longer hold nor put down anyone.
AddEventHandler('zex:cuffChanged', function(id, on)
  if on and ZexM.GetCarriedPlayer and ZexM.GetCarriedPlayer(id) then ZexM.PutDownPlayer(id) end
end)

RegisterNetEvent('zex_actions:carryIn', function(id)
  local src = source
  if not ZexM.PutCarriedPlayerInVehicle or not ZexM.GetCarriedPlayer(src) then return end
  local p, v = NextTo(src, id)
  if not p then return end
  if IsLocked(v) then return Say(src, 'error', 'is_locked') end
  answer(src, ZexM.PutCarriedPlayerInVehicle(src, id))
end, { debit = 2 })
