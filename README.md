# zex_actions

What Alt can do: on a vehicle, on a player, on the objects of the street. It needs `zexframework`, and `zex_target` to be seen: without it, nothing is shown and nothing breaks. Remove its line of `server.cfg` to take everything off.

A resource for [ZexM](https://getzexm.com) servers. Version `1.1.1`, the one that comes with ZexM 0.4.6. It is public and you can modify it: see [the license](#license). What changed: [CHANGELOG](CHANGELOG.md).

> [!WARNING]
> The ZEX resources are still in beta. Names and settings can change between two versions.

| | |
|---|---|
| Needs | a ZexM server, [`zexframework`](https://github.com/getsixm/zex) 0.9 or newer, [`zex_sql`](https://github.com/getsixm/zex), [`zex_target`](https://github.com/getsixm/zex_target) to be seen |
| Works better with | [`zex_inventory`](https://github.com/getsixm/zex_inventory) |
| Documentation | [getzexm.com/docs/zex/actions](https://getzexm.com/docs/zex/actions/) |

## Install

A server created with the ZexM launcher already has this resource. To add it to another server, or to take this version:

1. Stop the server. If it already has a folder `zex_actions`, keep a copy: your changes would be lost.
2. Put this repository in the `resources` folder of the server. The folder must be named exactly `zex_actions`: in the ZIP of GitHub, it is `zex_actions-main`, rename it.
3. In `server.cfg`, after `ensure zex_sql` and `ensure zexframework`:

```cfg
ensure zex_actions
```

4. Start the server.

## How it works

Everything is in `config.lua`: each action has its `true` or `false`, its items, its jobs and its models. The words are in the 24 languages of zexframework; change yours with `Config.Texts = { zex_actions = { search = '…' } }`.

## Vehicles

| Aim at | The choice | When |
|---|---|---|
| a door, the hood, the trunk | Open or close it | not locked |
| the vehicle | Lock, Unlock | with its key (`exports.zex_inventory:GiveVehicleKey`) |
| | Get in | a seat is free: the one of the door aimed at first |
| | Repair | always; without the kit, it says what is needed |
| | Clean | with the item |
| | Put back on its wheels | it is on its side or on its roof |

In the driver's seat, `Y` turns the engine on or off, from the version of ZexM that can (`ZexM.SetVehicleEngine`). The key is `Config.EngineKey`, the same for all the players.

Aboard a vehicle with doors, `K` lowers or raises the window next to you, for everyone (`ZexM.SetVehicleWindow`). The key is `Config.WindowKey`. It does nothing in the air, where the game uses it to fly planes.

## Players

Give, Handcuff, Remove the handcuffs, Search, Make a bill, Show your identity card. The other player is asked first: **E** accepts, no answer in 10 seconds means no (`Config.AcceptKey` is that key), and the same player cannot ask again for 15 seconds. No question if they are handcuffed, nor to search someone who is down. `Config.NoAskJobs = { 'police' }`: these jobs do not ask for handcuffs and searches.

### Helping up

**Off** at the start. With `Revive = true` in `Config.Person`, aim at a player who is down and choose **Help up**. Without `zex_target`, `zex_interact` shows the same choice and its key next to them. The gesture lasts `ReviveSeconds`; it stops if the one who helps moves, is hit, or has a weapon in hand. During this time the other one does not get up alone, nor with the key of `zex_death`.

| `config.lua` | |
|---|---|
| `ReviveSeconds = 6` | how long it takes, from 1 to 60 |
| `ReviveDistance = 2.0` | in metres, from 1 to 5 |
| `ReviveHealth = 50` | the health they get back, in % |
| `ReviveWho = 'everyone'` | or `'team'`: the same team, given by `ZexM.SetPlayerTeam`; without a team, or with an older ZexM, nobody can. Or your function, on the server: `function(helper, down) return true end` |

`ReviveWho` also counts for the items of `zex_inventory` that get someone up (`adrenaline`, `defibrillator`), even with `Revive = false`. They keep their own time and health. With `Revive = true`, the player on the ground waits for the end of the item too.

To leave them on the ground until someone comes, write `NoScreenAfter = 0` in `Config.Death` of zexframework, or `Mode = 'script'` with a death screen. When it is done, the server hears `zex_actions:playerHelpedUp` (id, helper): to count points. A complete match with two teams is in `SCRIPTS.md` of zexframework.

The server checks the death, the distance, the team and the time.

### Carrying

**Off** at the start, and a trial of ZexM: nobody has seen it in the game yet. It needs `Carry = true` in `Config.Person`, and `setr 6m_porter 1` in `config.cfg` (`setr`, not `set`: the games of the players read it too). Aim at a player: **Carry** if they are down, **Escort** if they are standing. Then **Put down** wherever you aim, or **Put in the vehicle** on a vehicle that is not locked (not someone who is down yet). Someone standing is asked first; carried, they can choose **Get down**, unless they are handcuffed. A carrier who gets handcuffed puts them down.

| `config.lua` | |
|---|---|
| `CarryDown = 'shoulder'` | how someone who is down is carried; `false`: not them |
| `CarryStanding = 'escort'` | someone standing: `'escort'`, `'shoulder'`, or `false` |
| `CarryAsk = true` | someone standing is asked first, except by `NoAskJobs` |
| `CarryJobs = {}` | only these jobs; `{}`: everyone |

ZexM does the work, for any framework: `ZexM.CarryPlayer`, `ZexM.PutDownPlayer`, `ZexM.PutCarriedPlayerInVehicle`, `ZexM.SetCarryManner`, `ZexM.GetCarriedPlayer`, `ZexM.GetPlayerCarrier`, on the server; the events `sixm:carryStarted` (carrier, player, manner) and `sixm:carryEnded` (carrier, player, reason) on both sides.

## Objects of the street

| | |
|---|---|
| Cash machines | balance, withdraw, deposit, between `money` and `bank`. One line for each sum of `BankAmounts` the player can pay, and one for everything (`BankAll`). `Config.BankPlaces`: your machines, the only ones the server accepts |
| Vending machines | `Config.Machines`: the items and their prices |
| Bins | **Search the bin** opens it in the inventory: throw (`BinThrow`) and take (`BinSearch`), each `true` or `false` |
| Benches and chairs | **off**. `Config.Sit = true`: a trial of ZexM. It does not find every seat, and the other players do not see it yet. Alt again, or a step, to stand up. The server never gives the same place to two players |

The models are names found in the files of the game (`defaults.lua`). For your own list, write `Config.BinModels = { … }` or `Config.SeatModels = { … }` in `config.lua`: it replaces the shipped one.

### With your own menu

This resource has no window. If your server has a menu, plug it in zexframework (its README, "Your own menu"): it then asks for the amounts of the cash machine and of **Make a bill**. Without a menu, everything still works: the cash machine shows its ready-made sums, and a bill asks for the amount, then the reason, in the text entry of ZexM.

### Bins

An item thrown away stays in that bin. Every player who searches it sees the item and can take it back, until `BinKeepMinutes` is over. In another instance, the same bin is another bin. A restart of the server empties all the bins: nothing is written in the database. With `BinKeepMinutes = 0`, the items are destroyed when the bin is closed.

The bin is a temporary stash of zexframework: `zex_inventory` shows it, or your own window. If another resource keeps the items, it needs `RegisterStash` and `OpenStash` (README of zexframework, "Another inventory"); without them, the bins are not offered, and the console of the server says at the start which one is missing.

The items of `BinForbidden` are never thrown, nor a bag, even empty. With `BinSearch = false`, what is thrown cannot be taken back.

#### What a search finds

`BinItems` is the list of what can be found by luck, one line per item: its name, its chance out of 100, how many at least, how many at most.

```lua
Config.BinItems = {
  { 'water', 10 },           -- one bottle
  { 'chips', 10, 1, 3 },     -- 1 to 3 packets
  { 'money', 5, 1, 10 },     -- $1 to $10
}
Config.BinNothing = 50       -- half of the searches find nothing
Config.BinMost = 2           -- two different items at most
```

- As delivered: food, drinks, paper, games, from $1 to $10 in cash, and rarely a bandage, zip ties, painkillers, a flashlight or a lockpick. No weapon. `BinItems = {}`: nothing is ever found.
- The chances under 100 in all: the rest finds nothing. Over 100: they share it, each keeps its part.
- The item is put **in the bin that opens**, and a message says what it is. With full pockets it stays there, for this player or another one. It goes straight to the player when the bin cannot take it: `BinThrow = false`, a full bin, a bag, or another inventory. If the player has no room either, the item is lost and the message says so.
- The same place gives nothing more for `BinMinutes`, the same player for `BinSeconds`.
- A name that is not an item of the server, or a wrong line, is left out: the console says which one, once.

## For your resources

All of these are on the server only: a player cannot call them. There is no export on the client.

| Server | |
|---|---|
| `exports.zex_actions:GetBinItems()` | the list of the bins now: `{ { name, chance, least, most }, … }`, a copy |
| `exports.zex_actions:SetBinItems(list)` | another list, with the lines of `Config.BinItems`. All of it, or nothing |
| `exports.zex_actions:AddBinItem(name, chance, least, most)` | adds one item; already there, it is replaced |
| `exports.zex_actions:RemoveBinItem(name)` | takes it off. `true` if it was there |
| `exports.zex_actions:AllowCuff(source, other)` | may this player handcuff the other one? `CuffJobs`, then the question to the other: call it in a thread, it waits. The handcuffs of `zex_inventory` use it |
| `exports.zex_actions:CanRevive(helper, down)` | two answers: does `ReviveWho` let them help, and is `Revive` on |
| `AddEventHandler('zex_actions:binSearch', function(source, coords) end)` | before the luck of a bin is drawn. `CancelEvent()`, before any `Wait`: nothing is found, and nothing is counted |
| `AddEventHandler('zex_actions:binFound', function(source, items, coords) end)` | they found something: `{ { name = , count = , where = 'bin' or 'player' }, … }` |
| `AddEventHandler('zex_actions:playerHelpedUp', function(source, helper) end)` | they were helped up |

`SetBinItems` and `AddBinItem` give `true`, or `false` and why: `'list'`, `'item'` (no such item), `'chance'`, `'count'`; `SetBinItems` also gives the number of the wrong line. The changes last until `zex_actions` starts again: `config.lua` is not written.

The list now:

```lua
for _, item in ipairs(exports.zex_actions:GetBinItems()) do
  print(item[1], item[2] .. ' %', item[3], item[4])
end
```

Another list, for an evening:

```lua
local ok, why, line = exports.zex_actions:SetBinItems({ { 'candy_bar', 60, 1, 4 }, { 'lucky_coin', 5 } })
if not ok then print('not changed', why, line) end
```

An item of yours, added each time `zex_actions` starts, then taken off:

```lua
local function add() exports.zex_actions:AddBinItem('my_item', 3) end   -- 3 %, one
if GetResourceState('zex_actions') == 'started' then add() end
AddEventHandler('onResourceStart', function(name) if name == 'zex_actions' then SetTimeout(1000, add) end end)

RegisterCommand('nomorebins', function() exports.zex_actions:RemoveBinItem('my_item') end, true)
```

No luck for a job, and a count of what is found. Never write `RegisterNetEvent` for these two: a player could then send them.

```lua
AddEventHandler('zex_actions:binSearch', function(source, coords)
  if exports.zexframework:GetPlayer(source).job.name == 'police' then CancelEvent() end
end)
AddEventHandler('zex_actions:binFound', function(source, items, coords)
  for _, item in ipairs(items) do print(source, item.name, item.count, item.where) end
end)
```

`zex_actions:binSearch` only stops the luck. The bin still opens, with what the players threw in it.

Handcuffs and help from a script of yours:

```lua
CreateThread(function()
  local yes, why = exports.zex_actions:AllowCuff(officer, suspect)
  if yes then exports.zexframework:SetCuffed(suspect, true) end
end)
local allowed, on = exports.zex_actions:CanRevive(helper, down)
```

## Settings

| `config.lua` | |
|---|---|
| `Vehicle` | `Doors`, `Lock`, `Enter`, `Repair`, `Clean`, `Flip`, `Engine`, `Windows`: `true` or `false` |
| `Person` | `Give`, `Cuff`, `Uncuff`, `Search`, `Bill`, `ShowId`, `Revive`, `Carry`: `true` or `false` |
| `KeyItem`, `RepairItems`, `CleanItems`, `CuffItems`, `UncuffItems`, `IdItem` | the items asked for |
| `CuffJobs`, `SearchJobs`, `BillJobs` | only these jobs; `{}`: everyone (a bill needs a job) |
| `NoAskJobs` | these jobs do not ask for handcuffs and searches |
| `Bank`, `BankAmounts`, `BankAll`, `BankModels`, `BankSeconds`, `BankPlaces` | the cash machines |
| `Vending`, `Machines` | the vending machines |
| `BinThrow`, `BinSearch` | putting in a bin, taking from it: `true` or `false`. The old `Bins = true` still turns the search on |
| `BinKeepMinutes`, `BinSlots`, `BinWeight`, `BinForbidden` | how long an item stays, how many different ones, their weight, and what is refused |
| `BinItems`, `BinNothing`, `BinMost` | what a search finds by luck, how many find nothing out of 100, how many different items at most |
| `BinMinutes`, `BinSeconds` | the wait before the same place, and the same player, can find something again |
| `BinModels` | the models of the bins |
| `Sit`, `SeatModels` | the benches and the chairs |

## Yours instead

Turn one action off here and add yours with `ZEX.AddTarget` (README of zexframework, "A place, or something to aim at"), or remove the whole resource: nothing else needs it. The bills, the handcuffs and the keys stay in ZEX and in `zex_inventory`, with their functions.

Give only shows with `zex_inventory`, or a resource that has `provide 'zex_inventory'` and the client export `Open()`.

## What is not checked in the game yet

Everything here. The doors other than the trunk, and the names of the models, have only been read in the files of the game.

## Report a problem

Open an issue with the version of ZexM, what you did and what the console says. Issues are public: never paste your `server.cfg`, a password, an IP address or the license of a player.

## License

Public and modifiable: you may use this resource and change it for your own servers. You may not redistribute or sell it, even modified. The files that your server sends to the players who join it do not count as redistribution. The whole text: [LICENSE](LICENSE). The fonts have their own license, next to them.

The framework, `zexframework` and `zex_sql`, is under another license, MIT: [github.com/getsixm/zex](https://github.com/getsixm/zex).

ZexM is not affiliated with Rockstar Games or Take-Two Interactive.
