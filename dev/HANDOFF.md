# SAB Farm — project handoff

A handoff brief so a fresh chat can pick this project up with full context. Everything durable lives in two GitHub repos; this file is the map.

The person is **o_oFlame3** (Roblox userId `471277440`), running an automation farm for the Roblox game **Stack A Butter Squishy [ASMR]** (place `80959592833753`, place version ~1353 as of 2026-11-23). The script is called **CHURN** (currently v28). It has been on a Delta executor on Android; the person is moving to a **PC executor with up to 6 coordinated accounts** (see "Roadmap" at the end).

---

## 1. Repos

| repo | visibility | what's in it |
| --- | --- | --- |
| `github.com/FlamingClaw/sab-farm` | public | the live script. `SAB_Farm.lua` (compact, this is what the loader runs), `SAB_Farm_readable.lua` (same code, names + comments intact — **edit this one**), `loader.lua`, `bridge.lua`, `README.md`. Branch `main` is live; `dev` is for testing before promoting to `main`. |
| `github.com/FlamingClaw/sab-bridge` | **private** | the live debug bridge (see §3). `cmd.lua` + `out/` are the live channel. `dev/` is this handoff + all the build/test/reference tooling. |
| `github.com/FlamingClaw/sab-pass` | private | a separate alt-account pass farmer (v1.2). Not part of CHURN; leave it unless asked. |

