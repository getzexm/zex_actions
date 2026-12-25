-- The bins, recognised by their model. They open in the inventory: what is on the right is what the bin holds.
local T = ZEX.Text

if Config.BinThrow or Config.BinSearch then   -- both off in config.lua: a line of config.cfg does not say which one to open
  Choices({ model = Config.BinModels }, function()
    if not ZEX.AwaitServerCallback('zex_actions:bins') then return {} end   -- the inventory of the server cannot open one
    local search = Config.BinSearch
    return { { text = T(search and 'bin' or 'bin_throw'), icon = search and 'search' or 'bag', distance = 2.0, condition = Free, action = function(t)
      local at = t.position or t.coords   -- the same for all the players: where the bin stands, not the point aimed at
      local ok, why = ZEX.AwaitServerCallback('zex_actions:bin', t.model, { x = at.x, y = at.y, z = at.z })
      if why then ZEX.Notify(T(why), ok and 'info' or 'error') end
    end } }
  end, function() return AltOn('6m_poubelles_alt', true) end)
end
