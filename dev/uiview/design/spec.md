# Churn window: design spec

Mock: `mock.html` (opens as the full game screen, the sidebar works; `?page=home&mode=pc|phone|screen`, `&long=1`, `&stopped=1`).
PNGs: every page at 760x540, `*-long.png` = the whole scrolled page, `*-phone.png` at 556x344, `screen.png`, `parts.png` (floating button, mini bar, hint).
Numbers in the mock come from the Dec 27 dumps. **Invented for the mock:** guild place "2nd", "5 best" stations, PINKYSAYSG's problem, the Elephant/Unicorn pet flags.

## 1. Idea
A **stick of butter with the measuring marks of its wrapper** is the one loud thing: the stack progress on Home. Its cut-off slice is also the logo and the floating button. All else is quiet: warm graphite surfaces, no outlines, no gradients, no emoji.

Yellow means only: the active tab's icon, Start (while stopped), progress (stick, account bars, best-butter stations), the logo. **Switches that are on are cream, not yellow.** Never use yellow for text, headings or borders.

## 2. Text size: read this first
Roblox `TextSize` is the height of the whole line, not the CSS em. Measured on the dumps: Builder Sans at N is about 0.83 as wide as Inter at N px, line height exactly N. So today's 8-12 looks like 7-10 px, which is why it feels small. **To match the mock, use the Roblox column, not the CSS one.**

| Token | Use | Mock (CSS) | **Roblox TextSize** | Font |
|---|---|---|---|---|
| title | page title | 20 bold | **24** | BuilderSansBold |
| number | big stats | 22 bold | **26** | BuilderSansBold |
| now | current activity on Home | 16 semibold | **19** | BuilderSansBold |
| section | heading over a group | 15 semibold | **18** | BuilderSansBold |
| body | row titles, tabs, table, buttons, names | 14 medium | **17** | BuilderSansMedium |
| small | subs, chips, segments, activity | 13 | **16** | BuilderSans |
| tiny | column heads, clock times, footnotes | 12 | **15** (the minimum anywhere) | BuilderSans |

Buttons and the active tab: BuilderSansBold. Builder Sans has no SemiBold in `Enum.Font`; Bold replaces it. If the client lacks Builder Sans, use Gotham at the CSS sizes +1. Sentence case everywhere, never `:upper()`. No monospace. Text goes into the label unwrapped with `TextTruncate.AtEnd`; only subs in setting rows may wrap (2 lines).

## 3. Tokens
| Name | Hex | RGB | Use |
|---|---|---|---|
| win | #1C1B19 | 28,27,25 | window, content background |
| side | #161513 | 22,21,19 | sidebar |
| surf | #282723 | 40,39,35 | groups of rows, panels |
| ctl | #36342F | 54,52,47 | neutral button, switch off, active tab, free station |
| ctl2 | #444139 | 68,65,57 | chosen segment/chip, empty tick box, toast, scrollbar |
| well | #171614 | 23,22,20 | text fields, segment track, progress track |
| hair | #312F2B | 49,47,43 | 1 px line between rows inside one surface (the only line in the design) |
| t1 / t2 / t3 | #F6F3EC / #B9B4A8 / #979286 | 246,243,236 / 185,180,168 / 151,146,134 | text / secondary / hints, times |
| butter | #FFD65A | 255,214,90 | the accent |
| butterLow / slice / sliceLow | #E9BC3F / #FFE79A / #F1CD67 | 233,188,63 / 255,231,154 / 241,205,103 | stick only |
| ink | #2B2106 | 43,33,6 | text on butter |
| cream | #A89F89 | 168,159,137 | Derby stations |
| good / warn / bad | #8FD6A0 / #F5AE63 / #F78A7B | 143,214,160 / 245,174,99 / 247,138,123 | dots, problem text, danger text |

Contrast on surf: t1 13.5, t2 7.2, t3 4.8, warn 7.9. Do not dim text below t3.

**Rarity** (10x10 squares, radius 3, next to the rarity heading; never whole names or outlines): Common #B9BEC9, Rare #6AA9FF, Epic #B989FF, Legendary #FFC94A, Mythic #FF6FA5, Celestial #93A9FF, Divine #FF9B57, Dream #E8D58E, Limited #FF6B72, Exotic #5FE0CB, Cosmic #A08FFF. Sugar Rush, Picnic, Dotonbori: keep today's `RC`. Unknown: #B9BEC9.

