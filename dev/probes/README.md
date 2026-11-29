# Bridge probes (send with `bash dev/bridge/br.sh dev/probes/<file> <timeout> [account]`)

Each prints one line per account (tab-separated). `B.me` is the account name.

## Health / monitoring
- `health2.lua` - team version, team/CHURN errors, running, status, pets, stations, fps, mem (spiky readout), robux blocked
- `best.lua` - best-only state: BEST, fill (best-or-Limited stack entries + running waxes / capacity), NoWax, WaxOk, AutoIndex, mode, last log lines
- `mem.lua` - REAL memory (Stats total), Lua heap, workspace parts, memory tags. Normal: 600-1000 MB, ~24k parts
- `deep.lua` - stations, held butter, stack detail
- `mstack.lua` - one account's stack: entries, capacity, Pecan Pie, income/s, storage
- `takes.lua` - what each account takes / wants (index) / Targets
- `mdbg.lua` - the main's fill / WaxOk / peers holding / mode (WaxOk race checks)
- `nr.lua` - Robux guard: blocked count + last blocked product (FinishWaxOffer = the game's own wax-finish offer: fine)
- `gate.lua` - crate gate: CR.wanted wrapped, crateOk, cash vs crate + best price

## Memory / parts (full toppings drawn again)
- `parts.lua` - workspace children by descendant count (find what is heavy)
- `plot4.lua`, `stk.lua`, `wsx.lua` - own plot / stack entry / biggest wax station breakdown
- `topconn.lua`, `culls.lua` - Topping handler connections / culler polls (all accounts should match)
- `strip3.lua` - by hand: quiet Topping listeners on every butter with full Toppings, then remove them (v36 does it every 2 min)

## Pets
- `exo.lua` - Exotic/Cosmic Huge counts per account (and how many are in teams)
- `petinv.lua` - one account's pets grouped by size/name/rarity
- `petnames.lua`, `petinfo3.lua`, `pets_new.lua` - PetInfo: display names, boosts, prices, new pets
- `petplan2.lua` - the main's econ: designated handouts, shortfalls, wanted, move/sell lists
- `petstop.lua` / `petgo.lua` - main's pet trading OFF / ON (stop FIRST if a handout looks wrong)
- `giveback.lua` - template: trade named Huges back from alts to the main (edit `want`)
- `allhuge.lua` - example of a LIVE PATCH of one CHURN function (FU.dream) without reloading CHURN

## Game update checks
- `upd.lua` - SquishyInfo count, rarities (flags unknown ones), Limited names, `*Config` free/paid butters
- `rar.lua` - top-tier butters: income, price, wax time
- `crates2.lua`, `cratelog.lua` - CrateInfo (drop weights by top stack rarity, contents) and the crate log
- `rng.lua` - PetInfo caps, crateBonus, SquishyRNG, UpdateLog
- `derby.lua`, `derby2.lua`, `derby3.lua` - guild / Derby modules, ClanRequest state (gw.derby), Derby GUI texts, guild of each account; derby3 decompiles DerbyPage
- `derbysrc.lua` - fetch a decompiled file in 3000-char chunks

## Generators (write to /tmp, then br.sh the result)
- `mk_team_reload.sh SHA [hold]` -> `/tmp/team_reload.lua` (team.lua by commit; `hold` keeps the main's pet trading off)
- `mk_churn_reboot.sh SHA` -> `/tmp/churn_reboot.lua` (full CHURN reload; avoid with nobody home)
- `mk_mod.sh ModuleName [maxchars]` -> `/tmp/mod.lua` (dump any ReplicatedStorage.Modules module)
- `mk_decompile.sh ScriptName` -> `/tmp/dec.lua` + `/tmp/decget.lua` (decompile a client script and fetch it)