The player loads CHURN with this one line (the `?t=` defeats GitHub's CDN cache):

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua?t=" .. tick()))()
```

---

## 2. Build & test pipeline

Everything is in `sab-bridge/dev/build/`. Requires `python3` and `texlua` (the Lua interpreter the tests run under — both are present in the standard container).

**The source of truth to edit is `sab-farm/SAB_Farm_readable.lua`.** (Historically the working file was named `SAB_Farm_v25_src.lua` — the "v25" is just a legacy filename, the content is v28. `dev/SAB_Farm_readable_v28.lua` is a snapshot.)

Full loop, in order — do **not** skip the bytecode compare or the tests before pushing:

```bash
SRC=/path/to/SAB_Farm_readable.lua          # your working copy
B=dev/build
python3 $B/luatool.py lint  $SRC                      # 1. grammar/Luau lint — must say OK
python3 $B/luatool.py min   $SRC /tmp/compact.lua      # 2. make the compact build
bash    $B/lst.sh $SRC       > /tmp/a.lst              # 3. bytecode of source
bash    $B/lst.sh /tmp/compact.lua > /tmp/b.lst        #    bytecode of compact
cmp /tmp/a.lst /tmp/b.lst && echo SAME                 #    MUST be SAME (identical bytecode)
bash    $B/runall25.sh $SRC                            # 4. full test suite — expect "TOTAL: 804 passed, 0 failed" (+ "TEAM TOTAL: 155 passed")
```

- The test runner takes the source path as `$1` (or env `SAB_SCRIPT`). `tests25.lua` + `mock25.lua` must sit together (they do in `dev/build/`).
- **Hard constraint:** main-chunk locals must stay **≤ 180** (Luau limit is 200; `luatool.py lint` prints the count as "most locals"). If you add top-level locals and blow past it, fold things into tables.
- `luatool.py min` renames locals + strips comments; the bytecode compare proves the compact build is behaviorally identical to the readable one.

**Deploy:** copy compact → `sab-farm/SAB_Farm.lua`, source → `sab-farm/SAB_Farm_readable.lua`, commit, push to **`dev`** first, load it live on the phone via the bridge (§3) and verify, then fast-forward `main`. Commit style: short lowercase summary of what changed.

---

## 3. The live bridge (testing on the real game)

The bridge lets you run arbitrary Luau in the person's actual game session and read the result back, through the private `sab-bridge` repo. Scripts are in `dev/bridge/` (and live at `/home/claude/bridge/` in the old session).

- **`br.sh <file.lua> [timeout]`** — pushes your Lua as `cmd.lua`; the in-game bridge runs it and posts output; the script polls `out/<id>.txt` and prints it. Your Lua gets a global `B` with `B.post(name, text)` (writes `out/<id>_<name>.txt`) and `B.ser`. Example body:
  ```lua
  local B = ...
  local SAB = getgenv().SAB            -- the running CHURN instance: SAB.CFG, SAB.PF, SAB.FU, SAB.PX, SAB.IX, SAB.TM, SAB.S, SAB.logAll ...
  print("running", SAB.S.alive, SAB.S.running, "fps", SAB.PF.fps)
  ```
- **Bridge v3 (multi-account, Nov 25):** every account runs the same `bridge.lua`; a command's second line `--to:all` / `--to:name1,name2` picks who runs it. Results land in `out/<id>/<PlayerName>.txt` (posts: `out/<id>/<PlayerName>.<name>.txt`). **v4:** a command for several accounts comes back as ONE `out/<id>/ALL.txt` (posts `ALL.<name>.txt`), gathered through the shared executor workspace - GitHub limits how many files a token may create per hour, connects in `out/hello/<PlayerName>.txt`. `br.sh <file> [timeout] [to]` sends and prints every account's answer; `who.sh` lists connected accounts. Inside a command, `B.me` is the account's name.
- **`get.sh out/<file>`** — read any file from the repo (e.g. `out/hello.txt` shows the connected player + jobId).
- **`ping.sh [timeout]`** — re-pings until the game answers (use after a rejoin).
- **`watch.sh <monId> <max>`** — polls an in-game monitor in the background.
- `br.sh` expects a local clone of `sab-bridge` at the path `D=` at the top of the script (it was `/home/claude/sab-bridge`) and writes results under `/home/claude/bridge/out`. In a new container, clone `sab-bridge` and adjust `D=` / the out path, or just re-create these two dirs.

### SECURITY — non-negotiable
- The GitHub token that authorises the in-game bridge lives **only on the phone**, in Delta's `SAB_bridge_token.txt`. **Never read, print, echo, or commit it.** The `dev/bridge/*` scripts contain no secret (they auth through ambient `git`/`gh`).
- `sab-bridge` is private; keep it private.
- Never commit the person's email or any credential.

---

## 4. What the script does (architecture)

CHURN is one big Luau file. Major subsystems (all hang off the `SAB` global as tables):

- **`CFG`** — the whole config: toggles + targets. Saved/loaded as named configs on the phone; one is the autoloader. Serialised as lines (`N|key|num`, `B|key|…`, `P|pet|flags`, etc.).
- **`IX`** (index / auto-roll rules) — AUTO INDEX (wax each missing butter once; waxing = indexed, so no rebuy; ignores Limited + the 4 Commons), BEST BUTTER (0–4; 4 = UPGRADES), BEST CRATE. Builds the game's Auto Roll rule string and syncs it via `AutoRollAction:FireServer("Rules", …)`.
- **`SH`** — admin-abuse butter **shower**: steps onto falling pieces (wanted ones first).
- **`CF`** — **campfire** (weather events): walks to the fire so its logs stream in, sits on a free `LogSeat` (the game's SitService; a taken log has attribute `Occupant` = UserId; the seat physically holds you, so while seated the farm holds walking jobs and the crate clock stops).
- **`PF`** — **performance** (the big one; see §6): NO ANIMATIONS, LITE MODE, hide bases, FPS cap, memory watchdog + rejoin, dropping other players' stacks from memory.
- **`FU`** — **fusing, Huges, team building, "the plan"** (see §5).
- **`PX`** — pets: auto-adopt from the pen, auto-wish (stacked to the game's max 5), the per-pet BUY/ANY/WISH/AUTO-KEEP buttons.
- **`TM`** — teams: wears the right saved team per moment (GLAZE before a wax finishes, WAX while placing, FULL when all stations busy, NORMAL otherwise); AUTO BUILD re-derives the saved teams.
- **`CRATE`** — opens ticked crates with no window; never-stall logic (wait-for-landing, 45s self-retry, 10-min discard).
- **Quests** — claims finished event/day quests; for "pull the lever N times" quests it pauses Auto Roll and pulls itself.
- **`U`** — the CHURN UI kit (dark + gold). Nine tabs down a rail: 🏠 Home, 🌾 Farm, 🧈 Butters, 📦 Crates, 🐾 Pets, 👥 Teams, 🤝 Server, ⚡ Admin, ⚙ Settings. Main-loop dispatcher is `step()` → `decide()`.

### Standing rules (don't regress these)
- React to the **Auto Roll** gamepass only. **Never** pull the lever or roll, except the lever-quest flow above.
- **Never** buy the Limited squishy; never spend Robux; buy only wanted butters.
- Don't do irreversible purchases (spend cash, redeem codes) **without explicit user authorization** in that session. (The person authorised the big buy/max-out earlier; treat each new session fresh.)

---

## 5. Pets, fusing & "the plan"  (most recent big feature, v28)

Game rules, read live from `ReplicatedStorage.Modules.PetInfo`:
- **Variants:** Big = ×1.5 boost (counted boosts at least +1), Huge = ×1.75 (at least +2, and one more than a Big).
- **`fuseNeed`:** copies per fuse = **3** with the Fuse Pass (the person HAS this) / Fuse Pass 4, **5** with Fuse Pass 5, else **7**. Same count of Bigs → one Huge (recipe "Ladder"). All via `PetRequest("fuse", { ids = {...} })`.
- **`HugeCaps`:** wearing a Huge raises the cap of its boost kind (income .5→.6, luck 3→4, Eagle newFind ×3→×3.5, rollSpeed .4→.5, glaze .25→.3, glazeUp .5→.6, headStart .4→.5, waxSpeed .25→.3, longWax .3→.4, cashGift 9→11/min, waxStir 30→36/min). A Star Whale (Cosmic) can go 10% past the rollSpeed cap.

**`FU.dream()`** computes the best team per role (farm/full/glaze/wax) assuming you own every pet in every size — this is "the plan" shown on the Pets tab. Buying + wishing continue for a pet until you own what the plan needs (Big = `fuseNeed` copies, Huge = `fuseNeed²`), plus one fuse's slack. **`FU.noLoss`** guarantees a fuse only happens when every role's best wearable team is at least as good afterward — so fusing never temporarily weakens a team (the person cares about this a lot). Spare copies fuse first; a fuse that pulls a worn pet waits for a quiet moment. Per-pet button is **AUTO** (fuse per the plan) / **KEEP** (never fuse).

The offline optimizer in `dev/petopt/` (`model.py`, `huge_value.py`, `dream.py`) mirrors the in-game scoring — handy for reasoning about teams without the bridge.

Account facts: 24 wax stations, 4 floors, stack 150. Passes owned: VIP, Auto Roll, Fast Wax, **Fuse Pass (3/fuse)**, 210-pet bag, all 6 pet equip slots. Best butter = **Sushi** (Dotonbori rarity); best crate = **Dotonbori Crate**. The autoload config is named **"dotonbori sushi"**.

---

## 6. Performance work (why LITE/NO-ANIMATIONS do what they do)

The person's phone was crashing (memory ~1 GB → Roblox streams whole bases in/out → app killed). The fixes, all reversible on toggle-off/KILL:
- **NO ANIMATIONS** (`PF.calm`): disables the game's per-frame visual loops, AND patches `PetHandler.Walker` so pets jump to their destination instead of walking (otherwise every adopted pet in the server freezes at the pen forever).
- **LITE MODE** (`PF.extras`): no roll reel (the game cloned 20–30 whole butters per roll), no fireworks/confetti (each shook the camera), freezes the topping culler (stacks drawn plain), fairy lights + leaderboards out, other bases stop building toppings as you walk up.
- **Memory:** other players' stacks dropped from this phone while bases are hidden (~43k parts on a full server); rejoin this same server above **1250 MB** (immediately above 1500); helps pause while memory > 900 MB.
- FPS capped at 30 to keep the phone cool. These are saved in the autoload config.

---

## 7. How to pick up (first moves in a new chat)

1. Attach/clone both repos: `sab-farm` and `sab-bridge`. Read this file.
2. Sanity-check the toolchain: run the test suite against `sab-farm/SAB_Farm_readable.lua` → expect **746 passed, 0 failed**.
3. To test live, set up the bridge (§3) and confirm the game answers (`get.sh out/hello.txt` after the person loads the bridge, or `ping.sh`). Ask the person to connect the live dumper first — it's only on when they say so.
4. Make changes on `SAB_Farm_readable.lua`, run the full pipeline (§2), push to `dev`, verify live, then `main`.

---

## 8. The multi-account PC setup (built Nov 25-26, LIVE on the `dev` branch)

**Where it runs:** 6 Roblox windows on one Windows PC, executor **Real 3.2.2** (identity 8, every function CHURN needs), one **private server**. Accounts: **o_oFlame3 = MAIN** (all passes, Fuse Pass, Auto Roll, 24 stations, stack 150 all Sushi, in a guild with real players), alts **FlamedYou2, Lightning_God121, PINKYSAYSG, Trashgame6o9o, trashgame6o9** (no passes). All six are friends with each other (+25% friend boost each). The phone (Delta) is no longer used.

**One line per account** (or in Real's autoexec folder): `loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/altboot.lua?t=" .. tick()))()`
`altboot.lua` looks up the newest `dev` commit (GitHub's raw branch links go stale for minutes) and loads, by commit: `bridge.lua`, `SAB_Farm.lua` (CHURN), then `team.lua`. It sets every CFG per role, turns all performance savers on, saves the account's config as `acct_<Name>` and sets it to autoload (autoload is now PER ACCOUNT: `SAB/autoload_<Name>.txt`; the six windows share one executor workspace).

**Things that are true on this setup (learned the hard way):**
- Scripts cannot teleport into a private server ("Can't join private instance through specific joins"): CHURN's rejoins are OFF and `S.rejoining = true` so its memory watchdog never falls back to a PUBLIC server. A dropped account has to be rejoined by hand.
- A held ProximityPrompt does not register in a background PC window: quest lever pulls use `fireproximityprompt` first (`quest_pull_nohold`).
- A buy the server refuses for money opens a Robux "Get Squishy" prompt: CHURN never presses Buy below the price (wallet = `MoneyValue`; unreadable price = short) - `buy_short_never`, `buy_price_unreadable`. The ROBUX GUARD (in CHURN, installed after the crate hook, removed by KILL) drops every MarketplaceService `Prompt*` call and the remotes `Prompt*`/`FinishWaxOffer`, closes server-opened prompts and keeps `CoreGui.PurchasePromptApp` hidden (re-checked every 5 s) - `robux_guard`, `robux_guard_kill`.
- Limited butters belong to `CFG.MainAccount` (o_oFlame3): anywhere else one in hand is held, never waxed or sold (`limited_alt`), on the main always kept and waxed (`limited_main`). `CFG.NoWax` = hold what it buys, never wax here (the main) (`nowax`).
- The whole pet side (plan, buying, fusing, building, switching) keys off `TeamNormal/Full/Glaze/Wax` = farm/full/glaze/wax; per-pet adopt/wish ticks live in `CFG.Pets`. The pen marks each spawn per player (`A_<userId>`): every account can adopt every spawn.
- GitHub limits how many files a token creates per hour: bridge v4 sends one combined `ALL_<collector>.txt` per PC for multi-account commands (parts meet in `SAB/bridge/<id>/`). `br.sh <file> [timeout] [to]`, `who.sh`.
- Luau's 200-locals-per-function limit is the language's, not the executor's: new CHURN code lives in tables / inner functions (main chunk 176, cap 180 in the lint).

**team.lua (v16, now v22 - see Guild below) - every account, through the shared executor workspace `SAB/team/<Name>.txt`** (status every 4-6 s: stations/free, holding, cash, pass, guild, index wants, upgrades done, pets, plan, trading):
- MAIN = feeder: sits at the campfire; stands up when an alt can use a butter, buys the Sushi / Dotonbori / Picnic butter off its pad (Auto Roll stops on Sushi only while some alt has a free station), walks it over and uses the game's Give prompt. Routing: Sushi -> the alt with most free stations (waxed); other good butters -> an alt missing it in its index (waxed) else the poorest alt still buying upgrades (it SELLS it - the user's money trick). The game has a gift cooldown: a refused gift waits 12 s and tries another alt. NoWax on, except while a pass or guild quest asks for waxing, or for a Limited.
- ALTS: keep/wax what they pull only while a pass quest needs it (else sell, so pulls go on), Sushi always waxed, holding a non-Sushi with no free station for 60 s -> sold; campfire only after the day's quests; a Limited in hand freezes CHURN at once and is walked to the main. An alt that has bought every upgrade becomes a giver too (pulls its own lever, gives to poorer alts) = more gift cooldowns at once.
- Every account: claims pass rank rewards (`claimAll`), buys the next wax station / floor / stack pack with cash, claims the daily reward and offline earnings.
- Pets: adopt+wish ticks for its own plan and the main's plan; trades (`TradeRequest` invite/answer/add/ready/cancel, `TradeEvent` invite/state/closed; state has mine/theirs/myReady/theirReady/revision/lockedUntil/partnerId): alts send pets outside their teams that the main's plan uses to the main (Fuse Pass: 3 copies vs 7), the main sends Huges/Bigs beyond its plan (3 a trade) to the alt with the weakest pets. A receiver accepts only from these accounts and readies only while offering nothing.
- The ALTS tab (rail button 10, drawn by team.lua through `SAB.U`): this account, every account's stations / holding / pass pace, the Sushi feeder switch, the team log.

**Pecan Pie (Nov 26):** rank 20's free reward is a butter (`ThanksgivingConfig.ranks[20].free = { kind = "butter", butter = "PecanPieButter" }`, claims until `claimEndsAt` = Dec 1 08:00 UTC). It lands in the claiming account's HAND (the user's word; on the main CHURN waxed it into the stack at once, which first looked like "straight into the stack"). THE USER'S TOP RULE: every Limited goes to o_oFlame3 and is waxed/stacked there only - never waxed, sold, given elsewhere, or let AUTO INDEX/BEST touch it on an alt. How (team v24 + CHURN):
- CHURN: `IX.isLimited` = catalogue rarity "Limited" OR `IX.limNames` (pecanpie, turkey by heart + every `*Config` module's `freeButter`/`paidButter`: live it also finds Halloween's blackkitten, witchypumpkin). Off the main, `isTarget` is false for one, `decide` holds it ("Limited butters go to ..."), `doPlace`/`doSell`/the manual WAX and SELL buttons refuse it (`limited_alt`, `limited_alt_every_mode`, `limited_alt_by_name`, `limited_alt_event_config` - the old code WAXED a Pecan Pie on an alt when the catalogue did not mark it).
- team: an alt never `claimAll`s; ranks one by one, rank 20 through `T.claimPecan` only with the main here (fresh status), its hands empty, nobody else bringing one and this alt's hands empty; CHURN paused before the claim; the butter goes to the main and nobody else (`limitedToMain`: waits for the main / its free hands, retries for ever, CHURN paused the whole time; the loop does nothing else while one is in hand). The main empties its hands for it (good butter to an alt, sold after a minute if none can take it; junk sold), pauses its farm with empty hands, then waxes it. Pet trades wait meanwhile. teamtests `pecan_*`, `limited_*`, `main_keeps_hands_free`, `main_empties_hands_for_limited`.
- **altboot does not reload CHURN when one is running** (`if not G.SAB`). To deploy a new CHURN: load `SAB_Farm.lua` at the commit first (it kills the old one), then `altboot.lua` (work/reboot8.lua pattern).
**Guild (team v21-22, Nov 26).** Read from ClanHandler (+ its child modules Data/Tasks/Shop/Bank/Cards/HelpNote) and `ReplicatedStorage.Modules.ClanConfig`:
- `ClanRequest:InvokeServer("state")` answers **`{ ok, data = {...} }`** - CHURN's quest code read `st.tasks` (Nov 19 shape) and so never saw a guild lever quest; fixed (`quest_pull` fails on the old code with the real shape). `data`: `inClan`, `clan` {name, tag, level, id, perks, myRole}, `points` (this player's guild points), `tasks` {list, done, bonus, resetsAt}, `shop` {daily, list}, `invites`, `help` (a live guild help call), `goal`, `weekly`, `bank`, `votes`, `hall`.
- 6 quests a day, counted by the server (no claim). Kinds: minutes, together (with a guildmate in the server), help, stack, rare ("Stack a <rarity> butter or rarer" - the rarity is in `desc`), pull, buy, give ("Hold a butter and Give it..." / "Give someone a <rarity> butter or rarer"), giveTo ("Give butters to 3 different players"). Rarity order: Common < Rare < Epic < Legendary < Mythic < Celestial < Divine < Dream < Sugar Rush < Picnic < Dotonbori.
- Other actions (client `Data.request`): buy (shop, POINTS only), bankDonate, bankBuy/bankPin (leaders), thank/thankAll (helpers), respond(id, bool) (invite), join/joinFriend/cozy (JOIN a guild - never called), callHelp (answer a guildmate's call from anywhere), callJoin (TELEPORTS to their server - never), callSend, hallVisit, vote... **Robux:** `refresh` (re-roll quests, product 3721915434) and `create(cfg, "robux")` - CHURN's Robux guard drops both (`robux_guard_guild`). The free-finish shop item needs `FinishWaxOffer("Free")`, which the guard blocks: not bought.
- team.lua: membership found by itself every 60 s (status `guild=`, `gname=`, `gpts=`, `gid=`, `graw=`); alts in a guild answer guildmates' calls (HelpGuild; the main keeps the user's own setting: off); give/giveTo quests = a butter that comes in is passed straight on (the attribute signal holds CHURN) to one of ours not given to since the reset (good butters only to an alt with a free station, junk to the poorest) - butters kept for pass quests stay; after 5 min with nothing to pass, or for a buy quest, the alt buys its pad's butter (2x the price in cash) or rolls; the main rotates its gifts over alts not given to while its giveTo is open and stays off the campfire for a lever quest; in the last 3 h before the reset an open stack/rare quest makes an alt wax everything; an alt spends points on Speedy Wax (3+ waxes) and Guild XP above 300 (the main's points are left alone); an invite from the main's guild (`gid` from the main's status) is accepted, nothing else; HelpNoteGui's Thank button and one-button guild cards are pressed, choice cards (invites, "join a guild") are left alone.
- **Offline tests for team.lua: `dev/build/teamtests.lua`** (its own stand-in; `texlua teamtests.lua [test]`, run at the end of `runall25.sh`; 98 checks: guild, gives, shop, invites, pop-ups, pet trade order, Pecan Pie claim and delivery).
- `br.sh` hard-resets its clone on every send: it now keeps its own (`/home/claude/sab-bridge-chan`). Before that it was the working copy, and uncommitted dev/ edits were lost once.

**The team's pets as one store (team v25-26, Nov 26 - the user's rule):** of the pets below Exotic the team keeps only what the accounts' plans (best teams of Huges) need; the rest is SOLD (`PetRequest("sellMany", { ids })`, 10% of the price back; `"sell", id` for one). Exotic and Cosmic (PetInfo.Rarities: Common, Rare, Epic, Legendary, Mythic, Exotic, Cosmic) are never sold: every account adopts and wishes them for good (`CFG.Pets[n].s` = stock, honoured by CHURN's `FU.wantMore`), spares go to the main, which fuses them on (Huge stock) and hands Huges to plan shortfalls. The main works it all out every 90 s and after every fuse/sale/trade (`econCompute`, written to `SAB/team/econ.txt`: wanted / short / sell_<Name> / move_<Name>): shortfall = plan Huges/Bigs missing per account; spare = not in a saved team/worn/named, beyond its own plan, not in a best team its own pets make now (FU.best with ITS slots: alts 3, main 6); reserved = the main's spare first, as material for the shortfalls (copies: Big 3, Huge 9 with the Fuse Pass); useful = a spare that betters another account's team goes there; the rest sold, each account selling its own and checking every id again first. Lower pets are adopted only while the shortfalls need more than is spare. First run (Nov 26): 100 pets sold (main 112 -> 35: 51 Huge Kangaroos, 15 Big Goats...; alts their extra Huge Goats/Capybaras, Kangaroos, Big Bobas after each got a Huge Boba, a Big Polar Bear). Dry run: `getgenv().SAB_TEAM_SELL_OFF = true` before loading team.lua. teamtests `econ_*`, `sell_*`, `fuse_high_stock_not_low`, `designate_shortfall_huge`, `trade_sends_move_list`, `pet_ticks_follow_wanted`.

**Sushi focus (team v27-28, Nov 26):** every Dotonbori butter waxes 6.25 h (22,500 s base; Picnic 5.3 h) and a Sushi (income 1.56e16) earns 2x Ramen, 4x Soup Dumpling, 8x Lychee, 16x Starfruit, 50x Apple Pie, 800x Cantaloupe: stations are what limits an alt's stack, so an alt waxes Sushi always, a butter >= 1/4 of a Sushi only with > 3 stations free (T.RES_HI), >= 1/16 only with > 8 free (T.RES_LO), never Picnic (index once / quests aside); CHURN's UPGRADES (Best 4) is off on alts (with a stack not full it took everything). Alts publish `takes=` (and `want=` = every butter missing in their index); the main keeps / brings only those, always keeps a Sushi and holds it for the next free station (never sold). Alts roll their own lever while > 3 stations are free, never over a butter they want. Measured: the main rolls ~1,900/h for ~4 Sushi/h; 5 alts x 24 stations / 6.25 h = ~19 waxes/h. Helps: a wax in your server takes 10% per help and the game caps at 30%: 3 helps per wax is the maximum (checked Nov 26: every one of 121 waxes on the 6 bases at the cap). The roll-away question (RollConfirmGui) follows the player's RollConfirmMode setting (Off / NewBest default / Top10 / Upgrade; answer remote RollConfirmAnswer). Money tiers (MoneyMultTiers x2..x100) are Robux products only. **Main self-farm (team v29 + CHURN `CFG.WaxOk`):** while no alt has a free station the main waxes Sushi itself (`WaxOk = { sushi = true }` lets it past NoWax), stays off the campfire while it has stations free, and CHURN's own team switching runs as on one account (farm to roll, wax to place, full when busy, glaze before a finish). Its stack is 150 Sushi (91 plain, 37 Golden, 19 Choco, 2 Brulee + Pecan Pie, which earns 0.95x its best so it is never the lowest): a plain finish replaces a plain one (the old one goes to the stack's storage - 177 Sushi there), a glazed one is an upgrade. Tests `nowax_waxok`, `main_waxes_sushi_when_alts_full`, `main_farms_itself_when_alts_full`.

**Still open:** Phase 2 pets: Huges of every Exotic and Cosmic (needs a "stock Huges" mode beside the plan; partly there: a pet no alt plans goes on to Huges on the main, and alts send the main their spare off-plan Bigs/Huges). (Released: `main` = `dev` = CHURN v29 at 737d81a, Nov 26, with the user's OK; main had been ahead only in its README, merged with `-s ours` and the README carried over. Keep developing on `dev`, test live, then fast-forward `main`.)

## 9. Roadmap (older notes)


The person is switching to a **PC executor** to run **6 accounts in one server**, coordinated. Goals they stated:
- Each alt rolls butters and **trades/gives them to the main** to fill its base; alts also buy pets and funnel to the main (which has all passes) to fuse into Huges, then redistribute so every account ends up with the best teams.
- Heavy **help-wax / quest** sharing across the 6.
- Possibly a **"team" tab** where accounts running CHURN discover each other and link up (coordination likely over a shared channel, same pattern as the bridge).

Confirmed by the person (no need to re-test): **giving pets via in-game trading is fully supported**, and **giving butters works by walking up to the player** — the only open part is finding the exact remotes/flow for each, which should be done live with the bridge on the PC executor.

Honest risks to keep on the table: coordinated multi-account alting + funnelling to a main is the pattern Roblox's anti-alt detection targets, and the main is the account carrying all the paid passes (single point of failure). Verify what trading actually supports before building around it.

(Separately, the person asked about cleanly removing a PC executor afterward — that's a different project with its own handoff, `PC_CLEANUP_HANDOFF.md`.)

## Nov 28 update (Admin Abuse) - team v31 (dev 29a70b3)
- The game renamed Dotonbori to **Night Market** (Sushi - shown as "Onigiri Butter" - Ramen, Soup Dumpling, Lychee, Starfruit; wax 23,400 s) and added **Bakery** above it (wax 27,000 s): Strawberry Croissant 4.88e16/s (3x Sushi, $4.9e20), Cupcake 9.8e16, Brownie 1.95e17, Pizza 3.9e17, Blueberry Pie 7.8e17 (50x Sushi, $7.8e21).
- team v31: GOOD_RAR and RANKS know both; `T.TOP` = Sushi plus every butter earning at least a Sushi (all Bakery) - handled everywhere the old code said "sushi" (always taken by alts, never sold, held for a station, given first, main `WaxOk`). The rest is still weighed against a Sushi (RES_HI / RES_LO).
- New Limiteds in SquishyInfo: Keyboard, PopIt (plus Black Kitten / Witchy Pumpkin from HalloweenConfig) - caught by rarity == "Limited" in both CHURN and team.
- The bridge went silent 12:33-21:13 local (old bridge, 401 most likely); the accounts came back in a new server (job 3642ece3).

## BEST ONLY - team v32 (dev 16effc3, Nov 28, the user's rule)
- "Only the best butter is rolled, waxed, given, on all accounts, unless it's for the index - even for quests." `T.BEST` = the highest-income non-Limited butter (Blueberry Pie 7.8e17/s). GOOD = TOP = { BEST }. Every account keeps / waxes / passes on only it; CHURN's AUTO INDEX does each missing butter once (the main's too now, while it has a free station); Limiteds as before. Pass / guild quests no longer make anyone wax everything (they complete with Blueberry Pies), guild gives pass on only the best one, guild buys buy only it, no junk-for-cash gifts (cascade off, no "poorest alt" route).
- Order (the user): **o_oFlame3 > FlamedYou2 > the rest** (`T.PRIO`, override `getgenv().SAB_TEAM_PRIO`). The main waxes a Blueberry Pie itself while its stack has fewer than capacity (150) best-or-Limited entries counting its running waxes (`T.bestFill`, EditStack "State" every 60 s; Pecan Pie earns 0.95x the best, so it counts); with its stations busy it goes to FlamedYou2 first, then the alt with most free; once the stack is full of them, alts first, the main only when nobody has room (glaze upgrades). Never sold.
- `getgenv().SAB_TEAM_BESTONLY = false` before team.lua = the v31 rules (teamtests run the old tests that way; `best_only_*` with it on).
- Crates (CrateInfo, Nov 28): one lands every 120 s (minGapSeconds - crate-chance pets add nothing, the rate is already at its floor), picked by the stack's TOP rarity: Bakery -> Bake Shop Crate 70% (9 pulls: Croissant 50 / Cupcake 25 / Brownie 12 / Pizza 8 / Blueberry Pie 5 %, $2.44e20) / Night Market 30%. Lever rolls (SquishyRNG) give Bakery at weight 0.0156 of ~101: crates are where Blueberry Pies come from (~0.45 a Bake Shop crate, ~9/h). An account needs one Bakery butter IN ITS STACK for Bake Shop crates (the index does it).
- Open question: does luck (Kitsune, Goldfish, Eagle newFind) apply to crate pulls? The main wears its FULL team (no luck) while every station is busy. Measure Blueberry Pies per Bake Shop crate (0.45 expected without luck).
- New pets (PetInfo): all boost kinds are in FU.score except `dig` (Groundhog, shown as "Crab": a random 2-min Lucky Pulls / Speedy Wax / Golden Touch every 10 min) - weak, left out. Moon Rabbit = a weaker Goldfish, Bat/Turtle/Pufferfish offline only, Cow/Golden Retriever crates (no use, above).

## Nov 29 (team v33-v35)
- v33 crate gate: `CR.wanted` wrapped (CHURN's `SAB.CR`), a crate opens only with cash >= crate price (CrateInfo) + the best butter's price; put back on stop. Alts had spent everything on Bake Shop crates and could not buy the Blueberry Pie that rolled ("cash short": the pie waits on the pad while the cash comes in).
- v34: the main's `bestFill` (EditStack server call, yields) is read before WaxOk is touched (it was nil for that moment); team notes trim `SAB.logAll` to 150.
- v35 LITE guard (`T.topsGuard`, every 2 min): FlamedYou2's own 150 stack butters had their `Toppings` models (358 parts each, 40.5k parts, memory at the cap) though the culler hook was in place on every account (same 3 polls / 1 retarget, floor -1000). Destroying them alone: the game rebuilds at once. Its LocalToppingsHandler listeners on the own stack (ss.ChildAdded, entry ChildAdded/Removed) are disabled into `PF.quiet` first. Cause not found.
- 13:38 UTC: the main's fill reached 150/150 (stack 135 Blueberry Pie + Pecan Pie + 14 index ones, 14 Blueberry Pies still waxing; income 6.7e21/s vs 1.73e20 on Sushi); WaxOk switched off, pies go to FlamedYou2 first.
- Server moved on its own ~10:34 UTC (job 198d901e); all 6 came back by themselves (autoexec altboot). No game update (69 butters).

## Nov 29: pets (team v37-v38) and the Guild Derby
- v37/v38 the main's pet storage: `T.MAINSTOCK` (15 Huge Unicorn, 10 Huge Parrot "Rainbow Parrot"), `T.MAINALL` (Star Whale: all to the main, none out), `T.MAINKEEP` (the Exotic Huges it had at 12:29: Eagle 17, Elephant 26, Goldfish 20, Snail 25, Triceratops 22 - the user: keep those as is) all join `mainGoal()`; only Exotic Huges past those go out, FlamedYou2 first (prio), then the others, each alt keeping 5 free; an alt's Exotic Huge stays there. v37 ran for a minute without MAINKEEP and handed 30 out - all 30 were traded back (work/giveback.lua).
- Guild Derby (GuildWeekly.derby; ClanRequest "state" -> data.gw; client ClanHandler.DerbyPage, decompiled in dev/notes): starts `gw.startsAt` 1796450400 (Sat Dec 5 06:00 UTC). Weekly race of heats of 8 guilds per league (Cookie, Cupcake, Pudding, Honey, Golden); top 2 up, bottom 2 down (only with 5+ in the heat). Points per play: pull 1, stack 3, rare 4, help 6, giveTo 6; each account's share capped at 1200/week (`memberCap`). Flags for everyone who raced at per-member x members (150/400/800 -> 3000/8000/16000 for 20 members): income 600 + 50 pts / income 1200 + 2x potion 15 min + 100 pts / income 1800 + 1 luck roll + 150 pts. Places 1-3: income 3600 / 2700 / 1800, luck rolls 2 / 1 / 0, guild points 200 / 150 / 100. TALK (main leader, 20/25) is in Cookie; FlamedYou2 is a member, the other 4 alts are in no guild.
- Nov 29 CHURN v31 (dev e32258d): STOP 3D shows black - `PF.blackOn` adds ScreenGui "SABBlack" (DisplayOrder 998, under CHURN's 999; in PF.MINE so HIDE HUD keeps it; removed on KILL); `CFG.RenderBlack = false` = Roblox's white. Live on all 6 via dev/probes/black.lua. CHURN v30 (82c6ec4) `CFG.DreamAllHuge` live via allhuge.lua. Both load for real at the next rejoin (dev).
- Nov 29 team v39 (dev f0f8671): GUILD SHOP choice per account - `T.shopChoice()` = SAB/team/shop_<Name>.txt (words, "none") > getgenv().SAB_TEAM_SHOP[name or role] > `T.SHOP_DEFAULT` {alt = {"xp"}, main = {}}; words match an item's id / kind / perk ("party" for party perks); XP gifts bought best XP-per-point first (xp1000 1000/600, xp300 300/200, daily XP), no reserve. The main buys nothing (the user spends its points). CHURN v32: SABBlack DisplayOrder -1000 (the game's UI over it; its lowest is -1). All 6 alts showed in a guild at 14:28.
- Nov 29 15:00 CHURN v33 (dev b611601) `CFG.HugeFirst`: in FU.bestKinds (real teams, not the thrifty plan) +3e-7 per size step (Huge 2, Big 1) beats the 1e-7 keep tie-break; FU.plan rebuilds when the new team's size sum is bigger at an equal score (capped boosts: 2 Huge Capybara = Huge + Big). Live via dev/probes/hugefirst.lua (+ rebuild): every team on all 6 is Huge only. team v40 `T.EXOTIC_FLOW = "main"` (the user's flip): every spare Exotic / Star Whale of any size moves to the main and stays (designate hands none out); a full main takes none in ("alts" = the 12:13 rule). The main then had Eagle 17, Elephant 26, Goldfish 20, Snail 27, Star Whale 6, Triceratops 21 Huge; alts only their team ones.
- Nov 29 15:10 team v41 (dev e4e3c13): `T.MAIN_CAP` 200 - `mainRoomOf(d)` = (200 - whales) - non-whales; econCompute moves an alt's Exotic Huge to the main only while that room > 0 (copies / Bigs / whales always); designate hands the main's spare Exotic Huges out (FlamedYou2 first, then others, 5 kept free) only for the overflow past it. Whales (MAINALL) never leave and may fill 200..234. MAINKEEP only applies in the "alts" flow. At load: main 150 pets, 8 whales, room 50.

## Nov 29 15:35 - team v42: no glaze farming on alts (sab-farm dev 4e85c39, live on all 6)
User: "do not try to farm glaze on any alts ... get all alts all blueberry butters and then farm glaze on
main account only"; "if the alts have all stations full and will reach 150 after the stations are done,
then the main should also farm"; full alts keep rolling, a BP nobody can take "can just sit on the alt's pad".
(PremiumCurry = FlamedYou2's display name: the main's BP gifts all went to FlamedYou2, already past 150.)
- Status line: fill= (best in stack + waxing, from bestFill, every 60 s, re-read when a BP leaves the hands), fcap=.
- needsBest(s) = fill < fcap (no fill = short). pickAlt(BEST) and guildTo only to alts short of them.
- Alt full (T.full): NoWax, WaxOk = index needs only (never BEST), Targets[BEST] kept, takes without BEST.
  bestPass (alt loop, before guildTick): held BP -> bestTaker (needy alt w/ free station by prio; else, no
  needy alt at all, the main with a free station); pad BP with no taker -> padHold (S.lastBuyAt = tick+20:
  CHURN "cooldown after last buy"); pad BP + taker + 0 own free stations -> bought by hand (cash >= price).
  selfRoll runs on a full alt even with every station busy.
- Main: W[BEST] only if mainFirst or not (sushiRoom or altsNeed); holds the BP while an alt is short of
  them (no timeout), mode "holding the ... for an alt still short of them".
- feed.wait after a good give 20 s in best only (stack count re-read before the next one).
- Live at 15:33: every alt 24/24 stations busy; fills FlamedYou2 174, LG 94, PINKY 110, Trashgame6o9o 105,
  trashgame6o9 104, main 157. Main holding a BP (17 own stations idle) until an alt station frees.
- teamtests 247/247 (fill_* tests).

## Nov 29 15:42 - team v43: main glaze-farms while the alts are busy (sab-farm dev 7aa7d1b, live)
User: "when all alts are busy then main glaze-farms in the meantime" / "choose whats the most effective".
- pickAlt(BEST): alt short of them with a free station (prio) -> else one short of them with EMPTY HANDS
  holds it for its next free station (24 stations x 7.5 h = one frees every ~19 min per alt), skipping
  claimwait=true (a rank 20 Pecan claim waiting for empty hands; status field, 90 s) -> else nobody.
- Main: W[BEST] = mainFirst or not sushiRoom again (the v42 hold is gone): with every short alt holding
  one, the main waxes the rest itself. bestTaker (full alts' rolls): same pickAlt, else the main with a
  free station, else left on the pad.
- Live 15:41: main gave a BP into LG's hands and is rolling again (17 free stations); FlamedYou2 171/150
  with 3 stations free, not re-waxing BP. teamtests 251/251.

## Dec 1 12:10 - team v44: Pecan claim window read live (sab-farm dev 65affac, live on all 6)
- The game moved ThanksgivingConfig.claimEndsAt to 1796371200 (Dec 4 08:00 UTC; pass endsAt Dec 4 00:00 UTC).
  team.lua had the old Dec 1 date fixed, so alts at rank 20 stopped claiming. T.passClaimEnd = config value.
- Tested on FlamedYou2 alone first: claimed rank 20 -> limitedToMain -> main took it (one retry) and it went
  into the main's stack. Then all accounts: Lightning_God121 claimed and gave its Pecan to the main too; the
  main's stations were all busy, the user put it in the main's Pantry by hand.
- All five alts reached 150/150 Blueberry Pie (12:03). PINKYSAYSG rank 19, Trashgame6o9o/trashgame6o9 rank 14:
  they claim the same way if they reach 20 before Dec 4 01:00 Edmonton.
- Pantry (game feature, Stations:InvokeServer("pantryAdd") adds the held butter; PantryCount/PantrySize
  attributes, size 6): NOT used by the script - the user: it breaks the pet-switch timing at wax start.

## Dec 2 13:35 - team v45: 30 Huge Unicorns, main cap 215 (sab-farm dev 46f3c86, live)
User: 30 Huge Unicorns in total; cap 215/240, the 15 more only for Huge Unicorns; whales past that; other
overflow to the alts as before. MAINSTOCK.Unicorn = 30; T.MAIN_EXTRA {Unicorn=15}: in mainRoomOf, Huge
Unicorns 16..30 and (while short of 30) the Unicorn copies/Bigs being fused take none of the 200.
Health check before (13:20): all 6 rejoined 13:10 in one job, team/CHURN errors 0, robux blocked 0,
memory 500-610 MB, ~18k parts; all alts 150/150 BP, main 173 (glaze farm); main pets 200/240
(Huge: Unicorn 15, Parrot 10, StarWhale 15, Trice 45, Goldfish 40, Snail 40, Elephant 11 ...).
Deployed with hold: petplan2 = short Unicorn 15H, wanted +Unicorn, nothing designated -> petgo.

## Dec 5 10:45 - check: Derby live, admin abuse countdown (no code change)
- All 6 rejoined ~10:28 (main OfflineSeconds 119378: offline ~33 h before). team v45, errors 0, mem 594-799 MB.
- Derby live: TALK 1st in its Cookie heat (1175 vs 90; 8 guilds, top 2 up); ends 1797040800 (Dec 12 06:00 UTC).
  Ours (cap 1200 each): main 517, trashgame6o9 169, FlamedYou2 160, LG 155, Trashgame6o9o 114, PINKY 61.
  Guild flags at 2700 / 7200 / 14400 (cash / potion / luck).
- Admin abuse: RS.AdminAbuseClient attributes (Phase Countdown, Kind both, StartsAt 1796500800 = 13:00
  Edmonton, EndsAt +25 min) - it reaches the private server. Modules AdminShowConfig (weathers incl.
  Golden/Matcha glaze, PowerMoney 2.5), ServerLuckConfig (1.5x, 900 s), Remotes.PromptServerLuck (Robux
  product: the NR guard closes every Prompt*PurchaseRequested).
- Pecan: PINKYSAYSG claimed rank 20; main stack has 4 Pecan Pies. Alts 150/150 BP, main 163 (11 free stations).

## Dec 5 11:05 - team v46: ready for the new rarity (sab-farm dev ad33998, live on all 6)
User: a new rarity/new butters after today's admin abuse (13:00-13:25 Edmonton). One of each new butter
waxed for the index on every account, then only the best again; the main need not chase the alts'
index (its Auto Roll may stop on them and it gives lucky ones to the alts - already: alts publish want=,
the main ticks them via T.feed.idx); the best stays on the main while it has a free station (mainFirst).
- No info on the new rarity in the game yet (UpdateLog ends at Nov 28 "Update 8").
- BEST = highest-income butter in AutoRollRules.tierOf (never event/crate-only); RANKS from
  AutoRollRules.tiers (+ renamedTiers, + income fallback for any rarity missing).
- Main wax pause: T.PAUSE_FROM 1796493600 (12:00) .. T.PAUSE_UNTIL 1796515200 (18:00) or earlier once
  every new butter (not in SAB/team/si_known.txt - written at this load, 59 rollable names) is waxing /
  indexed on the main (T.pauseDone, list rewritten). In the pause: no BEST in WaxOk, held BEST kept.
- Alts: full of BP, all 24 stations free, AutoIndex on, WaxOk = index needs: they wax the new ones.
- After the update (accounts rejoin, team reloads with the new SquishyInfo): run dev/probes/newinfo.lua
  (rarity order, new butters, BEST, pause, index missing/waxing per account). teamtests 273/273.

## Dec 5 11:40 - CHURN v34: one __namecall hook (sab-farm dev 85d1e9e) - the freeze
- 11:05 the main froze (then LG, Trashgame6o9o): every game script's method call (camera, controls,
  PetHandler.Animator/Walker, sounds) and CHURN/team loops failed "C stack overflow" at loadstring:1485 =
  CHURN's Robux-guard __namecall hook (`return old(self, ...)`). ~110 errors/s, game UI $0, "own plot not found".
- Proof on the main: SAB_KILL (hooks off) -> 0 errors; one test hook -> 0; two stacked -> 5037 in 10 s.
  Real (executor) apparently changed: stacked __namecall hooks (and/or restoring one) overflow. CHURN had
  two (CRATE/AR recorder + NR guard) and every reload/kill added layers. FlamedYou2/PINKY/trashgame6o9 (v33,
  untouched) still fine.
- v34: S.ncInstall hooks __namecall ONCE per session (getgenv().SAB_NC = {old, h, BLOCK}), never unhooked;
  the hook calls SAB_NC.h (recorder S.ncRec + Robux guard), BLOCK = drop the call; reload swaps h, KILL
  clears it. Tests 813 + 273. A live reboot on the already-layered main still overflowed: needs a fresh join
  (asked the user to rejoin main, LG, Trashgame6o9o; altboot loads dev = v34). Never test-hook namecall again
  on a live account (each test layer stays).

## Dec 5 13:55 - CHURN v35: NO __namecall hook; team v47/v48 (sab-farm dev e6d50c4)
- v34 (one hook) still froze trashgame6o9 (after 8 trades, ~70 min) and FlamedYou2. FlamedYou2: removing
  the single hook -> overflow 807 -> 6 per 10 s. Real: ANY __namecall hook degrades the VM over time.
  (Before breaking: the game's Seam StateManager RenderStepped connections climb 43 -> 100-277.)
- v35: CFG.NcHook = getgenv().SAB_NCHOOK == true (off). Robux: closer (Prompt*PurchaseRequested ->
  SignalPrompt*Finished false) + hidden CoreGui PurchasePromptApp. Crate/AR replay from saved LEARN.
  The user approved removing the hook. (The auto-mode classifier refused a live unhook probe on all
  accounts: rejoin instead.) Tests 817 + 278; tests use GENV.SAB_NCHOOK = true (mock25.lua:357).
- team v47: the main publishes pause=; a full alt with the main paused drops Targets[BEST] (rolls on,
  a held one is sold) - the user: alts kept holding a BP and their Derby points stalled.
- team v48: pet trading off while SAB/team/pets_off.txt exists (written 13:55; the user paused trades
  until the admin abuse / update are over - delete the file + petgo to resume).
- Admin abuse: StartsAt 1796500800 = 14:00 Edmonton (not 13:00), EndsAt +25 min.
- Derby 13:37: main 1200 (cap), FY2 524, trashgame6o9 511, PINKY 453, Trashgame6o9o 428, LG 337.

## Dec 5 14:20 - update landed: Carnival rarity; accounts in a PUBLIC server
- ~13:54 the admin abuse reset moved all 6 into a public server (job d012d3ca, only our 6 players);
  they loaded CHURN v35 (no hook) + team v48 by themselves. overflow 0 on all at 14:17.
- New rarity Carnival above Bakery: CandyApple, Dango, FruitJelly, FunnelCake, ToasterTart (all rollable;
  CarnivalCrate). BEST = FunnelCakeButter 3.91e19/s, price 3.91e23 (alts' cash ~1e25). New Limiteds:
  ChristmasParty, GingerbreadCake/Cookie/House, Nutcracker, StrawberrySanta (main Targets via isLimited).
- Every account waxing its first Carnival butters (index); main paused (done when dango, fruitjelly,
  funnelcake, toastertart are waxing); a spare Candy Apple nobody needed was sold after its minute.
- The user allows a public server now (pick the lowest-player one so all 6 fit) - none needed here.
- Check-in scheduled 15:06 (trig_016HuN9e5hMkfXWUw1T2BVyf).

## Dec 5 14:35 - team v49: Advent calendar (sab-farm dev, live on all 6)
- AdventConfig: 25 doors, startsAt 1796083200, endsAt 1799020800 (Dec 31), launchDoors 5, one more a day;
  rewards income / perk (luck, wax, glaze) / potion 2x / glaze count / goldenpull / decor; butterAt 20 =
  GingerbreadHouseButter (Limited, ChristmasLimiteds.freeButter), cakeAt 25. AdventAction: "state" ->
  {today, opened{}, openedCount, butterReady, butter, cakeReady, cake, revealed, reachable, nextAt},
  "open", i, "butter". Player attr AdventReady = doors waiting. No Robux in it.
- T.adventTick every 300 s on every account: opens doors 1..today not opened (refused ones skipped until a
  reload). 20-door butter: main claims; alt only after SAB/team/advent_hand.txt says the main's came into
  the hand, then with the Pecan guards -> limitedToMain. Cake (25): not handled yet (action unknown).
- 14:34 all 6 opened doors 1-5 ($, Lucky Pulls 15 min, +5% golden glaze x3, 1 Golden Pull, Lamp Posts).
- Golden Pulls (advent doors 4, 9, 16, 23, 25) are not used by the script yet.

## Dec 5 14:50 - team v50: alts on the game's FREE Auto Roll (live on all 6)
- Update: RS FreeAutoRoll=true, FreeAutoRollWait=4; player attr AutoRollFree=true on accounts without the
  pass. Free mode = Toggle + one stop rarity only (Rules need the pass - AutoRollHandler.lua:447).
- Live findings (FlamedYou2): AutoRollAction "Toggle", true is taken only at the account's lever; "Stop",
  rarity works anywhere; it pauses (AutoRollPaused = message) on a crate / butter of the stop rarity, and
  "Back" does not resume it - one lever pull does.
- T.freeAutoRoll (alts, each loop): Stop = top rank (Carnival); not on -> walk to the lever, Toggle (60 s
  retry). selfRoll with Auto Roll on: nothing while it runs; paused >= 6 s -> one lever pull.
- 14:49 all 5 alts on, stop Carnival; Derby jumped (PINKY 453 -> 967, Trashgame6o9o 428 -> 948, LG 337 -> 838,
  trashgame6o9 511 -> 880, FlamedYou2 824). Caveat: a wanted butter below Carnival does not stop it.
- Admin abuse ended 14:30 (EndsAt 1796502600). RS attrs seen: CodesActive=true, StackRaiseLive=true.

## Dec 5 19:45 - pets back on; team v51 low first (sab-farm dev, live)
- The user: pet trading back on (pets_off.txt deleted, petgo). First run sold the spares (main 19: extra
  Boba/Capybara/Goat/Jellyfish/Big Kangaroo...; alts ~70 extra Seals beyond the 4 Huge Seals' material).
- team v51: while a pet below Exotic is short anywhere, e.wanted keeps no Exotic/Cosmic (econ line
  lowfirst=1); sellTick applies petTicks first (the main had wished 5x for a Jellyfish it just sold).
  getgenv().SAB_TEAM_LOWFIRST = false turns it off. teamtests econ_low_first (298).
- Plan 19:44: main 210/240; short Huge Seal x3 (PINKY, LG, Trashgame6o9o) + Unicorn 12H (main); wanted =
  Unicorn only; designated 1 Huge Eagle + 5 Huge Goldfish to LG (exotic overflow); petgo.

## Dec 5 20:10 - CHURN v36 + team v51-53: pets & alts' wax speed (sab-farm dev b6c3943+, live)
- v52: targets() with no fresh econ (>10 min) -> {} (adopt/wish nothing; used to want every Exotic/Cosmic).
- Wax times (the user asked about 3 h waxes): Funnel Cake waxDuration 30600 s. Main has the FastWax pass
  (longest 1h41m), alts don't (3-4 h). Head starts (Goat/Triceratops) are rolled at placement; wax SPEED
  follows the pets worn now - alts wore the luck farm team (Kitsune/Eagle/Goldfish) between placements.
- CHURN v36: CFG.FarmSpeed (farm-role weight of log(speed), default 0.1, in the dream sig). team v53 sets
  T.ALT_FARM_SPEED = 2 on alts (1 kept Kitsune + Goldfish - tried on FlamedYou2). Alts' farm teams now:
  Eagle, Kitsune + Huge Snail (PINKY, Trashgame6o9o, trashgame6o9: PetLongWax 0.35) or + Huge Elephant
  (FlamedYou2, LG: social wax, same speed). CHURN rebooted on the 5 alts (no hooks: safe); main still v35.
  tests: fuse_farm_speed (820) + teamtests 298.
- Pets 20:05: Huge Seals done for all alts; main short Unicorn 9H; wanted = Unicorn only; main 207/240.

## Dec 5 21:25 - team v54: memory 1600, configs saved, cleanup (live on all 6)
- MemLimit 1600 (altboot + team T.MEMLIMIT; helps pause at 1440). Note altboot sets S.rejoining = true:
  the limit only pauses helps, it never rejoins.
- T.housekeep: saveConfig("acct_<name>") every 30 min (saved files had stale ticks blueberrypie/sushi,
  old AR rules, adopt+wish "bw" on 13 pets; now Unicorn only + funnelcake + the Limiteds);
  main: deletes SAB/bridge/<ms>/ older than 2 h (bridge.lua never cleans: 225 -> 10) and SAB/dec_*.txt,
  derbypage.txt every hour. Files kept: autoload_*, configs/acct_*, team/*, SAB_order.txt, the token.

## Dec 7 02:05 - CHURN v37 + team v55: GUILD XP BUYS switch, off (sab-farm dev, live on all 6)
- The user: alts stop buying Guild XP gifts from the guild shop; a toggle, off on every alt for now; saved
  for rejoin/autoload. CFG.GuildXpBuy (default false, in the saved B| list), switch Server > Helping
  "GUILD XP BUYS". team guildShop drops every XP item/word unless CFG.GuildXpBuy == true (an older CHURN
  without it = off). CHURN rebooted on all 6 (v37), configs saved: B|GuildXpBuy|0, MemLimit 1600; autoload
  -> acct_<name>. tests 820 + 303.

## Dec 7 - team v56 / CHURN v38: stuck Auto Roll pad, Picnic Crate tick (sab-farm dev 36b0ace)
- The user found the main idle: a Carnival Crate result that wasn't the best butter sat on the pad; the game's Auto Roll stays stopped after a crate or stop-rarity butter until the lever is pulled, and nothing pulled it.
- team v56 `T.arUnstick`: pad unchanged 20 s with an unwanted butter, or AutoRollPaused 8 s -> walk to the lever and pull it (never over a Limited / index want / Target, never with full hands, 15 s cooldown, note "TEAM: Auto Roll was stuck"). Live: pulls 1 on FlamedYou2 and PINKYSAYSG in the first minutes.
- PicnicCrate tick came from CHURN's old default `CrateTicks = { picniccrate = true }` saved as K|picniccrate. CHURN v38 default {}; team v56 housekeep clears any crate tick ranked below the best butter's rarity, IX.sync(true), saves the config. Main's AutoRollStop forced to the top rarity (Carnival). Verified: main rules "butters:FunnelCakeButter;crates:CarnivalCrate", stop Carnival, saved K|- on all.
- trashgame6o9 sat alone in a dead server (job a1d2c8ec, every RemoteFunction hangs, teleport fails with "Http error... close the client"): its team loop is blocked on an InvokeServer. Needs a manual close + rejoin into the team's public server (d2904674, 5/6).
- CHURN v38 loads at the next rejoin (only the fresh-config default changed).

## Dec 8 00:30 - team v57: Derby lever pulls on the alts (sab-farm dev 3dbf44f, live on all 6)
- Derby points a play (GuildWeekly.derby.points): pull 1, stack 3, rare 4 (rareRank 3), help 6, giveTo 6; no per-account cap now (derby.cap nil). Flags 150/400/800 per member - all 3 got. Places 1-3 + global top 100/1000 (guild achievements).
- Measured live: free Auto Roll (alts) ~8 rolls/min (butter waits ~5 s on the pad); a hand lever pull is ready again ~2.4 s later (~21/min in CHURN's loop). Gifts (GiveSquishy / GivePrompt, free): per giver->receiver cooldown ~34 s, and only the FIRST gift to a player counts (repeat gifts gave 0) - no gift loop. Stacks full: no stack/rare points. Helps already go first.
- v57: alts in a guild switch the free Auto Roll OFF (Toggle false at the lever) and CHURN pulls by hand: team wraps SAB.QX.pullDue / QX.pull (quest pulls stay CHURN's) and CF.due (campfire skipped; seated -> stand up). T.derbyDue: empty hands, S.running, no help/collect due. QX.asked (RollConfirmAsk) -> 2 min pause. Off: getgenv().SAB_TEAM_DERBYPULL=false or SAB/team/derbypull_off.txt. Originals kept as QX._origPullDue/_origPull, CF._origDue.
- arUnstick also with Auto Roll off, and a wanted (non-Limited) pad not bought in 60 s is rolled on.
- dropBest also when every fresh account (main included, fill known) is >= fcap: three alts held a Funnel Cake in hand forever (no taker) and their pulls stopped.
- Result: alts ~18-21 Derby points/min each (were ~8). Main: paid Auto Roll, 44/min while its team had roll speed; in its "full" income team (Capybaras, PetIncomeMult 1.6, PetRollSpeed 0) ~18/min - left as is (income first).
- Ideas not done: rollSpeed pets (Ostrich 0.15, Star Whale 0.35, cap 0.4) for alts; full alts wear the "farm" (luck) team though luck no longer buys them anything - an income team would raise their income.
- teamtests 335 (derby_pull, unstick_wanted_stale, pause_alts_roll_on W5/W6).

## Dec 8 00:45 - team v58: a Huge Star Whale per alt, full alts wear roll speed + income (sab-farm dev ae2b5a5, live)
- The user: "give the alts huge whale + some luck or whatever makes most sense". T.ALTGIVE {StarWhale=1}: an alt's goal= asks for 1 Huge Star Whale; designate hands MAINALL pets only up to that (main had 21 Huge + 1 Big, now 17 + Big after 5 out). petplan2 before petgo: exactly 5 whales designated, no moves/sells.
- FU.score wrapped on alts (T.derbyTeamOn = T.full and Derby pulls; roles farm/full, not while FU.dreaming): log(1+rollSpeed) + 0.5 log(money) + 0.05 log(luck*newFind) -> Huge Star Whale + 2 Huge Capybara (PetRollSpeed 0.6 = Huge cap 0.5 + Cosmic share 0.1, PetIncomeMult 1.6, was 1.0).
- Live: alts ~38 Derby points / 50 s (~45 a minute; ~19 with v57, ~8 on the free Auto Roll). trashgame6o9's team rebuild waited for a wax to finish (FU.quiet).
- teamtests 344 (alt_star_whale, derby_team_score).

## Dec 10 05:00 - Guild Islands + team v59 (sab-farm dev 507d3d3, altboot ae4a925; live on all 6)
- Guild Islands (game update): a separate place 97201694246494 in the same game (universe 10638886777; places listed by develop.roblox.com/v1/universes/10638886777/places). Up to 5 islands x 6 plots (Modules.Islands: CENTRES 2400 apart, player attr Island, RS IslandCount, GuildServerMode). Plots/lever/wax/stack as in the main place - CHURN v38 + team run unchanged. altboot gated on PlaceId 80959592833753 only -> now SAB_PLACES {main, islands} or game.GameId == 10638886777, and prints "SAB altboot: ..." to F9. A pinned-SHA altboot line beat GitHub's branch cache.
- Guild is now Poptarts [POP] lv9 (not TALK). Guild Points sources (ClanConfig / GuildWeekly / GuildGoal): 6 tasks/day + taskBonus 75, guild daily goal tiers (10/25/50/80/120/160 quests -> 60..240, 960 max), activity bar (perMinute 2, help 10, wax, together; total 100, maxDays 2), Derby flags/places, and ASKS: askMake <SquishyInfo key> (one per member, cooldown 4 h, life 24 h); whoever in the same server holds that butter and gives it gets asks.points = 25. state.asks = { nextAt, points, rows = { id, u, n, b, here, mine, left } }.
- v59: T.campFirst while workspace.NightSeats exists (campfire +50%/camper: 6 of ours = +300%, main 2.12Sp/s seen) - standUp() does nothing unless forced (limitedToMain forces), no bestPass/guild/asks/cascade/selfRoll/freeAutoRoll/arUnstick/new pet trades meanwhile; CF.due no longer skipped for Derby.
- v59: full alts glaze-farm the best (T.glazeHere: full, every main station busy - status free=0 - and a free station of its own; needy alt / main with room first). v57's "nobody" drop also not while the main has a free station.
- v59: GuildXpBuy on once per alt (marker SAB/team/gxp_on_<name>.txt), forced off on the main; saved.
- v59: T.PETGOALS { NebulaSeahorse = { default = 1, trashgame6o9 = 7 } } exact Huge counts (goalText both roles); not "high" in econ/mainFuse/overflow so only bought/fused while short. petplan2: short 1 each + 7 on trashgame6o9, wanted NebulaSeahorse.
- v59: guild asks (T.askTick on alts): counts own pad rolls (RolledSquishy.ChildAdded), asks for the most seen ordinary butter; answers others' asks here by buying it off the pad and giving (claim file SAB/team_asks/<id>.txt); derbyDue waits 30 s for an asked butter.
- v59: Link tab: no pass/Sushi texts; income/stack/Derby/guild/asks/campfire/glaze; "Team totals" card; T.peers only reads files starting t= with role= (econ.txt, markers were listed as OFFLINE accounts).
- Trashgame6o9o earns half: MoneyMult 1 (level 0) - the money multiplier tiers are Robux products (MoneyMultTiers productIds): user's call.
- teamtests 369.

## Dec 10 05:40 - team v60: guild asks for the best butter only (sab-farm dev 4681508, live)
- The user: ask for the best butter only (4 h cooldown leaves time to roll it), no overlapping. askPick = BESTNAME. Order on an alt: askTick before bestPass. T.askBestOpen (an ask here, not mine, not claimed by another < 60 s, not skipped after 3 failed gives) -> altTick T.askBest: Targets[BEST] kept, not in WaxOk (no glaze farm / own wax with it), not dropBest, CHURN's pad buy held (S.lastBuyAt, also set in the RolledSquishy.ChildAdded handler the moment it lands); bestPass returns at once. The asker then passes it by the usual rules (needy alt / main's free station / its glaze farm).
- First best-butter asks go up when the earlier random-butter asks' 4 h run out (~09:10 Edmonton).
- Advent: "Door 9 was missed. Catch it up to open it!" on every account (they were offline Dec 8-10) - catch-up not looked at (could be paid).
- teamtests 375 (ask_best_first).

## Dec 10 12:45 - team v61: a crate prize left waiting is collected (sab-farm dev a2dd7f9, live)
- Main idle again: AutoRollPaused "Auto Roll paused: take the butter from your opened crate first!" - a Carnival Crate opened (by the game's Auto Roll, crates:CarnivalCrate in its rules) while the hands were full keeps its prize behind CrateStand.Spot.PromptAttachment.CratePrompt (ActionText "Collect", ObjectText = the butter). CHURN only scans that prompt for crates to OPEN (CR.wanted(title)), arUnstick's lever pulls did nothing.
- T.crateCollect (every account, not during the campfire): empty hands -> stand at the Spot, fire the prompt; CHURN then handles the butter. arUnstick skips while T.cratePrize(). Live: collected the Candy Apple, Auto Roll running again.
- teamtests 378 (crate_collect).

## Dec 10 18:00 - 10 accounts, new guild Dawg, team v62 (sab-farm dev 4c4e154, live)
- New accounts (alts): GrayHairedFairy, SeatOnMyPickle, YourSeniorPapi (island 2), autofarmcash0 (island 2). Guild Dawg [DEE] (main = Captain/head), 10 members, lv2. Server = Guild Islands, 2 islands (12 slots free level).
- v62 changes: stations bought by slot (lowest not Unlocked); T.starter (cash and 1 h income < best price, not full -> CHURN Best = 4 UPGRADES, publishes no index wants); T.NOBUY {Exotic} (not wanted, not gathered/fused; T.exoPurge sold the main's 12 regular/Big Exotics, Huges kept); PETGOALS = minimums, Cosmics uncapped (lowFirst still serves the new accounts' lower pets first); T.guildBank (alts donate while bank < T.bankNeed = upgrades with gate <= level+1; Captain buys money/wax/glaze/luck at gates, Islands when members > islands*6; main's own points never donated); best butter held 60 s with no taker -> waxed on the full alt (T.bp.noTakerSince); T.streamIn (gifts to the other island: go to Islands.CENTRES[island], RequestStreamAroundAsync).
- Bank: bankDonate("custom", n) / bankBuy("up:money"|"up:wax"|"up:glaze"|"up:luck"|"up:server"); GuildBank.tuning trackCosts 3000..48000 at gates 4/8/12/16/20; boosts 1500 / 30 min (not used). ClanConfig levels 2000/6000/12000/20000/32000/48000/70000/100000/140000/...; maxCounted 8.
- Temporary boost (the user: a script for me, not in CHURN): dev/probes/boost_give.lua (full alt gives / buys a >= 2e21 butter for SAB_BOOST_TARGET[me]) + boost_sell.lua (new account sells the butter in hand - a Funnel Cake sells for its full 3.91e23 - and buys stations/floors/packs). All 4 new accounts: 24 stations, 4 floors, packs 7-10, ~3.9e23 cash.
- teamtests 392.

## Dec 10 ~19:20 - team v63 (sab-farm ce2e514; also covers 877ade0)
- 877ade0 (v62 follow-ups): T.questSlots (full alts free stack slots for the guild's stack/rare quests: plain BEST to storage up to min(20, stack+rare), Q.stored derived from the stack every 30 s so a reload doesn't lose it; T.full counts F.best + T.qs.stored).
- v63: the user (19:09) "U can use the mains guild points as u see fit". The main now donates into the guild bank while bank < T.bankNeed like the alts, GuildXpBuy is on for the main (marker gxp_on_o_oFlame3), SHOP_DEFAULT.main = {"xp"}. First run: main donated 3161 pts, captain bought Guild glaze 1 (3000). Guild Dawg lv7 52.9k/70k, bank 1271, need 27000 (luck 1 + the lv8 tier).
- Check 19:20: all 10 in job f37d40ef, team v63, errors 0, robux blocked 0. Quests 3-6/6 per account.

## Dec 10 ~19:55 - team v64 (sab-farm cb21101 + 6da040e): trades walk up, everyone goes home
- Why the main had the fewest Derby points (1814 vs 1616-3877): on the Islands the game only trades a player you stand next to ("Walk up to Spiked to trade"); the main invited Trashgame6o9o from its plot every 30 s for hours, each try held T.tr.active 25 s, and arUnstick waits out trades -> its Auto Roll stayed stopped on a butter (13/min). v64 runTrade: CHURN paused, nearTo(alt), invite; a refused invite ends at once ("the game said: ..."); T.tr.fails/skip back off a failing alt 1,2,4..10 min. Trades then went through every ~20 s.
- Second find: givers (PINKY, LG, FY2, both Trashgames) stayed on island 2 after giving Funnel Cakes to the new alts there; their own lever streamed out (Lever without Wheel), QX.lever() nil, Derby pulls 0/min. v64b T.goHome (every 4 s, not during campfire / a trade): >700 studs from S.plot:GetPivot() -> RequestStreamAroundAsync + teleport, wait for the Wheel, stand at it.
- After: main 39 Derby/min (wears roll speed 0.6 now its 24 stations are free), full alts 20-37/min.
- Trashgame6o9o: remotes hang (ClanRequest/EditStack never answer, Wheel never streams in) - the dead-client state; needs a manual rejoin.
- autofarmcash0: CHURN stopped once ("waxing CupcakeButter failed twice") and came back itself after 5 min.
- Leaderboards (PF.boardsOff: Leaderboards/MostMoneyBoard, StackIncomeBoard, ClanBoard/BestClansBoard; probe /tmp/lb3 style): money #100 153.9Oc (main 91.1Oc), income #100 335.4Sx/s / #50 584.5Sx/s (main 663Sx/s live but not on the board), guild weekly cash #100 35.6Oc (Dawg not on it). Derby heat (Cookie): Dawg 25.5k vs 124 for 2nd, ends 1797040800.
- teamtests 404 (trade_walk_up, go_home; mock Vector3.Magnitude, Inst.GetPivot).
- 20:20 Trashgame6o9o rejoined from the bridge (no manual rejoin): Teleport(80959592833753) from the dead client -> public server 90768423 (team loaded fine there); TeleportToPlaceInstance into the Islands job = "Unauthorized: Can't join private instance through specific joins"; then ClanRequest "guildServerGo" (the Guild menu's Islands button, ServerSquare.tap; "guildServerLeave" goes back out) -> "Off to your Islands..." -> job f37d40ef, team v64, guild state answers, derby 4514. Probe: dev/probes/islands_go.lua.

## Dec 10 20:35 - team v65 (sab-farm c8346c9): frozen client rejoins by itself
- T.watchdog (own thread, started by the loop): every 60 s ClanRequest "state" with 30 s to answer; T.freezeStep: 3 misses in a row -> SAB/team/goislands_<me>.txt (t=) + TeleportService:Teleport(80959592833753). T.islandsBack on the next load: marker < 20 min and not in the Islands place -> ClanRequest "guildServerGo" (tries 4 x 30 s); in the Islands -> marker cleared. No marker = stays (the user's own public-server visits). Never with a Limited in hand; 2 min between tries. Off: getgenv().SAB_TEAM_UNFREEZE = false. teamtests 414 (unfreeze; world() sets SAB_TEAM_UNFREEZE=false so the watchdog never loops in tests).
- Guild leaderboard data in ClanRequest "state": data.weekly {rank 180, band 4, next 3, endsAt 1797040800}, data.stats {week 1.17e28, bestRank 180}, data.week {ends}. Weekly cash board #100 35.6Oc, #50 104.7Oc, #1 17.5N.

## Dec 10 22:20 - team v67 (sab-farm a572aa9), hourly checks stopped (the user)
- v66 fe9035f T.streamStations: own WaxStations children with < 5 descendants (top deck y~105 streamed out: empty model, no prompt) -> RequestStreamAroundAsync every 20 s; a CHURN "failed twice with free stations" stop gets capAt = -1e9 (retries at once).
- v67: T.stepName breadcrumbs before every job in the loop, T.tickAt each tick; T.stallStep (watchdog, server answering): loop quiet 240 s -> note "stuck in <step>", SAB/team/stall_<me>.txt, HttpGet dev team.lua and run it (10 min apart). Why: the main's loop stopped ~21:14 (after "gave up a stuck trade") and Trashgame6o9o's ~21:39; Derby kept going (CHURN) but no team jobs; the deploy reloaded them.
- 22:00 numbers (ClanRequest state, T.clan.derbyMine was stale on stuck loops): main derby 5908, trashgame6o9 7783, PINKY 6965, Trashgame6o9o 6771, LG 6043; Dawg lv8, Guild luck 1 bought (all 4 at 1), weekly cash rank 155 (16.7Oc).
- 22:16 the user closed SeatOnMyPickle (PC load: 9 accounts now). FlamedYou2's bridge stopped answering (in the server, team status fresh). The user asked to stop the hourly checks after the 22:08 one.

## Dec 11 03:15 - team v68 (sab-farm 78118cd)
- The user rejoined everyone overnight: new Islands server job 95747093; GrayHairedFairy had landed in a public server -> dev/probes/islands_go.lua sent it over (works).
- The main logged "gave up a stuck trade" every 2 min for hours: runTrade sat in nearTo -> streamIn -> RequestStreamAroundAsync, which never returned (stage "walking up"), with CHURN paused meanwhile. v68: RequestStreamAroundAsync only ever in task.spawn (streamIn, goHome, streamStations); T.runTradeSafe (pcall, note "TEAM TRADE error", CHURN running again, alt skipped 5 min); T.tr.paused/T.tr.stage, the 120 s give-up restores CHURN and names the stage. After: trades with Gray/Papi completed within a minute.
- v67 stall reload worked live once (Trashgame6o9o reloaded itself 03:00:08).
- 03:15: main 6.77e23/s, 110.5Oc, derby 11072; full alts 1.2e22/s, derby 13.4k-14.9k; new alts fill 44-88, 0.8-2.7e21/s; Dawg weekly cash rank 121 (28.5Oc), Derby score 113k.

## Dec 12 13:00-13:30 - admin abuse (ChristmasPart2) + Cat Cafe update; team v69/v70
- Update: new rarity **Cat Cafe** above Carnival: Mooncake 1.95e21/s ($1.95e25) = T.BEST (50x Funnel Cake), Fruit Pop 9.8e20, Guava 4.9e20, Panna Cotta 2.4e20, Kiwi 1.2e20. All accounts rejoined 12:58 (new Islands job 369ec00a).
- Admin abuse (RS.AdminAbuseClient Phase Live, StartsAt 1797102000, EndsAt 1797103800; next NextStartsAt 1797706800 = Dec 19 13:00). Events seen (CHURN IX.admin log "ADMIN: x"): Countdown, Hype, Fireworks, Toast, ShowerStart/ShowerGrabbed/HandsFull (butter shower - Cat Cafe butters incl. Mooncakes), Snatcher, CashRain, GoalOpen/GoalDone/GoalMissed, DrumRoll, Spotlight, WaxGlow ("every wax finishes in 9s", SnapFlash 13:17:30).
- RS.AdminShow folder attrs: GoalOpen/GoalCount/GoalTarget(30)/GoalReward/GoalUntil (server goal: "buy, grab or wax butters" together, ~2.5 min; rewards x1.5 Roll Luck, x2.5 Money, x2 Wax Speed), MoneyMult/Until, WaxMult/Until, SpeedMult, SaleMult, Weather.
- CHURN "grab shower" (CFG.Shower) was OFF in every saved config -> turned on 13:03; v69 team keeps it on (G.SAB_TEAM_SHOWER=false = user's choice) + T.showerLoop thread grabs open pieces with empty hands. ~60 grabs over 3 showers.
- Goal 1 (13:06) missed 7/30. The user OK'd (13:11) buy-and-sell during server goals: dev/probes/admin_goal.lua (getgenv thread until EndsAt+60; buys pad butters, sells at once unless Limited/BEST/index-wanted/Carnival/Cat Cafe/unknown). Goals 2 and 3 done in 40 s and 12 s.
- v70: GOOD/TOP = every rollable butter of BEST's rarity (T.TIER; off: SAB_TEAM_BESTTIER=false) - Papi had sold a grabbed Guava under best-only.
- Pet trading paused (SAB/team/pets_off.txt, the user 13:02 "temporarily").

## Dec 12 13:30-13:50 - team v71/v72 (sab-farm e1dc084): Christmas pass, Elf Jobs, gift wrapping; paused by the user
- v71 e1339d4: T.goalLoop / T.goalStep - admin show server goals (RS.AdminShow GoalOpen...): buy the pad butter, sell at once unless T.goalKeep (Limited, BEST/TIER/GOOD, Carnival, BESTRAR, index want, unknown). Off: SAB_TEAM_GOALS=false. (the user OK'd 13:11)
- Christmas content (UpdateLog newest not read yet - probe /tmp/ul.lua style: entries order unknown):
  - ChristmasPassConfig / ChristmasPassAction (same API as Thanksgiving: state, claim rank "free", claimAll, claimQuest, claimBonus) - CHURN QX already claims its quests (generic *Action). Player attrs ChristmasPassRank/ChristmasPassReady. Rank 20 free = ChristmasTreeButter (freeButter -> LIMITED), premium Nutcracker (Robux). Ends 1798588800. v72 T.claimXmas: main claimAll; alts every rank but 20 (rank 20 on alts: TODO like T.claimPecan). Claimed 3-5 ranks on all 10 at 13:40.
  - ElfJobsConfig / ElfJobsAction: "state" -> (true, {on, started, finished, step, jobs{id,goal,progress,done,current,snowflakes}, decor}); "start" -> (true, state); "pick", decorId. Jobs in order: crank pull 25 (15), shelves buy 10 (15), sleigh stack 8 (20), special stack 2 Rare+ (25), fire play 20 min (25). v72 T.elfTick (start; T.elf.cur), T.elfMerge into clanState (buy/stack/rare -> Cn.left), T.elfHooks wraps SAB.QX.refresh (pull). First v72 "start" from the team said no on all (reason unknown - v72b logs it); a probe start worked on PINKY and trashgame6o9.
  - Snowflakes (player attrs Snowflakes, SnowflakesTotal, SnowflakesPrizeClaimed; shown in-game as "Gingerbread"). ChristmasConfig shop (ChristmasAction; state {bought, owned, floorLocked, prizeClaimed}): Glaze3 150, Potion30 250 (2x cash 30 min), CashSack 300 (20 min income), GoldenPull1 400, decor; week 2 (1797638400) / week 3 (1798243200) rows; prize at 5000 (5 Golden Pulls + 2x cash 1 h + 10 glaze + decor). Buy action name not read yet. NOT auto-spent - ask the user.
  - WrappingConfig / WrappingAction: "state" -> {cap 300, today, wrapped, open, rows{name,count,snowflakes,rarity}} (rows = stored/pantry butters); "wrap", {name, amount<=25}. Needs InWorkshop: hub door workspace.ChristmasWorkshopDoor.Focus.EnterPrompt (MaxActivationDistance 10, PF.unpin first or teleports bounce back), then workshop.Spots.Conveyor (-60,302,4204) within 42. Tested on trashgame6o9: 25 Blueberry Pie -> +150. Global milestones (GiftsGiven): 5k Snow Day, 15k 2x wax 1 h, 30k free Huge Reindeer for all. v72 T.wrapTick (600 s, not campfire/trade/hands full): wraps stored butters below Carnival/best tier, never Limited/index want, most Snowflakes first, to the daily cap.
  - Golden Pulls: lever attr GoldenPulls/GoldenLocked ("x99 READY") - used up by ordinary pulls already (main 3 -> 2, alts 0). Presents (PresentConfig): 1 per hour, open from 1798156800, auto-open 1798934400 - nothing to do yet.
- 13:35 AAC Phase "Update" (EndsAt 14:30): a game update restarted the servers; everyone moved to Islands job 705017c4 by 13:46. Pet trading back on (pets_off.txt deleted 13:41).
- 13:49 the user stopped the game; he will reload all accounts later. TODO when back: check v72 elf start reasons, wrap runs (T.wrap.msg), UpdateLog newest entry + any new modules from the 13:35 update, alt rank 20 Christmas Tree, Snowflake spending (ask the user).

## Dec 12 15:35-16:00 - back in the Islands, team v73 (sab-farm f4f9e73)
- The user reloaded everyone in public servers; dev/probes/islands_go.lua on each -> all 10 in Islands job 5e324c5c by 15:40.
- Update 10 (UpdateLog[1], Dec 12): Cat Cafe butters + Cat Cafe Crate + base skin/decor, Reindeer pet (Legendary, rollSpeed 0.25, Christmas only, $6.8e9), Santa's Workshop door, wrapping, Santa's Shop + Elf Jobs, Christmas Season Pass; "help everyone at once on guild calls", "see what you earned while away".
- v73: elf start waits 2.5 s after the state call (it answered "Slow down!"); wrapping finds the nearest ChristmasWorkshopDoor EnterPrompt anywhere (Islands keep it under workspace.Islands.<n>) + T.islandCentre. 15:50: elf jobs running on all 10 (main on job 3 sleigh; PINKY/trashgame6o9 job 2), wrapped 300/300 today on FY2, LG, PINKY, Trashgame6o9o, trashgame6o9 (new alts and the main have nothing stored to wrap).
- v73 T.snowTick (90 s; the user 15:32 "spend wisely ... best possible way only"): free prize at SnowflakesTotal >= 5000 (ChristmasAction "prize"); main buys Potion60 (opens Dec 19) / Potion30; alts buy GoldenPull5 (Dec 26) > GoldenPull3 (Dec 19) > GoldenPull1 (400). ChristmasAction "buy", id, qty. Nothing bought yet (alts 300-315, main 30).

## Dec 12 16:25-17:05 - team v74/v75 (sab-farm 9586d6c)
- v74 5450dd9 (the user 16:25): the main ticks only BEST (Mooncake), LIMITED (incl. the Christmas ones: christmastree, christmasparty, gingerbread*, nutcracker, strawberrysanta) and its own IX.need; no other best-tier butters, no index butters for the alts (G.SAB_TEAM_MAINFEEDIDX=true restores). Main Auto Roll rules became "butters:MooncakeButter; crates:CatCafeCrate". The gifted Nutcracker (from Jboy 16:11) was waxed into the main's stack (#150, Choco) - by the old limited_main rule.
- Derby (Cupcake league, ends 1797645600; points k: h help, r rolls, s stack, g give, o ?, x ?) - the user 16:34 "feels slower". Found: (1) T.derbyTeamOn needed T.full, and no alt is full since BEST = Mooncake -> every alt on the income team (2 Huge Capybara + Huge Boba, roll speed 0); (2) 8 of 9 alts held Mooncake/Cat Cafe butters with 24/24 stations busy (9.5 h waxes) - CHURN pulls only with empty hands -> 0 pulls/min.
- v75: derbyTeamOn = derbyPullOn (roll speed 0.6 back on alts); T.heldUnstick (alts): held 60 s with no free station -> the best to the main if it has a free station, else (not best) sold after 300 s (never Limited / own index want; off SAB_TEAM_HELDSELL=false). v75b: passing to alts removed (their published free lags: butters went round in circles).
- ~16:55 every account stopped answering the bridge (who.sh: last hellos ~15:50, jobs 51bc5569 / 5f8b4c1f) - left for the user.
- 17:50 the user reconnected everyone (public servers); islands_go.lua -> all 10 in Islands job d879eeb7 (main's who.sh hello lags; it reports place 97201694246494, 10 players). 18:00 check: team v75 everywhere, 0 errors; Derby 32-93 points/min per account (~620/min team; pulls 16-45/min + helps 12-72/min); main 5.37e24/s with 46 Mooncakes in its stack; Dawg lv9 105k/140k, Money 2; elf jobs 2-4/5 on all; alts 83-375 Snowflakes (first Golden Pull at 400).
- 18:10 v76 5b8f828 (the user: don't roll a target over while any account has a station for it; give it, else hold it and keep rolling; hands full -> keep rolling): T.padFlow (alt, 0 free, hands empty, pad target, money ok -> buy, give to T.takerFor: the main for BEST if free>0, else the fresh alt with the most free (>=2) and empty hands; none -> hold), T.heldUnstick (BEST in hand -> the main when it has room; nothing sold any more), T.holdPullLoop (own thread: hands full of a non-Limited, 0 free, Derby pulls on -> T.derbyPull; pulling with full hands works and counts). Live: alts that sat holding with 0 pulls now 37-43 pulls/min. (T.hu.pulls counts calls, not real pulls.)

## Dec 12 19:20-19:45 - team v77 (sab-farm 96f235b): the user's "apply all"
- Findings first: the "9-14k visible GUI objects" were nearly all under hidden MainGui pages (SquishyIndexGui, ClansGui, ChristmasGui ... Visible=false) - not drawn; CHURN's crate buttons need MainGui enabled (onScreen checks ScreenGui.Enabled) -> HUD hiding NOT done. The main's extra parts were streaming (other islands), not decor: its own plot 3.2k parts vs PINKY's 3.9k -> nothing trimmed.
- v77: alts PF.cap(10) (T.fpsTick; SAB_TEAM_ALTFPS=false); HX.onCall replaced by T.onCall -> T.answerCall: ClanRequest "callHelpAll", userId (fallback "callHelp"); T.callTick: every 240 s with >= 3 own long waxes still open to helpers (PourLong, not PourFull, < 6 Helpers) -> ClanRequest "callSend", "help" (GuildCalls: cooldown 10, rowLife 600). At 19:43 no account had 3 open long waxes (the team's walking helps already fill them), so no calls yet. Main hold-and-roll: T.heldUnstick / T.padFlow run for the main too (takerFor skips the main for itself; holdPullStep for the main without derbyPullOn) - its Auto Roll had sat stopped on a 2nd Mooncake with one in hand.
- 19:30 the user rejoined everyone (public); islands_go -> all 10 in job 85cdc46c. 19:43: Derby 45-103 points/min per account (~750/min team, was ~620), alts at 10 FPS with pulls unchanged (26-38/min), memory ~700-770 MB.

## Dec 12 19:45-19:58 - team v78 (sab-farm ba84514): stripping + alts' game menus hidden
- Measured per account before: ~137 sounds playing, ~360 particles, ~170 beams, ~70 lights, ~460 Textures, ~340 textured MeshParts, ~550 SurfaceAppearances, ~230 world Billboard/SurfaceGuis (3D drawing was already off).
- v78 T.stripAll/T.stripOne/T.stripTick (all accounts; SAB_TEAM_STRIP=false): Sounds Volume 0 + Stop (sweep every 20 s), particles/beams/trails/fire/smoke/sparkles/lights off, Lighting PostEffects off + shadows off + Atmosphere/Clouds/Sky destroyed, Terrain.Decoration off, Decal/Texture .Texture = "", MeshPart.TextureID = "", SurfaceAppearance destroyed, world BillboardGui/SurfaceGui off except TimerGui / under WaxStations (CHURN's TM.left reads TimerGui text). DescendantAdded hooks for new things. ~6,000-6,300 things stripped per account, 230-500 sound plays stopped.
- T.hudTick (alts; SAB_TEAM_HIDEHUD=false): CFG.HideHud on via SAB.PF.hideHud, off while SAB.CRATE.on/waiting (CHURN's onScreen needs an enabled ScreenGui for the crate window; crates mostly open "directly" anyway).
- After: alt memory 767 -> 500-650 MB, 0 sounds, main FPS 5 -> 11, Derby ~660/min, errors 0.
- Found: Cat Cafe Crate (CrateInfo.crates.CatCafeCrate price 6.1e23; Kiwi 50, Panna Cotta 25, Guava 12, Fruit Pop 8, Mooncake 5; dropWeights Cat Cafe: CatCafeCrate 70 / CarnivalCrate 30) is "not ticked" on several alts -> left to the game. Asked the user whether alts should open them.

## Dec 12 20:20 - team v79 (sab-farm 390e5eb): full alts glaze-farm on their own stations first
- The user: alts with a full stack of the best should still glaze-farm (waxes -> helps -> Derby), pass only when stations + hands are full, roll over when everyone is full. v79: T.glazeHere = full and freeStations() > 0 (the "main busy" condition only with getgenv().SAB_TEAM_ALTGLAZE_MAINFIRST = true); bestPass never passes while glazeHere. With 0 free: bestPass / T.padFlow pass (main first for BEST, then the alt with most free), else hold + T.holdPullLoop rolls on. teamtests world() defaults SAB_TEAM_ALTGLAZE_MAINFIRST=true for the old tests (o.altglaze = the new rule); test alt_glaze_own_first. No alt is full of Mooncakes yet (fills ~0-60), so it shows only later.
- Derby estimate given to the user 20:10: score 90,483 at 1797127705, ~460/min measured (450-600 range), 21 h/day -> 500k ~Sun 1:30 pm, 1M ~Mon 10:30 am, 2M ~Wed 5 am, max ~3.5-4.6M by Fri Dec 18 8 pm (endsAt 1797645600).
- The user: leave Cat Cafe crates unticked on the alts.

## Dec 12 21:35 - team v80 (sab-farm 141cbad): auto Islands
- The user: reconnects leave accounts outside the Islands. v80 T.islandsTick (in the loop): PlaceId ~= 97201694246494, in a guild, 45 s after loading, no trade / Limited in hand -> ClanRequest "guildServerGo"; every 120 s until there. Off: SAB_TEAM_ISLANDS=false. (The frozen-rejoin marker path T.islandsBack stays.) Loaded on every join via altboot (dev branch), so a rejoined account walks over by itself. 21:35: all 10 in the Islands, 10 players.

## Dec 12 22:40 - team v81 (a103431, 6fa93c7): campfire on both islands + 6/4 camp plan
- Why: island-2 accounts stood beside their fire. CHURN's CF only knew workspace.NightSeats (island 1's).
  Island 2's seats are workspace.Islands.2.NightSeats (16 LogSeats; it exists only during the campfire,
  as does the root NightSeats folder, which is empty on island 2 - so CF.due / T.campFirst detection still work).
- T.campHooks overrides SAB.CF.seat/logs/sit to use T.nightSeats(T.curIsland()). T.curIsland = nearest
  Islands.CENTRES to the HRP (the Island attribute is the last IslandTravel and stays stale after goHome).
- Camp plan (T.campIsland, status line home=<island of own plot>): main goes to the fire of the island where
  most of ours live (IslandTravel "fire", n via T.campTravel, every 30 s max), that fire takes main + 5
  (sorted names), the rest go to the other fire. Today: island 1 = main, FY2, LG, PINKY, Seat, Papi; island 2 =
  Gray, Spiked, autofarmcash0, trashgame6o9. Off: SAB_TEAM_CAMPPLAN=false. After the campfire goHome brings them back.
- CampfireCall module: Seats=6 (boost caps at 6 campers, +300%), Cooldown 120. Not yet seen live in a campfire.
- teamtests: camp_plan (470 pass); peers in world() now carry home=.

## Dec 14 02:20 - team v83 (0eaeaf6): back to the private server, 6 accounts
- The user: runs 6 accounts now - o_oFlame3, FlamedYou2, Lightning_God121, trashgame6o9, PINKYSAYSG,
  Trashgame6o9o (the 6 with the highest income) - all in his private server "Dee's server" (members
  include PINKYSAYSG, trashgame6o9, Spiked); no guild Islands.
- v83: G.SAB_TEAM_HOME (default private). islandsTick -> T.privateTick: outside a private server it keeps
  farming and flags it (T.isl.msg, status srv=public/islands/private, a log line every 10 min); nothing
  teleports (scripts can't join a private server). freezeStep: no Teleport in private mode (would land
  public) - notes "needs a manual rejoin". islandsBack off. Camp plan (campIsland/campTravel) only in the
  Islands place; in the main place CF uses the root NightSeats as before.
- Not deployed live (all accounts offline); altboot loads dev at the next join.
- Tests 476 (private_home; old Islands tests set SAB_TEAM_HOME="islands").

## Dec 14 02:30 - team v84 (bf829f5): 15 FPS everywhere, GHOST: FULL everywhere
- The user: "set ghost mode for like everything, not just helps only ... all accounts" and "raise all
  accounts fps cap to 15fps" (6 accounts ran at 15 before).
- T.fpsTick: every account (main too) PF.cap(T.FPS = SAB_TEAM_FPS or 15).
- T.ghostTick: PF.setGhost(2) (CFG.Ghost) on every account; T.ghostHooks wraps PF.pinTick (same pin and
  the character > 10 studs from where the pin put it last frame = team.lua teleported it -> PF.unpin(true),
  no snap back, T.gh.released++) and PF.parkTick (waits 8 s after such a release, and during a pet trade /
  Limited run). Watch live: T.gh.released counts, gives/lever/campfire still work. Off: SAB_TEAM_GHOST=false.
- Not deployed live (accounts offline): loads at the next join. Tests 484 (ghost_fps).

## Dec 14 03:00 - audit (3 agents) -> team v85 07da702, v86 94be8b3, v87 5ac2676 (not live yet, load at next join)
- v85: goal buys / main feeder buy need cash (unknown price = no buy); ghost no park within 8 s of a lever
  pull (T.dp.lastAt); guild give/buy quests leave rolling to the Derby pulls.
- v86: T.noRejoin (S.rejoining + CFG.Rejoin off, PF.rejoinSame only notes; a failed teleport had re-armed
  CHURN's rejoin -> public); T.runGuard (CHURN running again after 4 min paused by a team job; not on
  user STOP / Limited / trade); CF.sit walks to workspace.NightCampfire in the main place; wrap stream +
  stallStep HttpGet in threads with timeouts; strip sweep only rechecks seen sounds.
- v87: T.claimLimitRank (alts claim Christmas pass rank 20 -> main; claimEndsAt Dec 30 08:00 UTC);
  snowPlan best value per pull, potion only after DailyBoostEndsAt, SAB_TEAM_SNOWPLAN override;
  Carnival wrapped last (SAB_TEAM_WRAPCARNIVAL=false off).
- Open (user decisions / live checks): Mooncakes to the main while its stack has room (~30-50x more income
  there); main snowflakes potions vs Golden Pulls; buy quests (elf shelves, pass buy8, guild buy) stall under
  best-only; gives to a parked (ghost) receiver; crate window on an unticked pad crate; first campfire in the
  private server; Advent catch-up / door 25; presents Dec 25; offline earnings retry.
- Main froze Dec 13 03:44 (all Lua silent, no stall file): client or executor, not explainable in-game.

## Dec 14 02:55 - team v88 (6f9ff82): the user's decisions
- Mooncakes: unchanged - alts wax their own, pass to the main only when all their stations are full.
- Snowflakes: main = every shop decoration first (T.decorPick: reward kind/id "decor", not in state owned/
  bought, cheapest first; refusals not retried) then cash potions; alts = Golden Pulls. Needs a live look at
  the ChristmasAction "state" shape and the decor ids. Off: SAB_TEAM_SNOWDECOR=false.
- Elf shelves (buy 10): leave as is (no buy-and-sell for quests).
- Ghost: T.rollingNow (alt Derby pulls / AutoRollOn / main CFG.AutoRoll) -> no parking, PF.parkHome false
  (after a ghost help it comes up). Helps still hidden. Off: SAB_TEAM_GHOSTROLL=false. Tests 529.

## Dec 14 14:30 - team v91 2bbfc85, v92 376f82c
- v90 glaze slot was WRONG and is removed (v92). The user: when a wax finishes glazed into a full stack, the
  game itself puts it in and moves the worst butter to storage - so storage only ever holds plain ones
  (displaced or plain finishes); 177 plain stored Mooncakes on the main was no evidence of missed glazes.
  Team switching was verified live (glaze team 45 s before each finish). Glazed share = stack count only.
- v91: best tier OFF by default (SAB_TEAM_BESTTIER=true for v70): alts keep only the Mooncake (+ index
  needs, Limiteds); held Kiwi/Guava/Fruit Pop/Panna Cotta are sold (SellJunk). Alts' stacks Dec 14: ~55-93
  Mooncakes, 48-65 Fruit Pop, some Guava.
- Derby by key (Birdie uwu, week): main r=14896 vs alts ~18.1-18.4k (main lost rolls to the Dec 13 freeze
  and its own jobs); h ~4.3-4.9k all.
- The user asks to be consulted before acting on findings (Dec 14 14:23).

## Dec 14 14:45 - team v93 d26c9f7: the main waxes its own Mooncakes first (the user: "established for a while")
- Bug: Mooncake loop - the main gave Mooncakes to alts with 0 free stations to "hold" (v43 pickAlt fallback),
  they passed them back to the main (takerFor: main has free stations). Fixed: pickAlt only alts with a free
  station (SAB_TEAM_ALTHOLD=true = v43); mainTick mainFirst always in best-only (SAB_TEAM_MAINFEEDFIRST=true =
  old alts-first order). After deploy: no alt gives, main filled its stations and holds/rolls on.
- Rules now: main waxes every Mooncake while a station is free (glazes replace plain); alts keep Mooncakes,
  pass only with all their stations full (main first if it has a free station); non-Mooncakes sold.

## Dec 14 15:30 - team v94 9002104: butter-gift reveal blocked (the user: white screen on the receiver)
- T.giftHooks: game GiftReceived listener (GiftRevealHandler, found by debug.info/getfenv script name) Disabled via getconnections; MainGui.GiftRevealGui Visible hooked -> false. Live: blocked 1 on all 6, main hid 3 queued reveals. Off: SAB_TEAM_GIFTANIM=true.

## Dec 24 06:45 - Update 11 review (7 agents) -> team v96/v97 (4254c1fa3731ac9694aa9ac795989bf5d87e6a91), CHURN v39, altboot v2
- Game: Update 11 (Dec 19): Sleepover tier, best = FrostedAnimalCookieButter (SHOWN in game as "Rainbow Belt Butter";
  "Frosted Animal Cookie" on screen is SmoresButter, 4th best). It rolls only after a first Sleepover butter is in the stack.
- Fixed: Advent doors on alts (st.reachable is only the 20-door butter); Robux closers never attached (identity 2 -> own
  thread at 8; NR.on should read 5); main gave its best away with free stations; twin-team re-equip loop (TM.current prefer);
  Derby team right after joining; double give (T.giving); decoration ownership (state.state); 15 FPS cap re-applied from the real rate.
- New (free only): T.x11Tick (presents convert/openAll, WrappingAction start, DiceAction roll), T.boostTick (UseBoost id, count),
  T.SOCIAL (FlamedYou2 Boba Axolotl, Lightning_God121 Elephant for the whole server). Main keeps dice/presents to Jan 2 06:00 UTC
  (SAB_TEAM_XMAS_MAINNOW=true = now).
- Guild: o_oFlame3 is Captain (head) of Dawg, Lv 10, again. The user lifted the save-points rule (Dec 24 06:16). T.guildBank rewritten;
  T.BANK_GO=false until he OKs the plan: Glaze 2 + Luck 2 (6000 each; bank 4579 + 7421 donated), then save for the Lv 12 tier-3 upgrades.
- Autoexec on his PC has only the bridge line (the farm does not start by itself after a rejoin).
- Deadlines: door 25 Dec 25 00:00 UTC; presents Dec 25 19:00 UTC; Derby ends Dec 26 02:00 UTC; pass claims Dec 30 08:00 UTC; event Jan 4 00:00 UTC.
- Tests: team 565, CHURN 820.

## Dec 24 06:55 - team v98 (11d1c8e): guild upgrades on, planned order; the main plays its dice too
- The user OK'd the guild spending (06:47). Glaze 2 bought (6000; 1331 donated by trashgame6o9). Bank 0, ours 7656.
- T.BANK_PLAN: glaze2, money3, wax3, glaze3 (12k each, Lv 12), money4, wax4, glaze4 (24k, Lv 16), money5, wax5 (48k, Lv 20),
  luck2, luck3, glaze5, luck4, luck5. Luck last: accounts have ~15 luck rolls a pull (LuckRange 11-15), Luck 2 adds 0.025.
  Points stay with the accounts until the gate is open and the pool covers the step.
- Autoexec on his PC now: "SAB bridge.luau" (kept) + "SAB farm.luau" (retry loader for dev/altboot.lua). Not seen live yet: check at the next rejoin.

## Dec 24 16:40 - team v100, CHURN v40 (6d2685c) live on all six
- In: v99 boost card/policy; campfire rolls past crates while seated (SAB_CAMP_CRATES); T.cardTick (Derby/week cards on hidden-menu alts);
  FasterWax from 14 waxes; donate only while one of ours is Captain (gcap); T.userStop (window STOP holds); T.RUNSOON 25 s;
  claimAll with empty hands; Christmas pass status; retired peers hidden. Tests: team 600, CHURN 824.
- Not in, user's decision: main asks the guild for the best butter (/tmp/teamrev/3), alts' best butters to the main, promo codes, main standing up at the fire (campWork).
- Advent catch-up = Robux product 3740822477, 49 R$ a door (measured). Alts have 16 doors (trashgame6o9 17): with door 25 still 3 (2) short of the
  Gingerbread House (MultBest x1 = one best butter). Main 19: door 25 is its 20th, free. The farm never calls "catchup".
- Measured: guild XP ~920/h over 9.4 h (not 1440), so Lv 12 about 4-5 days away. Main income 1.4e26 -> 1.43e27 since the morning, stack full of the best.
- Open: the reviews of the game's roll/wax code and of CHURN stopped at the usage limit (07:40).

## Dec 24 17:15 - team v101, CHURN v41 (75236ac) live on all six
- TM.lead (glaze team at most 20 s ahead, SAB_GLAZELEAD), T.derbyPull waits for the lever by frame (SAB_TEAM_FASTPULL), S.farmLoop watchdog
  (SAB_LOOPDOG), wax team during the buy (SAB_EARLYWAX), mainFuse clock. Tests: CHURN 841, team 605.
- Measured: the lever's "ready" time is mostly the server round trip (median 0.39-0.41 s before and after): fast pull gives ~2-5%, not 15-20%.
  17:00 fire: the main rolled 36.5/min seated (was 0): the campfire crate fix works.
- OPEN: Lua heap on alts ~10.5 h in the server 520-720 MB (main 220, trashgame6o9 fresh 105-129): ~40 MB/h, cause not found, survives a
  reload, a rejoin clears it. Next test: one alt with SAB_TEAM_DERBYPULL=false for a night.

## Dec 24 18:10 - team v102, CHURN v42 (479b8f9); the user closed the laptop at ~18:07 (all clients closed)
- v102: alts' Derby team has a Huge Eagle (SAB_TEAM_EAGLE), T.goldTick (main's Golden Pulls by hand, SAB_TEAM_GOLD), TM.placeTeam (SAB_GLAZEPLACE).
- PENDING at the close: the main had 20 Advent doors, butterReady=true, Gingerbread House NOT claimed yet, and a ChristmasTreeButter in hand
  (from FlamedYou2's pass rank 20). Check both first after the rejoin (dev/probes/advbutter.lua). All six opened door 25.
- TEST not finished: SAB_GLAZEPLACE (glaze team while PLACING) was on only in memory for o_oFlame3 + trashgame6o9 (4 placements: main 17:55, 17:59;
  trashgame6o9 17:52, 17:58). Why: 16:41-17:41 only 3 of 71 finishes with the glaze team on came out glazed. Set it again after the rejoin
  (dev/probes/glazeplace_test.lua); 4+ glazed of 20 = make it the default.
- First real test of the autoexec pair is the next join.

## Dec 25 07:50 - team v107, CHURN v44 (9df4ad8) live on all six; Christmas morning, 6 agents
- Autoexec pair works (farm up by itself after the 06:38 rejoin). Gingerbread House claimed, 5 Christmas Trees + 4 Gingerbread Houses on the main.
- GAME PATCH overnight (fresh code in dev/game/dec25_data): presents open since Dec 24 22:01 (ReplicatedStorage.PresentsOpenAt), PresentAction "open","free",1
  -> result.prizes (a butter, comes into the HAND) or result.rewards. Free: 12% best butter, 4% Gingerbread House, 1.5% Tree... T.openPresents.
- GLAZE, measured (151 short waxes): rolled when the butter LANDS ON THE STACK, ~3 s after the station clears: glaze team on then 28/78, off 2/73.
  TM.lead 4 s, TM.tail 7 s, counts read after 6 s. (Dec 24's "3 of 71" was read too early.)
- Mission control (ALTS tab), problem detector, out/health.txt (dev/bridge/health.sh), SAB/stats/*.csv, "I'm closing the laptop" button
  (T.goOffline, SAB/going_offline.txt) with away pets (T.awayWear), leftover game panels closed (T.panelTick).
- Golden Pull run fixed (T.gold.run); hold for Saturday's tier (T.tierSoon, from 36 h before Sat 12:00): potions, main's Golden Pulls, Snowflakes for them.
- Shared pets: T.SOCIAL = Trashgame6o9o Boba, Lightning_God121 Elephant, PINKYSAYSG Goldfish; FU.plan counts shared boosts (T.shr).
- Income model (exact): stack/3 x money tier x VIP x pets x Boba 1.175 x guild 1.14 x index x friends 1.25 x snow x potion x fire 4.
- Derby 07:29: Dawg 200,993 at ~300/min; LOHO 291,484 at ~42/min; ends 20:00. Guild Weekly Cash #121, #100 at 1.83e32 (~15:00 at this rate).
- USER'S DECISIONS open (dev/pending): derbywax.diff (cheap Legendaries on idle stations, breaks best-only), finish_wax.diff (270 Guild Points,
  prompt becomes Robux without a free one), phone alerts, night FPS 10, best butters of alts to the main, main asks the guild, promo codes.
- Memory growth on alts: agent still on it.

## Dec 25 08:15 - team v108 (b0ee436) live on all six
- REGRESSION of v101 found and fixed: T.derbyPull's look at the hands also stopped T.holdPullStep, so alts with every station busy did not pull at all
  (seen 07:44-07:57; also possible Dec 24 evening). holdPullStep now calls T.derbyPull(true). After: 41-46 rolls/min on all six.
- MEMORY LEAK found: ReplicatedStorage.Packages.ExpressivePrompts (Seam) keeps every prompt it ever showed (~8 KB each; alts 80-140 a minute).
  T.promptTick prunes once a minute, pop-ups off on alts with 3D off; muted sounds unloaded. Total memory 08:00 -> 08:11: 545-715 MB -> 217-355 MB.

## Dec 25 15:10 - PAUSED by the user (laptop off). Derby waxes = team v109, NOT live
- User's OK (14:42) to build it: full alts set stations aside for Legendary waxes when the Derby needs it. sab-farm branch wip-v109 (24251cc), tests dev/pending/teamtests_v109.lua (948 pass; copy over dev/build/teamtests.lua when merging). dev = v108 is what loads at the rejoin.
- Reviews of the butter flow and the tests are merged. The Derby decision simulation was stopped half way (dev/pending/dwsim).
- Canary on FlamedYou2 14:54-15:09 (first version, by hand 6 stations): 45 pulls/min as before, glaze team not triggered, 2-3 waxed, full of helps in 7 s; stations free up slowly.
- Next: finish the simulation (T.derbyWaxNeed), canary 24251cc on FlamedYou2 (getgenv().SAB_TEAM_DERBYWAX=6), then merge to dev and load on all six with the switch nil. The main needs it too (it is what makes it skip helping these waxes).
- 15:09 standings: LOHO 311,779, Dawg 295,731, BIG DAWGS 293,571. Ends 20:00. No Finish Wax from Guild Points; phone alerts left for now (user 14:31).

## Dec 25 18:35 - team v109 (c5d75d9) live on all six: Derby waxes
- WHAT: alts whose stack is full of the best set 3-8 stations aside for LEGENDARY waxes (lowest rarity over the 600 s help minimum; Epic 375 s earns nothing) when the Derby needs it.
  T.derbyWaxNeed: last 6 h (sooner if 6 h is not enough), top 2 at risk and reachable, or second safe and first reachable (SAB_TEAM_DERBYFIRST=false: top 2 only). Rechecked every 30 s; 90 min of pace in getgenv().SAB_DERBYHIST.
- Set-aside stations are invisible to freeStations(): the best-butter logic runs as with all stations busy. T.freeFor(name): quest/index butters may use them.
- MAIN (user 18:14: "i dont mind if the main also has to hop on"): only idle stations, 4 at most, two always kept free (T.derbyWaxRoom), SAB_TEAM_DERBYMAIN=false off. Tested in the harness only: live it had 24/24 on best butters.
- Switches: SAB_TEAM_DERBYWAX=false off, =N by hand. Numbers live (FlamedYou2, 6 stations): 273-281 s a wax, 3 helps each, 35 rolls/min against 28-45 on the other alts.
- Tests 979 pass. Simulation dev/build/dwsim: `NF=1 texlua sim.lua new.lua 60 1` (NF = without the first-place goal).
- 18:32 decision: off (first place by ~8,000 without it). User: no Finish Wax from Guild Points, no phone alerts for now.
- OPEN (old, not from v109): during the daily stack/rare quests every rarity is ticked; with all stations busy the pad waits 60 s ("the pad was stuck") a few times per alt. Not fixed, told the user.

## Dec 25 19:20 - team v110 (d2a9e04) live on all six
- FIXED (user 18:43 "fix everything"): (1) since v101 T.derbyPull asked T.rollWanted with full hands too: a held butter + a ticked one on the pad = no pull for up to 60 s (PINKYSAYSG 36% of its time blocked, 26.8 rolls/min). T.rollWanted(holding): with full hands only a Limited stops the pulls, or a best butter for 8 s when somebody can take the held one.
  (2) quest butters are no longer bought / waited for with every station busy (T.indexMisses: the index ones still are). (3) guild stack quests wax only rarities up to Legendary and only as many as missing (T.questShort); a rare quest gets none: a finished BEST butter counts for it (seen live 19:14:11 -> rare 3 to 2). (4) a rare quest's freed slots are cleared of lesser butters (before: it could block itself until the reset).
- After: all alts 45-46 rolls/min, 0% blocked. Switches: SAB_TEAM_PADFIX=false, SAB_TEAM_QUESTSLOW=true. Tests 1008 pass.
- The 10:20-11:10 slowdown of Dec 25 (6-8 pulls/min on all) fits (1): every stack full, every station busy. Not proven.
- The main at 17-18 rolls/min with its stations full is by design (v57 note: income pets on, no roll speed; same before v110).
- Derby 19:16: Dawg 324,024, LOHO 322,784. v109 rule still off (first by ~14,000 without it).

## Dec 26 04:27 - team v111 (8177f03) live on all six
- User 04:02: the main gets up at the campfire for a best butter on the pad, waxes it, sits down again: T.campTrip (from T.holdPullLoop). Tried by hand at 04:05:34: 4.0 s, seat lost counter untouched. Its own first run is not seen yet (needs a station free during a fire). Off: SAB_TEAM_CAMPTRIP=false. Tests 1029 pass.
- Last week's Derby: Dawg 1st, 342,526 points, now Honey league. New one ends Fri Jan 1 20:00.
- Global Derby top (ClanRequest "gw","top"; probe derby_top.lua) 04:24: 1 BXLeir183 126,276 (482/min), 2 Midnight Meadows 121,850 (507), 3 sugarmoon 84,851 (306), 4 BUNNY$ 83,884 (192), 5 Sweet Eclair 81,155 (343), 6 Ponyverse 81,130 (199); Dawg 19th 24,578 (326). Averages since Fri 20:00: 250/241/168/166/161.
- Christmas Party Butter ("Shop" in the index) = 2,499 Robux product, no guild or league condition (user asked).

## Dec 26 05:33 - team v112 (868f31b) live on all six: all in for Derby points until 12:00
- User 05:05: Legendary waxes on alts AND main, "just farm derby points as much as we can until the admin abuse", then back to normal. File SAB/team_derbymax.txt "until=1798308000" (12:00 Edmonton); ends by itself, also over a rejoin; T.setDerbyMax(0) stops it.
- In the mode: every freed station waxes a helpable butter (Legendary; slower ones only with 4+ free), no new best butters, no glaze pets, no campfire, main on its roll-speed team (18 -> 44-57 rolls/min).
- Points: 330-345/min before (no campfire in it), 501/min at 05:32 (79-89 per account). More to come as the best butters still waxing (alts up to ~5 h, main ~2 h) free their stations.
- CORRECTION: a Legendary takes ~270 s only when head start hits (50% chance, half the wax skipped), else ~935 s; about 10 min on average. The 273-281 s of Dec 25 counted only finished (quick) ones. T.DW_PER = 280 is therefore too high for T.derbyWaxNeed - look at it again.
- v111 campfire trips worked by themselves at 05:00 (4 trips, 2-4 s).
- 06:00: report to the user (scheduled message).

## Dec 26 15:18-16:00 - team v113: a fixed share of the stations for Derby points; game update 1522
- User 15:18: Legendaries on ALL accounts (a floor, or whatever is best - left to me), rest best butter only, goal #1 on the GLOBAL Derby list. Live since 15:36, SHA 0fcf7e7. File `SAB/team_derbyshare.txt` = `alt=12 main=6 altfull=18 mainfull=12 until=1798855200` (Jan 1 20:00; altfull/mainfull once that stack is full). Change: `T.setDerbyShare({alt=,main=,altfull=,mainfull=,till=})` on one account; off: `T.setDerbyShare(nil)`; one account: `SAB_TEAM_DERBYSHARE=false`.
- How: T.derbyShareN / T.shareBest / T.shareApply; alts not full now run with NoWax + WaxOk while the share is on; best ones are picked up only with a share-free station here or for an account that has one; main keeps its roll team (TM.allBusy false) and AutoIndex on. Stations convert as their waxes end (15:41: 8 of 66 in 15 min, 29 in 90 min, all in ~4 h).
- Measured: this morning's all-in = 854/min average, ~1,010/min once converted (10:00-11:58), not the ~600 said at 06:00. ~4.4-5.5 points a minute per Legendary station (so DW_PER = 280/h is about right - the older "too high" note is wrong).
- Estimates for alt/main: 6/6 ~450, 12/6 ~590-665, 18/12 ~828, 24/6 ~845. Rivals ~460-670/min. If 12/6 does not gain once warm (~20:00): raise the alts to 18.
- User 15:42: ONE guild-point Finish Wax per account, by hand, on the longest wax; NOT automatic. Done 15:54 (/tmp/fw4.lua -> dev/probes/finishwax_once.lua): bought on 4 (120 points each), FlamedYou2 and PINKYSAYSG had an unused one. The credit is NOT in FinishCredits: the server writes "Free Finish Wax" on the station's button; press only then (else it is a Robux offer).
- Update 1522 (copy /home/claude/game_1522, not in the repo): tier Snack Run, BEST = Fire Noodles (11 h); Derby rules unchanged; guild upgrades 1-2 cheaper (refund to the bank), Money/Wax/Glaze/Luck all at 2, level 3 needs guild Lv 12 (we: 11); Christmas pass has bonus prizes every 400 canes after rank 20.
- FOUND, NOT DONE (needs the user's OK): (a) alts never claim the pass bonus prizes (8 waiting; ChristmasPassAction "claimBonusPrize"); (b) T.SOCIAL still makes Trashgame6o9o wear the Boba, Swan replaced it; (c) T.shareTick counts the main's Triceratops (wax team, seconds) as shared for 15 min, so alts leave their own Head Start pet out (50% instead of 67.5%); (d) alts could wear a wax-speed pet while best ones wax; (e) T.derbyWaxNeed only sees our race, not the global list; (f) no claim when several alts give to the main at once.

## Dec 26 16:13-17:00 - team v114: alts all in once full, the main always glazes, pets, pass prizes, Gingerbread
- User 16:13 (standing rules): alts split while their stack fills, ALL stations for Derby points once full of the best (FlamedYou2 may keep a handful for glazes); "THIS RULE IS ONLY FOR ALTS"; the MAIN NEVER STOPS GLAZE FARMING unless he says so in a message; it may give more stations to the Derby.
- Live since 16:54, SHA d624869. `SAB/team_derbyshare.txt`: `alt=12 main=10 altfull=24 mainfull=12 until=1799460000 FlamedYou2full=20` (Jan 8 20:00; a new tier puts alts back to 12). Set with T.setDerbyShare({..., names={FlamedYou2full=20}}) - without `names` FlamedYou2's number is lost. Code floor T.DS_MAINGLAZE = 6. The all-in file is ignored by the main without `main=1`.
- "Full" for an alt counts the best ones waxing. All in (T.shareAll): no best ones bought for others, none asked for, no rare-quest slots.
- Pets: a head start seen from others no longer counts as shared (it was Lightning's Triceratops, seen for seconds; the others left theirs out: 50% instead of 67.5%); Huge Snail for an Eagle while 3+ long waxes run (off at 1); Trashgame6o9o shares the Swan (T.SOCIAL).
- MISTAKE: Trashgame6o9o's Huge Boba Axolotl was sold 16:52. T.PETKEEP protects it, but the sell list is made by the MAIN, which was still on v113: for pet changes load the main first, or `hold`.
- Christmas pass bonus prizes: alts claim them (8 claimed). Wrapping already ran at 300/300 a day on all six; main wrapped 106 plain Mooncakes extra for the free Huge Reindeer (claimed 16:5x). In the workshop the first request often answers "Go to the Wrapping Table": wait 2-3 s, and T.home.at must be held off or T.goHome pulls it back.
- Gingerbread: Golden Pulls wait for the Jan 2 update (T.snowHold), also the alts' 5,000 prize; main: Snowy Pines (2,000), then pulls; a decoration out of reach is skipped (T.snowReach). Shop closes Jan 3 18:00.
- Facts: a helped Legendary = 43 points (36 + 3 stack + 4 rare); the 600 s minimum uses the base time; main station ~7.7/min, alt ~5; glaze chance per finish on the main 25 of 71; #1 needs ~575-710/min average.
- Open (asked): regular Polar Bear per alt (+15% wax speed, est. +35/min now, +70 when full; $6B in-game; needs an adopt/keep exception); main to 16 Derby stations once ~80% glazed.
- Standings 16:58: BXLeir183 590,468; Midnight Meadows 560,084; L0CKED IN 477,537; Dawg 474,927 (~455/min, 265 before the split).

## Dec 26 19:30-20:26 - team v115-v117: Huge Polar Bears, no campfire, guild-wide pets, idle stations lent to Legendaries
- User 19:30: Polar Bears for the alts, HUGE, fused on the main; alts skip the campfire, the main only if worth it (my call: not - nobody goes while the share runs, T.campSkip). 19:42: any pets needed may be farmed, but ALWAYS the Huge version. 19:44: use guild-wide pets well; priority Derby, while the main gets its best butters and glazes. 19:44: check a bit more often and fix what is wrong.
- Live: v117, SHA 7ab6bec (20:14). PETGOALS.PolarBear = 1 on every account: 0 -> 6 Huge in ~50 min (wish x5; each pen Bear can be adopted by all six). Copies no longer count against the main's pet room. PETKEEP: Huge Boba, Huge Capybara never auto-sold.
- T.shortBonus: wax speed counts for the teams worn (12 stations 1.2, 24: 2). Main farm team: Whale, Eagle, 2 Capybara, Bear + Kitsune (finds short) or Snail (stations full).
- Shared pets: only the best of a kind counts. Givers: Lightning Elephant, PINKYSAYSG Goldfish, Trashgame6o9o Swan; second givers once THEIR stack is full (T.SOCIALFULL): FlamedYou2 Elephant, trashgame6o9 Swan.
- T.flexExtra (v117): with the faster waxes best butters are found slower (alts ~0.44% of rolls, ~9.5/h) than finished (~11/h): 7 of 14 best stations stood empty on the main, 2-5 on alts. Idle ones wax Legendaries, 2 stay free (main 3; main never above 18). T.findsShort switches Snail <-> luck pets, at most every 15 min. D.base = the file's number, D.n = with the lent ones. Off: SAB_TEAM_FLEX=false.
- Dead ends: PetSlotEarned ("discover 10 pets") is never granted (all have 20+, false); pet index rows only give cash (main has them).
- Potions are no longer kept for the campfire while the share runs (used at >= 80% best).
- Pace 19:48-20:26: Dawg ~900/min, BXLeir183 598, Midnight Meadows 547, L0CKED IN 241. Global 20:25:53: 721,273 / 676,030 / Dawg 620,584 (race 622,978) / 540,163 / 487,709.
- 18:00 reset went through: wrap 300/300 on all six, guild quests all done.
- Open: main to 16 Derby stations once ~80% glazed (lending covers part of it).

## Dec 26 20:31-20:40 - team v118: no pet farming any more
- User 20:31: "stop farming for any more pets on all accounts now ... Only farm huge pets for what's necessary for our accounts". Replaces the open-ended Cosmic flow of Dec 10. Live: v118, SHA 18a6a2a. A pet is adopted / wished only while an account misses one of its own teams' Huges (econ.wanted from the shortfalls alone); nothing owned is sold for it. Old flow: SAB_TEAM_PETSTOCK = true. Checked: nothing ticked or wished on all six.
- 20:35: the main's stack is full of Fire Noodles (150/150); it went to 12 Derby / 12 glaze stations by itself.
- 20:39: BXLeir183 729,585; Midnight Meadows 683,250; Dawg 631,847; L0CKED IN 544,313.

## Dec 27 15:31-17:30 - full review, team v119/v120, CHURN v45 (new menu)
User: "check absolutely all the functionality ... make the looks of it better ... still looks outdated and the texts seem small".
- **team v119** (53ef1c7): altTick reads the guild state before it clears Targets (a best butter in hand could be sold); no Huge pet is ever auto-sold; `T.giveClaim` (one giver per receiver, SAB/team_giveto_<name>.txt); index butters are not rolled past when the share has no free station; update hold uses the game's `AdminAbuseClient.NextStartsAt` (next show Wed Dec 30 19:00) as well as Saturday 12:00; a Derby wax tier that stepped up steps back after 30 min; failed guild call retried after 10 s.
- **team v120 / CHURN v45** (ffa6d2a): new window from dev/uiview/design/spec.md: sidebar, 8 pages, 760x540 + Compact/Large, phone layout, mini bar, toasts. X hides (no kill); Shut down = end of Settings, two taps. `U.managed(b, reason)` locks what team.lua sets; after Stop ghost/fps/menus unlock. Taps are saved by themselves. `PF.memReal` = sum of the memory tags (the old number is capped at 768 MB by something trimming RAM outside the farm); shown only, nothing acts on it. Main and PINKYSAYSG grow ~0.6-0.7 GB/h in the "Internal" tag, cause unknown.
- bridge.lua: a 401/404 at the hello no longer ends it.
- Tests: farm 974, team 1283. Live check: dev/uiview/dump.lua + render.py; dev/probes/ui_function_check.lua, quick_check.lua.
- Open: relaxed mode until Fri Jan 1 20:00 (asked 15:22, no answer); 10,086 Guild Points wait for level 16 (Luck 3 for 12,000 is allowed now); on update day the main starts no new glaze waxes until the first new butter has waxed.
- 17:45, the user: "Keep the farm as it is ... go offline and come online sometimes js to do guild quests ... leave the settings as they are. Only thing u should do is check that everything is doing well". No relaxed mode. All six healthy at 17:46 (6/6 guild quests, 5/5 event quests, 0 problems, 31-39 rolls/min). One check a day after the 18:00 reset.
- Dec 28 15:45, the user: "stop any scheduled checks ill tell u if any are needed": no CHURN check is scheduled any more; do not set new ones unasked. 15:54: Dawg 1,873,229 (4th worldwide), BXLeir183 2,200,945 (avg 549/min since Dec 27 17:30), Midnight Meadows 2,037,620, L0CKED IN 1,894,063. Ours ~970/min over ~16 h online. Alts' stacks full (150), all their stations on Derby. Main's "Internal" memory tag 12.6 GB after 11.8 h (others ~1.2): cause still unknown, a rejoin resets it.

## Dec 28 17:21 - team v121: clients close themselves, Real reopens them (built offline, NOT armed, not tested live)
User: Real's account groups take a private server link and Real relaunches a client that went away (not one killed with its own kill button). "js need u to figure out a way to close the clients so it can auto relaunch. I'll let u know when I load up the accounts and renewed the executor key".
- `T.reopenLoop` (every 5 s): Roblox's Disconnected box (codes 256-299) or a server silent for 3 checks, for 60 s + 20 s per account in order, internet working -> `T.closeMe` = game:Shutdown(). Memory (PF.memReal) >= 8 GB: only with empty hands, no trade/show/campfire, once an hour, one account at a time, and only when every earlier self-closing came back within 10 min. Max 3 closings an hour. Never after STOP / Get ready, codes 264/273 (opened elsewhere), or a kick text about bans/cheating. After a reopening alone among strangers for 3 min: farm stopped there.
- Armed by SAB/team_reopen.txt `on=1 gb=8` (one file for all accounts).
- **When he says the accounts are up:** all on v121? -> dev/probes/reopen_test.lua on ONE alt (trashgame6o9) -> does Real open it, same server (who.sh job id), farm running? reopen_status.lua shows "back after N s". If game:Shutdown() is blocked, status says so. Then reopen_arm.lua on the main. Undo: reopen_disarm.lua.
- Free key: a client reopened after the key ran out probably comes back without the farm.

## Dec 28 23:10 - Dec 29 00:45 - relaunch (team v122), pets and speed (team v124, CHURN v46, dev 7c21bf9)
- **Relaunch, live:** Real reopened Trashgame6o9o in the private server with the farm running once its old PROCESS was gone. game:Shutdown() only goes to Roblox's home screen. So the farm (T.closeMe) asks a helper on the laptop: dev/closer/"CHURN closer.cmd" (sent to the user; NOT started yet by 00:45), protocol in dev/closer/CONTRACT.md + the changes in the file header. Farm writes SAB/closer/alive_<pid>.txt, works live. **Not armed** (SAB/team_reopen.txt).
  **Next, when he has started it:** closer_status.lua (helper.txt fresh? look.txt: ours=yes and udp>0 for the living, udp for the stuck one, pid 3080 = trashgame6o9 at Join Error 529) -> close the stuck one by writing SAB/closer/close_3080.txt -> does it come back? -> reopen_arm.lua.
- **Pets (user: Elephants vs Polar Bears):** only the best shared pet of a kind counts (0.35 with two worn); Bear and Elephant multiply; a wax's time follows the pets worn NOW, head start counts only at placing. Fixed: Lightning_God121 swapped its Elephant for an Eagle (score 0.202 vs 0.2) -> bonus 0.3, both givers wear it all the time now; the main reads the givers' PetsData; glaze pets no longer for Derby Mythics after a reload; the main leaves the Bear out (its Legendaries were 519 s < 600 = no help, so it did Mythics).
- **CHURN v46:** each kind of button remembers its own way (hold/zap), 0.4 s after a far jump: butter in hand 1.62 s -> 0.84 s.
- **T.shareBest:** full alts bring the main a Fire Noodles when it has 2+ empty stations.
- Open, his decision: guild quests cannot reach 6/6 while all alts are full (rare = five Cat Cafe waxes per alt cost ~6k Derby points each; gift quests find no receiver); more Derby stations on the main (all 130 Fire Noodles in its stack are glazed already). Untested idea: one permanent Triceratops giver (+30/min).

## Dec 29 01:03-02:00 - reopening ARMED, team v127 (dev e433a85), quest lane
- CHURN closer runs on the laptop (started 01:00); look.txt: ours=yes and udp=7 for living clients, udp=0 for a hung/kicked one. Armed 01:11 (gb=8). trashgame6o9's Join Error window: closed 01:05:03, farming again ~01:05:35.
- A window ended while still in the game leaves a ghost in the server (6 places) -> "Server is full - Please rejoin (267)". v125: T.closeMe leaves first (leaving_<pid>.txt + game:Shutdown()), another account asks the helper 12 s later (T.leaverStep). Live: 59 s from closing to farming. altboot watches for the Disconnected box until the farm is up (max 6 an hour).
- v127 T.unattachedStep (user 01:38: Real sometimes does not attach): the lead account closes a Real window without a farm after 2.5 min (5 min when boot_<pid>.txt shows the boot script ran), max 4 in 30 min. Tested offline only.
- v126: nine fixes from the conflict audit (/tmp/conflicts): arUnstick compares butters not names, giveClaim loser waits 5 s, limPause respected everywhere, etc.
- Stall trace: alts never stand still. FLEXKEEP main 3 -> 1, no crates during the share, dwRetick on WaxingCount. NOT done (small or a matter of taste): Confirm 0.35 -> 0.1 s, glaze tail 5 s, no helps while buying, alts collect every 600 s.
- Quest lane (T.ql*, SAB_TEAM_QUESTLANE=false = off, _MAX = 8000 points per account and day): log lines "TEAM QUEST LANE". Main unknown: does a landing Sleepover / Cat Cafe count (questSlots opens a place 5 min before)? Check progress at the first landings (afternoon Dec 29).
- User asked for checks at 03:00 and 08:30 Dec 29, none after that.

## Dec 29 03:00-03:30 - 3 AM check, team v128 (dev f25ba8f)
- Laptop short of memory at 03:00: main 7.1 GB, 6 fps, alts 10-14 fps, 11 stations free on FlamedYou2. Main reopened with dev/probes/reopen_now.lua (39 s), everybody back to 14-15 fps. **Reopen limit 8 -> 6 GB** (SAB/team_reopen.txt). Main grows 2-2.5 GB/h, PINKYSAYSG ~1 GB/h ("Internal" tag, cause unknown).
- trashgame6o9's window died by itself ~03:02 (nothing in the helper's log); Real had it back at once.
- Quest lane: a station that read empty for a moment in the lag was taken for a landing (68,000 points on the books, lane stopped). v128: gone = 25 s away, no id paid twice, no stack place needed (Tornado Potato landed on a full stack and counted, PINKYSAYSG 1/5; Lightning_God121 done). Books reset by hand on PINKYSAYSG, Trashgame6o9o, trashgame6o9.
- 03:26:41: Dawg 2,284,288 (3rd), BXLeir183 2,588,627, Midnight Meadows 2,356,730.

## Dec 29 08:30 - morning check: all six fine, no further checks scheduled
- Night without gaps in the health reports. Main closed itself at 6.0 GB 05:15:59 and 07:29:17 (back after 35 s). trashgame6o9 was sent away (server full) 05:11:39 and retried by altboot. At 07:29, with the main's second closing, ALL six windows were new ones (only the main's is in the helper's log; cause unknown, Real?), all farming again within about a minute, same server.
- Guild quests 6/6 on five, Trashgame6o9o 5/6 (rare 4/5): the quest lane works.
- 08:31:30: Dawg 2,683,181 (2nd), BXLeir183 2,774,142, Midnight Meadows 2,538,737. Since 03:26: we 1,309/min, BXLeir183 609/min.

## Dec 29 10:44 - check on request, team v129
- ~09:49 the game went to place version 1523 and the server restarted: five accounts were moved to the new server (job f0b36fa8), their farms loaded by themselves. Trashgame6o9o's teleport failed (box 769) and it stood in the dead old server 09:49 - 10:52, about an hour without points.
- Why it did not close itself: T.cutKind returned nil on any failed-teleport box before looking at the missed server answers. v129 (sab-farm d0282e9): from 3 misses on it is a "cut" and the normal reopening takes over. Tests 1466/0. Closed by hand with T.closeMe, back in the common server within ~1 min. The v129 path itself is tested offline only.
- Modules on 1523: StaffWarningConfig is new. Limited list unchanged at 14 names.