**Space:** 4, 8, 12, 16, 20. Page side padding 20, gap between groups 12, extra 8 above a section heading, surface padding 16 at the sides.
**Radius:** window 16, surface 12, big button 11, button/tab/field 9, chip 8, inner segment 7, tick box 6, station 5.
**Shadow:** two black frames behind the window: +4 px each side, 6 down, transparency 0.90; +10 px, 10 down, 0.93; radius 20 and 26. No UIStroke anywhere, except 1 px black at 0.65 on the window, mini bar, floating button and its chip (they sit on the bright game).

## 4. Window
- **PC:** 760x540, centred the first time, then where it was left. Sidebar 176, content 584 (544 inside the padding).
- **Size setting:** Compact 640x460 (same text, icon-only sidebar), Normal 760x540, Large = Normal with UIScale 1.2 (912x648). Never larger than the screen minus 24. Remove today's cap of 400x360. New saved value, e.g. `S.winSize`, stored beside `winPos`. No drag-to-resize: the three sizes cover it with less code.
- **Large + dragging:** UIScale changes AbsoluteSize; `clampIn` already uses that.
- **Drag** by the whole top strip (56 high, sidebar brand included).
- **Top bar 56:** title at x 20; right: `minus` and `x`, 32x32, 12 from the edge.
  - `minus` = mini bar (today's minimise). `x` = **hides the window to the floating button. It no longer kills.** First time, show the hint "Still farming. Tap the butter button to open the window." beside the button for 4 s.
- **Two-title pages** (Butters / Crates, Pets / Teams): both words at title size, 16 apart, active t1, other t3; each a 40 px high TextButton.
- **Scrolling content** starts at y 56, bottom padding 20. Scrollbar 4 px, ctl2, 6 px from the edge, no accent.

### Sidebar
Padding 10. Brand at y 16, 28 high: logo + "Churn" (CSS 16 bold, Roblox 19). Tabs from y 60, 36 high, radius 9, icon 18 at x 11, text at x 40.
Groups are divided by 12 px of space, no headings. Settings sits at the bottom above the account block.
- Idle: transparent, icon and text t2. Active: ctl background, t1 bold text, **butter Bold icon**. Press: ctl at 0.5.
- Account block (bottom, 52 high): account name small bold; under it an 8 px dot + state, tiny, truncated. On Home it says Farming / Stopped / Blocked; on other pages the current activity (`U.reason`). This is the always-visible status. Tap = go to Home.

| Tab | Icon (BuilderIcons) | Holds the old tabs | Pane keys |
|---|---|---|---|
| Home | `house` | Home | farm |
| Accounts | `three-people` | Alts | alt |
| *(space)* | | | |
| Autofarm | `arrow-rotate-right` | Farm | run |
| Butters | `shopping-basket` | Butters, Crates | but, crt |
| Pets | `heart` | Pets, Teams | pet, team |
| *(space)* | | | |
| Server | `two-people` | Server | srv |
| Events | `star` | Admin | adm |
| *(bottom)* Settings | `gear` | Settings | set |

Keep all ten panes and `U.tab*` names (tests click them): Crates and Teams just get their button in the top bar instead of the sidebar.

Other icons: `minus`, `x`, `stop-small`, `play-small`, `magnifying-glass`, `check` (tick box), `chevron-small-down` (pickers), `circle-check` / `clock` / `circle` (today: done / timed / open), `lock-closed` (managed), `moon` (closing the laptop), `arrow-rotate-right` (read the list again), `two-stacked-squares` (mini bar: open window), `triangle-exclamation` (problem toast), `floppy-disk` and `trash-can` unused for now. All names are in `icons_verified.txt`. Regular style; Bold only on the active tab. If the font fails, hide the icon; labels carry the meaning. Only the phone sidebar then needs the first letter of each tab.

## 5. Components (px as in the mock)
**Setting row** (replaces `U.switch`): min 56 high inside a surf group with 16 px side padding; hair line between rows, none above the first. Title body t1 at the left, sub t2 2 px below at 12.5 px CSS = Roblox 15 (one plain sentence), control at the right, 16 px gap. Whole row is the button. No background change when on. Row without sub: title centred.

**Switch** 40x24, knob 18, 3 px inset. On: track t1, knob win, at the right. Off: track ctl, knob t3. Knob moves in 0.12 s on click only.

**Segments** (more than two values: `U.chips`): track well, radius 9, padding 3; options 28 high, 11 px side padding, small t2; chosen ctl2 + t1. Tapping an option sets it directly instead of cycling.

**Managed by the farm** (team.lua keeps overwriting it): title t2, control at 0.55 opacity (text and background transparency), `lock-closed` 14 px + the reason instead of the sub. A tap shows a toast with the same reason and changes nothing. API: `U.managed(b, reason or nil)`, called by team.lua.
**Disabled** (not possible now): same look, no lock, the sub says why.

**Buttons:** 36 high, radius 9, 14 px side padding, bold. *Neutral* ctl/t1 (default). *Primary* butter/ink: Start only. *Danger* ctl with bad text. *Small* 32 high, 12 padding, small text (in rows). *Text* no background, t2 ("Untick all"). *Big* 44 high, radius 11 (Start/Stop, 98 wide). *Icon* 32x32. `AutoButtonColor` stays on.

**Field** 36 high, well, radius 9, 12 px padding; unit in t3 at the right inside the field; placeholder t3. Commits on FocusLost, so **the SET buttons go away**. Bad input: text turns bad for 0.8 s, then the old value returns.
**Picker** = field with `chevron-small-down`; tap opens a ctl2 list (rows 36) under it. Short on time: tap = next value.

**Stat:** label small t2, number line 2 px below with its unit in small t2, footnote tiny t2. Sits directly on the window, no box.

**Butter stick:** track 34 high, well, radius 9. Fill: butter, square-ish right end (radius 3), bottom 7 px band butterLow. 2 px gap, then a 7 px wide slice frame (slice + sliceLow band) ending at the progress point. Marks every 10: 1x10 px from the top, #A9862A on butter, #4A473F on the track; skip one within 1.5% of the slice. 0 / 50 / 100 / 150 below in tiny t3. Over the cap: full, no slice, the text still says "162 of 150". Under 4%: slice only. About 25 instances. `ClipsDescendants` does not clip round corners: give the fill its own left corners.

**Station meter:** 24 frames, 12 per row, 20 high, gap 4, radius 5. butter = best butter, cream = Derby, ctl = free. A legend with counts below. If the kind is not known, all busy ones are cream. Accounts with other station counts: show that many.

**Progress bar in rows:** 6 high, radius 3, well track, butter fill.
**Status dot:** 8 px. good = running, warn = problem, bad = gone/blocked, t3 = stopped or idle.
**Chip (filter):** 32 high, surf/t2; chosen ctl2/t1.
**Tick row:** 36 high; tick box 20x20 at the left (empty ctl2; ticked t1 with a win-coloured `check`), name at x 31, t2 when unticked, t1 when ticked.
**Info row:** 34 high, label 104 wide small medium t1, value small t2; hair line between.
**Toast:** 40 high, ctl2, radius 11, bottom of the content, 16 up, 3 s, one at a time. `circle-check` good or `triangle-exclamation` warn. Used for: saved, loaded, could not save, wrong number, managed.
**Confirm:** no dialog. The first tap swaps the button for one that says "Tap again to shut down" for 4 s. The second one is `U.killB` itself, which still kills on one click (nine tests click it once).
**Empty text:** one small t2 sentence in a surf saying what will appear there or what to do.

**Logo:** two butter frames, 2 px apart: 14x16 radius 4 and 5x16 radius 2. Floating button: 19x22 radius 5 and 7x22 radius 3.
**Floating button:** 52x52, win, radius 16, logo in the middle, 14 px state dot at the top right with a 3 px win ring. Below: 26 high chip "Ghost off" (t2) / "Ghost helps" / "Ghost on" (t1); tap cycles as today. Tap/drag as today; no colour change when the window is hidden.
**Mini bar:** 380x52, radius 14, win: logo, activity (body-small medium) over "$552 Sp a second, 82 of 150", Stop/Start icon button on ctl, `two-stacked-squares` to open. Draggable.

## 6. Pages: where every control goes
Format: old name -> new title / sub.

### Home (`farm`)
1. **Now panel:** dot + activity (`U.reason`), sub "Buying 15 kinds of butter. Next cash pickup in 66 s." (`U.tgt` + next collect). With nothing ticked: "Nothing is ticked. Pick butters on the Butters page." in warn. **`U.startB`**: Stop (neutral) while running, Start (butter) while stopped. Blocked (`S.capHit`): bad dot and the reason. Then the butter stick: `T.fill.best` / `T.fill.cap`, name from `BESTNAME`. Without the team module: hide the stick.
2. **Stats:** Income (`IncomePerSecond`; footnote from the last 24 h, `T.rates`). Guild Derby: `T.rates.dph / 60` points a minute; footnote this week's points + the guild's place (count rows of `T.clan.derby.standings` with a higher `s`, `me` marks ours; leave it out when there are no standings). Cash (`cash()`; footnote pets owned).
3. **Wax stations** (old FREE cell): meter, busy count, next one done.
4. **Today:** Guild quests done/n, Event quests, Event pass (only while one runs), Campfire countdown; "resets in". Rows that do not apply are left out.
5. **Since it started:** `sBought sPlaced sSold sColl` + rolls, gifts, crates, in hands (from `U.info`).
6. **What each part is doing:** `helpL campL questL arL ixL` as info rows. The Auto Roll "knows on/off" detail moves to the log.
7. **Activity:** `U.log`, time in t3 + text. Clean the wording at display time only; the log itself keeps its text (tests read it).
- **`U.killB` leaves Home** -> Settings, last row.

### Accounts (`alt`, team.lua `missionUI`, `buildUI`)
1. Stats: Connected, Together, Derby this week (from `T.ui.mc`).
2. **Rows** (replaces the monospace table `mcRows`): columns name (rest), best butters 122, income 66, stations 60, Derby/h 62, gap 12; head 32, rows 50. Sub line: "Main" / "This window", then "2x cash 55 min" (2x) or "23 boosts" (bag), then "3 golden pulls" only if GP > 0. A problem (`mcProb`) replaces the sub in warn. Not connected: bad dot, "Not connected, last seen 5 min ago", numbers "-". Silent: warn dot, Derby "-". Up to 8 rows. Full problem text: tap the row for a toast.
3. **Closing the laptop?** (`offB`, `offL`): "Get ready" -> "Getting ready 3 of 6" (sub: who it waits for) -> "Ready, close it now" in good text. Tap again = cancel.
4. Coming up (`mcNext`).
5. This account: `mode`, `mcDay`, `derby`, `guild`, `stats`, `extra`, `pass` split into info rows as in `accounts-long.png`. Glaze farm, campfire and island: one more row "Also", only when there is something to say.
6. Share best butters (`feedB`): a switch, main only (hide the heading on alts).
7. Team activity (`T.ui.log`).
- The non-mission cards (`rows`, `passRows`) use the same table.

### Autofarm (`run`)
- `colT` + `secB` -> **Collect cash** / Steps on the collector by itself. [every 120 s] [switch]. `secSet` removed (FocusLost already saves).
- `sellT` -> **Sell the rest** / Butters you did not tick are sold, never waxed.
- `arT` -> **Auto Roll**. `questT` -> **Event quests**.
- *Do it once:* `buyB` Buy; `plB` Wax and `sellB` Sell on one row "What you are holding" (sub = held butter); `crateB` Open; `padB` + `padL` -> **Collector spot** [Use where I stand].

### Butters (`but`) and Crates (`crt`)
- `ixT` -> **Fill the Index**. `bestT` -> **Best butters**: Off / Top 1 / Top 2 / Top 3 / Upgrades.
- With the team module: note "The team picks butters too, so ticks can change by themselves."
- Toolbar: search, All, Ticked n, Any rarity, read again (REFRESH). `butInfo` counts go into the search placeholder and the chip.
- Rarity groups, **best first** (was worst first): square, name, "1 of 6 ticked", Tick all / Untick all (ALL). Rarity "?" is shown as "New, not in a rarity yet". Drop " Butter" from names. 2 columns.
- **CLEAR** -> "Untick all" at the right end of the "Ticked" view, tap twice to confirm.
- Instances: build a group's rows only when it is open. Open at start: groups with a tick; searching opens the groups that match. A tick row is 5 instances (button with the name as its text, padding, box, corner, check).
- Crates: `crateT` -> **Open the crates you tick**; `bcT` -> **Best crate too**. One list, dearest first: tick box, rarity square, name, price at the right ("free", "price unknown" for (?)). `crtInfo`, CLEAR, REFRESH above it.

### Pets (`pet`) and Teams (`team`)
- `pbT` **Adopt pets** (sub `PX.buyMsg` + 42 of 100 pets), `pwT` **Make wishes** (sub `PX.wishMsg`, free wishes), `pfT` **Fuse into Bigs and Huges**. Replaces `pInfo`; cash is on Home.
- `planInfo` -> **Your best teams**: Everyday (farm), All busy (full), Glazing (glaze), Placing wax (wax); at the right "You have every pet they need" or "2 Huge, 1 Big to go". Footnote with the fuse numbers and `FU.fuseMsg`. The two long notes are replaced by the subs.
- Search + All / In a team / Turned on. Groups best first, rows 56: name, status in good when complete (t2 otherwise), effect below, 3 chips:
  - **Adopt** merges BUY and ANY/BIG: Adopt (off) -> "Any size" -> "Big only" -> off (writes `w.b`, `w.g`). A pet with `g` but no `b` reads as off.
  - **Wish** = `w.w`. **Keep** = never fuse (`w.f = -1`); off = today's AUTO.
  - Say "In no team" nowhere; no status means that.
- Teams: `tmT` **Switch teams by itself**; `tmBuild` + `tmBuildNow` **Rebuild teams**; four pickers `TeamNormal/Full/Glaze/Wax`; `tmLead` in the Glazing row (its SET removed); missing team: name in bad, "missing". `tmList` -> **Your waxes** as rows; counters in the heading. "How it works" is dropped: each picker's sub explains its moment.

### Server (`srv`)
`helpT`, `helpGT`, `gxpT` + status line `srvHelp`; `campT` + `srvCamp`; `ghostT` -> **Hide your character**: Off / While helping / Fully, sub = what the chosen one means, `srvGhost` as status line. The chip note is dropped (the chip is labelled).

### Events (`adm`)
`admBig`, `admSub` in the top panel; `shT` **Catch the butter shower**; `snapT` **Glaze team for the snap**; `admStat`; `admBoost` as info rows; `admFeed` as the activity list. While a show is live: good dot and the time left in the top panel.

### Settings (`set`)
1. **Window size (new)**; `startT`; `rejT` + `rejB` (sub `rejMsg`); `autoB` + `autoMsg` -> **Load by itself** [Install] / "Installed".
2. **Performance** (heading right: `pfInfo`): `pfCalm`, `pfLite`, `pfBases` Off / Others' / All, `pfHud`, `pfRender`, `pfFps` Off / 30 / 15 / 10, `pfMem` (`pfMemSet` removed).
3. **Saved setups:** `cfgName` is an editable picker, its list replaces `cfgPrev / cfgPick / cfgNext`; `cfgLoad`, `cfgSave`; `cfgAuto` switch with the setup's name as sub. `cfgMsg` -> toast.
4. **Your game passes:** `passInfo` as info rows; Yes / No at the right.
5. **Shut down:** `killB` -> **Shut down Churn** [Shut down, danger], tap twice. Then one line with the version.

### Managed today (from team.lua)
Always: `rejT` ("Kept off, it would land in a public server."), `pfFps`, `pfMem`, `ghostT`. Changes by itself, keep usable but say so: butter ticks, `bestT`, `ixT`, `campT` (its status line says why), `gxpT`.

### Dropped or changed on purpose
SET x3 (saves on leaving the field), header RUNNING pill (sidebar status), status strip on every tab (sidebar; phone top bar), config arrows, "How it works" and other notes, `U.padL` as its own label, X = kill.

## 7. Phone (screen under 900 wide or 500 high)
- 742x360: window 556x344 (75% of the width, height minus 16). Same text sizes; title 18 (Roblox 22), number 19 (Roblox 23).
- Sidebar 52, icons only, tabs 40x36, group gap 8; no logo, no account block. Settings follows the last group.
- Top bar 48. On every page but Home the status dot + activity stand after the title, truncated.
- Side padding 14, surface padding 14, gaps 10.
- Rows whose control is wider than about 200 px put it on a second line under the text.
- Accounts: no Stations column; head "Best of 150"; columns rest / 104 / 62 / 62, gap 10.
- UIScale stays 1; Window size is hidden.

## 8. Building it
- Keep the contract: hidden "NAME: VALUE" text on switches, `U.put`, `U.*` names; `U.skin` paints the new look. Hidden labels can stay as data for tests where the new page splits a string.
- Instances: Home about 190, Accounts about 150 for 6 rows, others under 200 before lists. Build a page the first time it is opened.
- Redraw only the open page, at today's 0.4 s; 1.5 s when hidden or mini.
- Tweens: switch knob and tab background, 0.12 s, on click only.
- `U.xB` now hides instead of killing; tests25.lua never clicks it. `U.killB` works as before.
