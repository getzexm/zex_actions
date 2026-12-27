-- What can be done with Alt. true: on, false: off. Restart the server after a change.
-- The models of the machines, bins and benches: defaults.lua.
Config = {}

-- A vehicle
Config.Vehicle = {
  Doors = true,        -- opens or closes the door, the hood or the trunk aimed at
  Lock = true,         -- locks and unlocks, with its key
  Enter = true,        -- gets in, at a free seat
  Repair = true,       -- with one of RepairItems
  Clean = true,        -- with one of CleanItems
  Flip = true,         -- puts it back on its wheels
  Engine = true,       -- the driver turns it on and off with EngineKey, from the version of ZexM that can
  Windows = true,      -- each one aboard lowers and raises their own window with WindowKey: everyone sees it
}
Config.EngineKey = 'Y'  -- the same for all the players
Config.WindowKey = 'K'  -- the same for all the players. Does nothing in the air: the game flies planes with it
Config.KeyItem = 'car_key'
Config.RepairItems = { 'repair_kit', 'toolbox' }
Config.CleanItems = { 'wash_kit' }

-- A player. They are asked first, unless they are handcuffed: no answer in 10 seconds means no.
Config.Person = {
  Give = true,         -- opens the inventory, to give an item
  Cuff = true,         -- handcuffs, with one of CuffItems
  Uncuff = true,       -- frees them, with one of UncuffItems
  Search = true,       -- opens what they carry; someone who is down does not have to accept
  Bill = true,         -- a bill for the company of your job
  ShowId = true,       -- shows your identity card
  Revive = false,      -- helps up a player who is down. Off at the start; the settings are just below
  Carry = false,       -- carries someone, puts them down, in a vehicle. Off at the start; settings below
}

Config.AcceptKey = 38       -- the control that accepts: 38 is E, 246 is Y

-- Helping up. The one who helps must not move, nor be hit, nor have a weapon in hand.
Config.ReviveSeconds = 6    -- how long it takes, from 1 to 60
Config.ReviveDistance = 2.0 -- in metres, from 1 to 5
Config.ReviveHealth = 50    -- the health they get back, in % of full health
Config.ReviveWho = 'everyone' -- who can help, with an item too: 'everyone', 'team' (ZexM.SetPlayerTeam), or function(helper, down) return true end

-- Carrying. A trial of ZexM, which does it all: it also needs `setr 6m_porter 1` in config.cfg.
Config.CarryDown = 'shoulder'    -- someone who is down: 'shoulder', or false: not them
Config.CarryStanding = 'escort'  -- someone standing: 'escort', 'shoulder', or false: not them
Config.CarryAsk = true           -- someone standing is asked first, unless they are handcuffed
Config.CarryJobs = {}            -- { 'ambulance', 'police' }: only these jobs. {}: everyone

Config.CuffItems = { 'handcuffs', 'zip_ties' }           -- one is used up
Config.UncuffItems = { 'handcuff_key' }                  -- kept
Config.IdItem = 'id_card'
Config.CuffJobs = {}        -- { 'police' }: only these jobs. {}: everyone who has the item
Config.SearchJobs = {}      -- {}: everyone
Config.BillJobs = {}        -- {}: every job. A player without a job has no company: no bill
Config.NoAskJobs = {}       -- { 'police' }: these jobs do not ask before handcuffs and searches

-- The objects of the street
Config.Bank = true          -- cash machines: balance, deposit, withdraw
Config.BankAmounts = { 100, 500, 1000, 5000 }   -- the sums shown: those they can pay. With a menu of yours, it asks for the amount instead
Config.BankAll = true       -- and everything, in one line
Config.BankSeconds = 5      -- between two deposits
Config.BankPlaces = {}      -- { vector3(-2148.2, -5613.6, 4.8) }: only these places. {}: every machine. With places here, only those are accepted

Config.Vending = true       -- vending machines: the item, its price. Six items at most for each
Config.Machines = {
  { models = { 'prop_am_vending_soda_01a' }, items = { { 'soda', 3 }, { 'energy_drink', 5 } } },
  { models = { 'prop_am_vending_water_01a' }, items = { { 'water', 2 } } },
  { models = { 'prop_am_vending_snacks_01a' }, items = { { 'chips', 3 }, { 'candy_bar', 2 }, { 'nuts', 3 } } },
  { models = { 'prop_am_vending_fridge_01a' }, items = { { 'water', 2 }, { 'soda', 3 } } },
}

-- The bins. They open in the inventory. An item thrown stays in this bin: everyone sees it and can take it back.
Config.BinThrow = true      -- throw an item
Config.BinSearch = true     -- take what is inside
Config.BinKeepMinutes = 60  -- how long an item stays in a bin. 0: destroyed at once. A restart empties them all
Config.BinSlots = 20        -- different items in one bin
Config.BinWeight = 50000    -- in grams, for one bin. 0: no limit
Config.BinForbidden = { 'id_card' }   -- never thrown. Nor a bag: it would leave with what it holds
-- What a search finds by luck, in the bin that opens. One line per item: its name in items.lua, its chance out of 100, how many at
-- least, how many at most. Without the two last numbers: one. {}: nothing is ever found.
Config.BinItems = {
  { 'paper_note', 16 },
  { 'chips', 10 },
  { 'candy_bar', 10 },
  { 'apple', 9 },
  { 'banana', 8 },
  { 'soda', 8, 1, 2 },
  { 'water', 8 },
  { 'money', 8, 1, 10 },      -- cash, in dollars
  { 'bubble_gum', 7 },
  { 'dice', 4 },
  { 'playing_cards', 4 },
  { 'bandage', 3 },
  { 'zip_ties', 2 },
  { 'painkillers', 1 },
  { 'flashlight', 1 },
  { 'lockpick', 1 },
}
Config.BinNothing = 50      -- searches that find nothing, out of 100
Config.BinMost = 2          -- different items in one search, at most
Config.BinMinutes = 15      -- nothing more by luck in the same place before
Config.BinSeconds = 30      -- nor for the same player, in another bin

Config.Sit = false          -- sitting down on a bench or a chair. A trial of ZexM: it does not find every seat, and the other players do not see it yet
