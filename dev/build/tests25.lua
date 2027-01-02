local DIR = (arg and arg[0] and arg[0]:match("^(.*[/\\])")) or "./"
dofile(DIR .. "mock25.lua")
local SCRIPT = os.getenv("SAB_SCRIPT") or "/home/claude/sab-farm/SAB_Farm_readable.lua"
local name = arg[1]
local fails, passes = 0, 0
local function expect(c, m)
    if c then passes = passes + 1 print("  PASS " .. m) else fails = fails + 1 print("  FAIL " .. m) end
end
local function has(s, sub) return s ~= nil and s:find(sub, 1, true) ~= nil end
local function click(b) b.MouseButton1Click:Fire() end
-- These scenarios test the older crate routes (window, learned call, taps). They run against the
-- server as it was before the Nov update (it opened crates from anywhere) with the new
-- "open next to the stand" step switched off, so the fallbacks stay covered.
local LEGACY = { crate_open = 1, crate_learn_direct = 1, crate_learn_window = 1, crate_learn_persist = 1,
    crate_learn_relearn = 1, crate_learn_id = 1, crate_learn_giveup = 1, crate_stuck = 1, crate_noprompt = 1, crate_vim = 1,
    crate_stuck_cleanup = 1, crate_learn_manual = 1 }
-- the game's own tables + the index / admin-show remotes (v26)
local IXB = { -- the roll tiers, cheapest first in each; income doubles along the list
    { "Rare", { "BlueberryButter", "StrawberryButter" } }, { "Epic", { "CakeButter", "GrapeButter", "OrangeButter" } },
    { "Legendary", { "CookieButter", "DubaiButter" } }, { "Mythic", { "MatchaButter", "BobaButter", "RoyalButter" } },
    { "Celestial", { "UbeButter", "StrawberryMatchaButter" } }, { "Divine", { "PistachioButter", "PeachButter" } },
    { "Dream", { "ChurroButter", "HoneyToastButter" } },
    { "Sugar Rush", { "CherryButter", "StrawberryCrepeButter", "CreamPuffButter", "CheesecakeButter", "TiramisuButter" } },
    { "Picnic", { "CantaloupeButter", "CinnamonRollButter", "StrawberryShortcakeButter", "BreakfastButter", "ApplePieButter" } } }
function setupIndex(W, o)
    local RSv = GAME_SERVICES.ReplicatedStorage
    local rem = RSv:FindFirstChild("Remotes")
    local mods = RSv:FindFirstChild("Modules") or mkp("Folder", "Modules", RSv)
    local SI, tierOf, keys, inc = {}, {}, { "Common" }, 1
    for _, n in ipairs({ "SugarButter", "SaltedButter", "ChocolateButter", "PeanutButter" }) do
        SI[n] = { name = n, rarity = "Common", income = inc, price = inc * 10 } inc = inc * 2
    end
    local tiers = {}
    for _, t in ipairs(o.tiers or IXB) do
        keys[#keys + 1] = t[1]
        tiers[#tiers + 1] = t[1]
        for _, n in ipairs(t[2]) do SI[n] = { name = n, rarity = t[1], income = inc, price = inc * 10 } tierOf[n] = t[1] inc = inc * 2 end
    end
    SI.PecanPieButter = { name = "PecanPieButter", rarity = "Limited", income = 0.9, incomeType = "MultBest", price = 5 }
    W.SI = SI
    local crates = o.crates or { PicnicCrate = { title = "Picnic Crate", rarity = "Picnic", price = 9.7e16 },
        SugarRushCrate = { title = "Sugar Rush Crate", rarity = "Sugar Rush", price = 1.9e15 },
        StarterCrate = { title = "Snack Crate", rarity = "Common", price = 250 } }
    local cl = {} for n in pairs(crates) do cl[#cl + 1] = n end
    table.sort(cl, function(a, b) return crates[a].price < crates[b].price end)
    local ARM = { tierOf = tierOf, tiers = tiers, crates = cl }
    function ARM.rankOf(r) for i, k in ipairs(keys) do if k == r then return i end end return 0 end
    function ARM.encode(r) -- the game's layout: tiers in order, then crates by price
        local b, c = {}, {}
        for _, t in ipairs(o.tiers or IXB) do for _, n in ipairs(t[2]) do if r.butters[n] then b[#b + 1] = n end end end
        for _, n in ipairs(cl) do if r.crates[n] then c[#c + 1] = n end end
        local s = "adv:"
        if #b > 0 then s = s .. ";butters:" .. table.concat(b, ",") end
        if #c > 0 then s = s .. ";crates:" .. table.concat(c, ",") end
        return s
    end
    mkp("ModuleScript", "SquishyInfo", mods)._module = SI
    mkp("ModuleScript", "AutoRollRules", mods)._module = ARM
    W.ARM = ARM
    mkp("ModuleScript", "CrateInfo", mods)._module = { crates = crates }
    mkp("ModuleScript", "SquishyRNG", mods)._module = { Keys = keys }
    W.disc = o.disc or {}
    local gd = mkp("RemoteFunction", "GetSquishiesDiscovered", rem)
    gd._invoke = function() W.discCalls = (W.discCalls or 0) + 1 local t = {} for k, v in pairs(W.disc) do t[k] = v end return t end
    W.evDisc = mkp("RemoteEvent", "NewSquishyDiscovered", rem)
    W.evAdmin = mkp("RemoteEvent", "AdminShow", rem)
    local sync = mkp("RemoteFunction", "AdminShowSync", rem)
    sync._invoke = function() return o.syncDrops or {} end
    W.rulesSent = {}
    local prev = W.arRemote._fire
    W.arRemote._fire = function(action, a1)
        if action == "Rules" then
            W.rulesSent[#W.rulesSent + 1] = a1
            if not o.rejectRules then PLAYER:SetAttribute("AutoRollRules", a1) end
            return
        end
        if prev then return prev(action, a1) end
    end
    -- the admin shower: a piece is taken by whoever stands on it once it opens
    W.pieces, W.taken = {}, {}
    task.spawn(function()
        while not W.dead do
            task.wait(0.1)
            local c = PLAYER.Character
            local hrp = c and c:FindFirstChild("HumanoidRootPart")
            local t = SERVER_T0 + CLOCK
            for id, p in pairs(W.pieces) do
                if t >= p.ExpiresAt then W.pieces[id] = nil
                elseif p.takeBy and t >= p.OpensAt then -- someone else
                    W.pieces[id] = nil
                    W.evAdmin.OnClientEvent:Fire("Effect", "ShowerTaken", { Id = id, UserId = 1 })
                elseif hrp and t >= p.OpensAt and (hrp.Position - p.Position).Magnitude < 5 then
                    if W.held() then
                        W.handsFull = (W.handsFull or 0) + 1
                    else
                        W.pieces[id] = nil
                        W.taken[#W.taken + 1] = p.Butter
                        W.hold(p.Butter)
                        W.evAdmin.OnClientEvent:Fire("Effect", "ShowerTaken", { Id = id, UserId = 471277440 })
                    end
                end
            end
        end
    end)
    function W.shower(list) -- list of { butter, rarity, x, z, other = true }
        local t = SERVER_T0 + CLOCK
        local d = { Id = "d" .. CLOCK, Position = Vector3.new(0, 3, 0), FallAt = t, LandAt = t + 1, Pieces = {} }
        for i, e in ipairs(list) do
            local p = { Id = "p" .. i .. "_" .. CLOCK, Butter = e[1], Rarity = e[2], Star = e.star, Position = Vector3.new(e[3], 3, e[4]),
                OpensAt = t + 1.5, ExpiresAt = t + 20, takeBy = e.other }
            d.Pieces[i] = p
            W.pieces[p.Id] = p
        end
        W.evAdmin.OnClientEvent:Fire("Effect", "Shower", d)
    end
end
local function setup(o)
    o = o or {}
    if LEGACY[name] then o.crateAnywhere = true end
    local W = buildWorld(o)
    if o.help then setupHelp(W, o.help) end
    if o.camp then setupCampfire(W, o.camp) end
    if o.quests then setupQuests(W, o.quests) end
    if o.index then setupIndex(W, o.index) end
    local SAB = runScript(SCRIPT)
    if LEGACY[name] and SAB and SAB.CRATE then SAB.CRATE.nearFails = 3 end
    -- (CHURN v38 ticks no crate by default; these tests were written with Picnic ticked)
    if SAB and SAB.CFG and o.crateTick ~= false and next(SAB.CFG.CrateTicks) == nil then SAB.CFG.CrateTicks.picniccrate = true end
    return W, SAB
end
local function reason(SAB) return SAB.U.reason.Text end
local function start(SAB) if not SAB.S.running then click(SAB.U.startB) end end
local function tick(SAB, k, on) -- set a target without touching the UI rows
    SAB.CFG.Targets[k] = on or nil
end
local function names(list) local o = {} for i, v in ipairs(list) do o[i] = type(v) == "table" and v[1] or v end return table.concat(o, ",") end

local S = {}

S.target = function()
    local W, SAB = setup({ autoOn = true, stopRule = function(n) return n == "ApplePieButter" end })
    W.queue = { "SugarButter", "CookieButter", "ApplePieButter" }
    W.nextRollAt = CLOCK + 1
    start(SAB)
    sim(30)
    expect(names(W.bought) == "ApplePieButter", "only Apple Pie was bought: [" .. names(W.bought) .. "]")
    expect(#W.waxed == 1 and W.waxed[1][1] == "ApplePieButter", "and it was waxed: [" .. names(W.waxed) .. "]")
    expect(SAB.S.bought == 1 and SAB.S.placed == 1, "counters match")
end

S.nontarget = function()
    local W, SAB = setup({ autoOn = true, stopRule = function(n) return n == "BreakfastButter" end })
    W.queue = { "CantaloupeButter", "CinnamonRollButter", "StrawberryShortcakeButter", "TiramisuButter", "BreakfastButter" }
    W.nextRollAt = CLOCK + 1
    start(SAB)
    sim(28)
    expect(#W.bought == 0, "nothing bought: other Picnic and the old Tiramisu are both skipped")
    expect(has(reason(SAB), "not ticked"), "reason explains the skip: [" .. reason(SAB) .. "]")
    expect(W.leverFired == false and W.limitedFired == false, "lever and Limited never touched")
end

S.onpad = function()
    local W, SAB = setup({})
    W.putOnPad("ApplePieButter") -- already sitting there before the script ran
    start(SAB)
    sim(8)
    expect(names(W.bought) == "ApplePieButter", "a target already on the pad is found and bought")
    expect(#W.waxed == 1, "and waxed")
end

S.gift = function()
    local W, SAB = setup({})
    start(SAB)
    sim(2)
    W.give("SaltedButter", "PremiumCurry")
    sim(20)
    expect(#W.waxed == 0, "a gifted butter is NEVER waxed")
    expect(names(W.sold) == "SaltedButter", "it was sold instead: [" .. names(W.sold) .. "]")
    expect(W.soldBy == "remote", "sold with the same call the real client sends")
    expect(SAB.S.sold == 1 and SAB.S.gifts == 1, "counters: sold 1, gift seen")
    expect(has(table.concat(SAB.S.logAll or {}, " ") .. SAB.U.log.Text, "GIFT") or SAB.S.gifts == 1, "gift logged")
    -- and the farm carries on afterwards
    W.putOnPad("ApplePieButter")
    sim(10)
    expect(names(W.bought) == "ApplePieButter" and #W.waxed == 1, "farming resumes after the junk is gone")
end

S.gift_nosell = function()
    local W, SAB = setup({ sell = false, sellRemote = false })
    start(SAB)
    sim(2)
    W.give("ChocolateButter")
    sim(25)
    expect(#W.waxed == 0, "without a sell spot it still refuses to wax it")
    expect(has(reason(SAB), "not working") or has(reason(SAB), "holding"), "reason says what is wrong: [" .. reason(SAB) .. "]")
    local fired = false
    for _, c in ipairs(SERVER_CALLS) do if c.name == "SellSquishy" then fired = true end end
    expect(fired, "it did try the SellSquishy remote")
    expect(SAB.S.running, "the window and the farm keep running")
end

S.robux_guard = function() -- no Robux prompt ever reaches Roblox while the farm runs
    local W, SAB = setup({})
    start(SAB)
    sim(2)
    local plr = game:GetService("Players").LocalPlayer
    -- the game's own buttons (an empty golden pull, the Auto Roll pass) and its Robux remotes
    W.mps:PromptProductPurchase(plr, 123)
    W.mps:PromptGamePassPurchase(plr, 456)
    W.rTimeSkip:FireServer(1)
    W.rFinishOffer:FireServer()
    -- and an ordinary remote still goes through
    W.evGift:FireServer("x")
    local robux, other = 0, 0
    for _, c in ipairs(SERVER_CALLS) do
        if c.name == "MarketplaceService" or c.name == "PromptTimeSkip" or c.name == "FinishWaxOffer" then robux = robux + 1 end
        if c.name == "GiftReceived" then other = other + 1 end
    end
    expect(robux == 0, "no Robux prompt went out (" .. robux .. " did)")
    expect(other == 1, "an ordinary remote still went out")
    sim(7)
    local logged = false
    for _, l in ipairs(SAB.logAll) do if has(type(l) == "table" and (l.t or "") or tostring(l), "ROBUX PROMPT BLOCKED") then logged = true end end
    expect(logged, "the log says a Robux prompt was stopped")
    expect(SAB.S.running, "and the farm carries on")
end
S.no_hook_default = function() -- v35 (Dec 5): no __namecall hook unless asked; Robux prompts still closed
    GENV.SAB_NCHOOK = nil
    NC.hook = nil
    local W, SAB = setup({})
    start(SAB)
    sim(2)
    expect(NC.hook == nil, "no __namecall hook on the game (it froze Real after 30-70 min)")
    expect(SAB.CFG.NcHook == false, "NcHook off")
    expect(GENV.SAB_NOROBUX ~= nil and SAB.S.running, "the Robux guard table is there and the farm runs")
    GENV.SAB_NCHOOK = true
end
S.robux_guard_guild = function() -- the guild's paid buttons (quest Refresh, a Robux guild) never reach the server
    local W, SAB = setup({ quests = { tasks = {} } })
    start(SAB)
    sim(2)
    local n0 = #SERVER_CALLS
    W.clanReq:InvokeServer("refresh")
    W.clanReq:InvokeServer("create", { name = "x" }, "robux")
    W.clanReq:InvokeServer("create", { name = "x" }, "cash")
    W.clanReq:InvokeServer("state")
    local sent = {}
    for i = n0 + 1, #SERVER_CALLS do
        local c = SERVER_CALLS[i]
        if c.name == "ClanRequest" then sent[#sent + 1] = tostring(c.args[1]) .. ":" .. tostring(c.args[3]) end
    end
    local txt = table.concat(sent, ",")
    expect(not has(txt, "refresh"), "the paid quest Refresh was not sent (" .. txt .. ")")
    expect(not has(txt, "robux"), "a Robux guild was not asked for")
    expect(has(txt, "create:cash") and has(txt, "state"), "the free ones still go out (" .. txt .. ")")
end
S.robux_guard_kill = function() -- KILL takes the guard away with the rest of the farm
    local W, SAB = setup({})
    start(SAB)
    sim(2)
    click(SAB.U.killB)
    sim(5)
    W.mps:PromptProductPurchase(game:GetService("Players").LocalPlayer, 123)
    local robux = 0
    for _, c in ipairs(SERVER_CALLS) do if c.name == "MarketplaceService" then robux = robux + 1 end end
    expect(robux == 1, "after KILL the game's prompt is its own business again")
end

S.buy_short_never = function() -- not enough money: Buy is never pressed (the server would open a Robux prompt)
    for _, frac in ipairs({ 0.6, 0.99 }) do
        local W, SAB = setup({ cash = 4.6875e16 * frac, price = 4.6875e16, priceText = "$46.9Qa" })
        W.putOnPad("ApplePieButter")
        start(SAB)
        sim(40)
        expect(W.refused == 0 and #W.bought == 0, ("at %d%% of the price: no press at all (%d refused, %d bought)"):format(frac * 100, W.refused, #W.bought))
        expect(has(reason(SAB), "short"), "the reason says cash is short: [" .. reason(SAB) .. "]")
        W.cash = 4.6875e16 * 2
        W.player:SetAttribute("BoardValueMoney", W.cash)
        sim(80)
        expect(#W.bought == 1, "with the money it buys it after all")
    end
end
S.buy_price_unreadable = function() -- a price it cannot read counts as too dear
    local W, SAB = setup({ cash = 1e30, priceText = "$46.9Zz" })
    W.putOnPad("ApplePieButter")
    start(SAB)
    sim(30)
    expect(W.refused == 0 and #W.bought == 0, "an unreadable price is not bought (" .. #W.bought .. ")")
end

S.buy_price_nonillion = function() -- v47: the game writes 1e30 as N (Diner tier), older texts No; both are read
    for _, txt in ipairs({ "$2.44N", "$2.44No", "$2.44n" }) do
        for _, c in ipairs({ 1e30, 3e32 }) do
            local W, SAB = setup({ cash = c, price = 2.44e30, priceText = txt })
            W.putOnPad("ApplePieButter")
            start(SAB)
            sim(30)
            expect(#W.bought == (c > 2.44e30 and 1 or 0) and W.refused == 0, txt .. " with " .. c .. ": bought " .. #W.bought)
        end
    end
end
S.buy_price_from_table = function() -- v47: an unreadable text falls back on the game's table, with ten times the money in hand
    for _, c in ipairs({ 5e16, 6e17 }) do
        local W, SAB = setup({ cash = c, price = 4.6875e16, priceText = "$46.9Zz" })
        SAB.IX.si = { ApplePieButter = { price = 4.6875e16, rarity = "Picnic", income = 1 } }
        W.putOnPad("ApplePieButter")
        start(SAB)
        sim(30)
        expect(#W.bought == (c > 4.6875e17 and 1 or 0) and W.refused == 0, "table price with " .. c .. ": bought " .. #W.bought)
    end
end

S.nowax = function() -- NoWax: a bought target stays in hand, the own stations stay empty
    local W, SAB = setup({})
    SAB.CFG.NoWax = true
    W.putOnPad("ApplePieButter")
    start(SAB)
    sim(20)
    expect(#W.bought == 1, "it still buys the target")
    expect(#W.waxed == 0, "but does not wax it here (" .. #W.waxed .. ")")
    expect(has(reason(SAB), "no waxing"), "the reason says so: [" .. reason(SAB) .. "]")
    expect(#W.sold == 0, "and does not sell it either")
    expect(not SAB.TM.aboutToPlace(), "and the wax team is not put on for it")
    SAB.CFG.NoWax = false
    sim(15)
    expect(#W.waxed == 1, "switched back off, it waxes it")
end

S.nowax_waxok = function() -- NoWax with an exception list: those are waxed here, the rest is held
    local W, SAB = setup({})
    SAB.CFG.NoWax = true
    SAB.CFG.WaxOk = { applepie = true }
    W.putOnPad("ApplePieButter")
    start(SAB)
    sim(20)
    expect(#W.waxed == 1, "the excepted butter is waxed (" .. #W.waxed .. ")")
    SAB.CFG.Targets.breakfast = true
    W.putOnPad("BreakfastButter")
    sim(20)
    expect(#W.waxed == 1 and #W.sold == 0, "another target is held, not waxed (" .. #W.waxed .. ")")
    expect(has(reason(SAB), "no waxing"), "the reason: [" .. reason(SAB) .. "]")
end
S.limited_alt = function() -- off the main account a Limited is held: never waxed, never sold
    local W, SAB = setup({})
    W.squishyInfo({ PecanPieButter = { rarity = "Limited", income = 0.95, incomeType = "MultBest" } })
    SAB.CFG.MainAccount = "SomeoneElse"
    SAB.CFG.Targets.pecanpie = true -- even ticked
    start(SAB)
    sim(2)
    W.give("PecanPieButter")
    sim(30)
    expect(#W.waxed == 0, "not waxed here (" .. #W.waxed .. ")")
    expect(#W.sold == 0, "not sold either")
    local fired = false
    for _, c in ipairs(SERVER_CALLS) do if c.name == "SellSquishy" then fired = true end end
    expect(not fired, "no sell remote")
    expect(has(reason(SAB), "Limited"), "the reason says why: [" .. reason(SAB) .. "]")
end
S.limited_alt_every_mode = function() -- AUTO INDEX, BEST/UPGRADES, selling, the manual buttons: none of them touch it
    local W, SAB = setup({ autoOn = true })
    W.squishyInfo({ PecanPieButter = { rarity = "Limited", income = 0.95, incomeType = "MultBest" } })
    SAB.CFG.MainAccount = "SomeoneElse" -- (this player is not the main)
    SAB.CFG.Targets = { pecanpie = true, applepie = true }
    SAB.CFG.AutoIndex, SAB.CFG.Best, SAB.CFG.SellJunk = true, 4, true
    SAB.IX.need.pecanpie = true -- even if the index asked for it
    start(SAB)
    sim(2)
    W.give("PecanPieButter")
    sim(40)
    click(SAB.U.plB) -- WAX WHAT I HOLD
    sim(5)
    click(SAB.U.sellB) -- SELL WHAT I HOLD
    sim(5)
    expect(#W.waxed == 0, "not waxed here (" .. #W.waxed .. ")")
    expect(#W.sold == 0, "not sold")
    local fired = false
    for _, c in ipairs(SERVER_CALLS) do if c.name == "SellSquishy" then fired = true end end
    expect(not fired, "no sell remote at all")
    expect(PLAYER:GetAttribute("SquishyEquipped") == "PecanPieButter", "still in hand for the main")
end
S.limited_alt_by_name = function() -- the catalogue not read (or not marking it): known by its name
    local W, SAB = setup({})
    SAB.CFG.MainAccount = "SomeoneElse" -- (this player is not the main)
    SAB.CFG.Targets = { pecanpie = true, turkey = true }
    start(SAB)
    sim(2)
    W.give("PecanPieButter")
    sim(20)
    expect(#W.waxed == 0 and #W.sold == 0, "Pecan Pie: not waxed, not sold (" .. #W.waxed .. "/" .. #W.sold .. ")")
    expect(has(reason(SAB), "Limited"), "held for the main: [" .. reason(SAB) .. "]")
end
S.limited_alt_event_config = function() -- a new event's free butter (its Config module) counts as Limited too
    local W, SAB = setup({})
    local rs = game:GetService("ReplicatedStorage")
    local mods = rs:FindFirstChild("Modules") or mkp("Folder", "Modules", rs)
    W.squishyInfo({ SnowGlobeButter = { rarity = "Winter", income = 5 } })
    mkp("ModuleScript", "WinterConfig", mods)._module = { freeButter = "SnowGlobeButter", paidButter = "YetiButter" }
    SAB.CFG.MainAccount = "SomeoneElse" -- (this player is not the main)
    SAB.CFG.Targets = { snowglobe = true }
    start(SAB)
    sim(2)
    SAB.IX.modAt = -1000
    W.give("SnowGlobeButter")
    sim(20)
    expect(SAB.IX.limNames.snowglobe == true and SAB.IX.limNames.yeti == true, "the event's butters are known")
    expect(#W.waxed == 0 and #W.sold == 0, "the pass butter is held for the main")
end
S.limited_main = function() -- on the main a Limited is kept and waxed, ticked or not
    local W, SAB = setup({})
    W.squishyInfo({ PecanPieButter = { rarity = "Limited", income = 0.95, incomeType = "MultBest" } })
    SAB.CFG.Targets = { applepie = true }
    start(SAB)
    sim(2)
    W.give("PecanPieButter")
    sim(30)
    expect(#W.sold == 0, "never sold on the main")
    expect(#W.waxed == 1, "waxed on the main (" .. #W.waxed .. ")")
end

S.wax_check = function() -- the core promise: what is in hand is checked at the station
    local W, SAB = setup({})
    W.putOnPad("ApplePieButter")
    start(SAB)
    sim(6)
    expect(#W.waxed == 1, "target waxed")
    -- now swap what is in hand to junk mid-run and ask for a manual wax
    W.mkButter("ChocolateButter", W.equipped)
    click(SAB.U.plB)
    sim(3)
    expect(#W.waxed == 1, "manual WAX refuses a butter that is not ticked")
    expect(has(SAB.U.log.Text, "REFUSED TO WAX"), "and says so in the log")
end

S.picker = function()
    local W, SAB = setup({})
    sim(1)
    click(SAB.U.tabBut)
    sim(0.5)
    local CAT = SAB.CAT
    local ro = CAT.rarOrder
    expect(ro[1] == "Common", "worst rarity is first: " .. tostring(ro[1]))
    expect(ro[#ro] == "Picnic", "best rarity is last: " .. tostring(ro[#ro]))
    expect(table.concat(ro, ">") == "Common>Rare>Epic>Legendary>Mythic>Celestial>Divine>Dream>Sugar Rush>Picnic",
        "full rarity order: " .. table.concat(ro, ">"))
    local pic = {}
    for i, k in ipairs(CAT.members.Picnic) do pic[i] = k end
    expect(table.concat(pic, ",") == "cantaloupe,cinnamonroll,strawberryshortcake,breakfast,applepie",
        "Picnic butters worst to best: " .. table.concat(pic, ","))
    -- (v45) a group's rows exist only while it is open; at the start: the groups that hold a tick
    local LST = SAB.U.LST
    local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
    expect(count(LST.rows) == 5 and count(LST.heads) == 10, "10 rarities, only Picnic (Apple Pie is ticked) is open: " .. count(LST.rows) .. ", " .. count(LST.heads))
    for _, r in ipairs(ro) do LST.open[r] = true end
    SAB.U.butRender()
    expect(count(LST.rows) == 30, "every group open: a row per butter (" .. count(LST.rows) .. ")")
    local heads = {}
    for _, ch in ipairs(SAB.U.butList:GetChildren()) do if ch.ClassName == "TextButton" then heads[#heads + 1] = ch end end
    expect(heads[1] == LST.heads.Picnic.btn and heads[#heads] == LST.heads.Common.btn, "best rarity on top")
    SAB.U.LST.bar.box.Text = "apple"
    sim(0.4) -- (it waits 0.25 s for the next letter)
    expect(count(LST.rows) == 1 and LST.rows.applepie ~= nil, "searching shows what matches")
    expect(SAB.CFG.Targets.applepie == true, "Apple Pie is ticked by default")
end

S.picker_click = function()
    local W, SAB = setup({})
    sim(1)
    click(SAB.U.tabBut)
    sim(0.5)
    -- find the Breakfast Butter row button and tap it
    local target = SAB.U.LST.rows.breakfast and SAB.U.LST.rows.breakfast.b
    expect(target ~= nil, "found the Breakfast Butter row")
    click(target)
    sim(0.2)
    expect(SAB.CFG.Targets.breakfast == true, "tapping a row ticks that butter")
    click(target)
    sim(0.2)
    expect(SAB.CFG.Targets.breakfast == nil, "tapping again unticks it")
    -- ALL on the Picnic header
    local allB = SAB.U.LST.heads.Picnic.all
    expect(allB ~= nil, "found the PICNIC header ALL button")
    click(allB)
    sim(0.2)
    local n = 0
    for _ in pairs(SAB.CFG.Targets) do n = n + 1 end
    expect(n == 5, "ALL ticks every Picnic butter (" .. n .. ")")
    click(allB)
    sim(0.2)
    n = 0
    for _ in pairs(SAB.CFG.Targets) do n = n + 1 end
    expect(n == 0, "ALL again clears them (" .. n .. ")")
end

S.learn = function()
    FS = {}
    local W, SAB = setup({})
    sim(1)
    -- before the crate: the built-in order is used
    expect(table.concat(SAB.CAT.members["Sugar Rush"], ",") == "cherry,strawberrycrepe,creampuff,cheesecake,tiramisu",
        "built-in Sugar Rush order used first")
    W.sendCrate("Picnic")
    sim(2)
    expect(SAB.LEARN.order.Picnic ~= nil and SAB.LEARN.order.Picnic[5] == "ApplePieButter",
        "crate contents learned, rarest last")
    expect(SAB.LEARN.price.Picnic == 97656250000000000, "crate price learned (orders the rarities)")
    sim(25)
    expect(FS["SAB_order.txt"] ~= nil, "learned order saved to a file")
    -- a fresh run picks it up
    local W2, SAB2 = setup({})
    sim(2)
    expect(SAB2.LEARN.order.Picnic ~= nil, "a new session loads the saved order")
end

S.newrarity = function() -- a rarity the script has never heard of must still sort itself
    local W = buildWorld({})
    local sq = GAME_SERVICES.ReplicatedStorage:FindFirstChild("Squishies", true)
    for _, n in ipairs({ "AlphaButter", "OmegaButter" }) do
        local m = mkp("Model", n, sq)
        local hb = mkp("Part", "Hitbox", m)
        local g = mkp("BillboardGui", "InfoGui", hb)
        mkp("TextLabel", "NameText", g, { Text = (n:gsub("Butter$", " Butter")) })
        mkp("TextLabel", "RarityText", g, { Text = "Galactic" })
    end
    local SAB = runScript(SCRIPT)
    sim(1)
    local ro = SAB.CAT.rarOrder
    expect(SAB.CAT.members.Galactic ~= nil and #SAB.CAT.members.Galactic == 2, "the new rarity shows up with its butters")
    expect(ro[#ro] == "Galactic", "unknown rarity goes last until a crate price says otherwise: " .. ro[#ro])
    -- now the game tells us its crate costs more than Picnic
    W.evCrate.OnClientEvent:Fire({ rarity = "Galactic", price = 5e17, contents = {
        { butter = "OmegaButter", chance = 60 }, { butter = "AlphaButter", chance = 5 } } }, false)
    sim(2)
    SAB.CAT.at = 0
    SAB.buildList(true)
    expect(SAB.CAT.rarOrder[#SAB.CAT.rarOrder] == "Galactic", "stays last, now because its crate is the dearest")
    expect(table.concat(SAB.CAT.members.Galactic, ",") == "omega,alpha", "its butters sorted by drop chance")
    -- and it can be farmed
    SAB.CFG.Targets = { alpha = true }
    W.putOnPad("AlphaButter")
    start(SAB)
    sim(8)
    expect(names(W.bought) == "AlphaButter", "a butter in a brand new rarity can be bought: [" .. names(W.bought) .. "]")
end

S.multi = function()
    local W, SAB = setup({ autoOn = true })
    SAB.CFG.Targets = { applepie = true, breakfast = true }
    W.queue = { "CantaloupeButter", "BreakfastButter", "TiramisuButter", "ApplePieButter", "CinnamonRollButter" }
    W.nextRollAt = CLOCK + 1
    start(SAB)
    sim(45)
    expect(#W.bought == 2, "both ticked butters were bought: [" .. names(W.bought) .. "]")
    expect(#W.waxed == 2, "and both waxed")
end

S.no_free = function()
    local W, SAB = setup({})
    for _, pp in ipairs(W.stations) do pp.Enabled = false end
    W.putOnPad("ApplePieButter")
    start(SAB)
    sim(5)
    expect(#W.bought == 0, "nothing bought while every station is busy")
    expect(has(reason(SAB), "0 free stations"), "reason: [" .. reason(SAB) .. "]")
    W.stations[3].Enabled = true
    sim(8)
    expect(#W.bought == 1 and #W.waxed == 1, "resumes the moment a station frees up")
end

S.collect = function()
    local W, SAB = setup({})
    SAB.CFG.Every = 5
    start(SAB)
    sim(22)
    expect(W.collects >= 2, "money collected on the interval (" .. W.collects .. ")")
    expect(SAB.S.collected >= 2, "counter matches")
end

S.kill = function()
    local W, SAB = setup({})
    start(SAB)
    sim(2)
    click(SAB.U.killB)
    sim(5)
    expect(findGui(W) == nil, "window gone")
    expect(SAB.S.alive == false and SAB.S.running == false, "loops stopped")
    W.putOnPad("ApplePieButter")
    sim(10)
    expect(#W.bought == 0, "nothing happens after KILL")
end

S.boot_hostile = function()
    local W = buildWorld({})
    isfile = function() error("boom") end
    readfile = function() error("boom") end
    writefile, setclipboard, toclipboard, fireproximityprompt, firetouchinterest, getgenv = nil, nil, nil, nil, nil, nil
    GAME_SERVICES.ReplicatedStorage:FindFirstChild("Remotes").Parent = nil
    GAME_SERVICES.VirtualUser = nil
    runScript(SCRIPT)
    local SAB = _G.SAB
    expect(SAB ~= nil, "started without the executor extras")
    expect(findGui(W) ~= nil, "window exists")
    expect(W.player.PlayerGui:FindFirstChild("SABError") == nil, "no error box")
    sim(2)
    expect(SAB.CAT.n == 30, "catalog still built from the assets (" .. SAB.CAT.n .. ")")
    click(SAB.U.tabBut)
    sim(0.5)
    expect(SAB.U.but.Visible, "butter tab opens")
    start(SAB)
    W.putOnPad("ApplePieButter")
    sim(8)
    expect(#W.bought == 1, "and it still farms")
    click(SAB.U.killB)
    sim(1)
    expect(findGui(W) == nil, "KILL works")
end

S.boot_error = function()
    local W = buildWorld({})
    local real = Instance.new
    Instance.new = function(c)
        if c == "ScrollingFrame" then error("no ScrollingFrame (test)") end
        return real(c)
    end
    runScript(SCRIPT)
    Instance.new = real
    local eg = W.player.PlayerGui:FindFirstChild("SABError")
    expect(eg ~= nil, "red error box shown")
    local t
    for _, d in ipairs((eg or W.player.PlayerGui):GetDescendants()) do if d.ClassName == "TextBox" then t = d.Text end end
    expect(has(t or "", "failed to start"), "error text on screen")
    expect(findGui(W) == nil, "half-built window removed")
    THREAD_ERRORS = {}
end

S.safety = function() -- a long mixed run: only the ticked butter is ever touched
    local W, SAB = setup({ autoOn = true })
    W.queue = {}
    for _, n in ipairs({ "SugarButter", "CookieButter", "TiramisuButter", "CheesecakeButter", "CantaloupeButter",
        "BreakfastButter", "MatchaButter", "StrawberryMatchaButter", "CinnamonRollButter", "StrawberryShortcakeButter",
        "ApplePieButter", "CherryButter", "RoyalButter" }) do W.queue[#W.queue + 1] = n end
    W.nextRollAt = CLOCK + 1
    start(SAB)
    sim(4)
    W.give("PeachButter") -- a gift in the middle of it all
    sim(70)
    expect(names(W.bought) == "ApplePieButter", "exactly one buy in 13 rolls: [" .. names(W.bought) .. "]")
    expect(names(W.waxed) == "ApplePieButter", "exactly one wax: [" .. names(W.waxed) .. "]")
    expect(names(W.sold) == "PeachButter", "the gift was sold, not waxed: [" .. names(W.sold) .. "]")
    expect(W.leverFired == false, "the lever was never pressed")
    expect(W.limitedFired == false, "the Limited holder was never touched")
end


-- ---------------------------------------------------------------- crates (real flow)
-- roll -> lands on the CrateStand -> CrateUpdate(data,false) -> press its prompt -> window -> Open!/Discard
S.crate_open = function()
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(4)
    expect(has(reason(SAB), "Picnic Crate") or W.cratePrompted, "it noticed the crate waiting: [" .. reason(SAB) .. "]")
    sim(10)
    expect((W.cratePrompted or 0) >= 1, "it pressed the crate's own prompt to open the window")
    expect(W.crateOpened == true, "then pressed Open!")
    expect(SAB.S.crates == 1, "counted it")
    sim(12)
    expect(names(W.waxed) == "ApplePieButter", "and waxed the Apple Pie it gave: [" .. names(W.waxed) .. "]")
end

S.crate_junk_result = function()
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CantaloupeButter")
    sim(30)
    expect(W.crateOpened == true, "opened (Apple Pie can come out of a Picnic crate)")
    expect(#W.waxed == 0, "the Cantaloupe it gave was NOT waxed")
    expect(names(W.sold) == "CantaloupeButter", "it was sold: [" .. names(W.sold) .. "]")
end


S.crate_off = function()
    local W, SAB = setup({})
    SAB.CFG.Crates = false
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(12)
    expect(W.crateOpened == false and W.crateDiscarded == false and (W.cratePrompted or 0) == 0,
        "OPEN CRATES off leaves the crate completely alone")
    SAB.CFG.Crates = true
    sim(15)
    expect(W.crateOpened == true, "turning it back on opens the waiting crate")
end


S.crate_auto_window = function() -- a window that pops up by itself still works
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "ApplePieButter", { autoWindow = true })
    sim(20)
    expect(W.crateOpened == false, "a window it did not open is treated as yours at first")
    sim(70)
    expect(W.crateOpened == true and names(W.waxed) == "ApplePieButter", "then after a minute it opens and waxes")
end

S.crate_textbuttons = function() -- plain text buttons instead of styled ones
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "ApplePieButter", { textButtons = true })
    sim(20)
    expect(W.crateOpened == true, "plain TextButtons work too")
end

S.crate_vim = function()
    local W = buildWorld({ crateAnywhere = true })
    setupVIM(W)
    local SAB = runScript(SCRIPT)
    SAB.CRATE.nearFails = 3
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(20)
    expect((VIM_CLICKS or 0) > 0, "it sent a real click (" .. tostring(VIM_CLICKS) .. ")")
    expect(W.crateOpened == true, "the crate opened through the tap fallback")
    expect(SAB.S.tapWay == "touch", "it remembered which way worked: " .. tostring(SAB.S.tapWay))
    sim(3)
    expect(W.crateFrame.Visible ~= true, "and the window closed afterwards")
end

S.crate_stuck = function() -- the window is up but nothing can press its buttons
    local W = buildWorld({ vim = false, crateAnywhere = true })
    getconnections, firesignal = nil, nil
    local SAB = runScript(SCRIPT)
    SAB.CRATE.nearFails = 3
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(20)
    expect(W.crateOpened == false, "nothing was opened")
    expect(has(reason(SAB), "could not press") or has(reason(SAB), "yourself"),
        "it says plainly that it could not press the button: [" .. reason(SAB) .. "]")
    expect(SAB.S.alive and #THREAD_ERRORS == 0, "no crash")
end

S.crate_noprompt = function() -- crate waits but there is nothing to press: say so, touch nothing else
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "ApplePieButter", { noPrompt = true })
    sim(40)
    expect(W.crateOpened == false, "nothing to open it with")
    expect(has(reason(SAB), "trying again in") or has(reason(SAB), "retrying"),
        "reason tells you what to do: [" .. reason(SAB) .. "]")
    expect(W.leverFired == false, "it never pressed the lever looking for one")
    expect(W.limitedFired == false, "nor the Limited holder")
    expect(#W.bought == 0, "nor the pad's Buy prompt")
end

S.crate_holding = function() -- a crate lands while you hold a ticked butter: wax first, then open
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    W.hold("ApplePieButter")
    rollCrate(W, "Picnic", "BreakfastButter")
    sim(30)
    expect(#W.waxed >= 1 and W.waxed[1][1] == "ApplePieButter", "the butter in hand was waxed first")
    expect(W.crateOpened == true, "then the crate was opened")
    expect(names(W.sold) == "BreakfastButter", "and its unticked Breakfast sold: [" .. names(W.sold) .. "]")
end

S.crate_safety = function() -- a whole mixed session with crates: nothing dangerous is ever pressed
    local W, SAB = setup({ autoOn = true })
    W.queue = { "SugarButter", "CookieButter", "ApplePieButter" }
    W.nextRollAt = CLOCK + 1
    start(SAB)
    sim(15)
    rollCrate(W, "Sugar Rush", "CherryButter")
    sim(20)
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(30)
    expect(W.leverFired == false and W.limitedFired == false, "lever and Limited never touched")
    expect(W.crateDiscarded ~= nil, "crates were handled")
    local apple = 0
    for _, w in ipairs(W.waxed) do if w[1] == "ApplePieButter" then apple = apple + 1 end end
    expect(apple == 2, "both Apple Pies waxed, one rolled and one from the crate (" .. apple .. ")")
end

S.sell_prompt_fallback = function() -- the remote does nothing: the prompt must take over
    local W, SAB = setup({ sellRemote = false })
    start(SAB)
    sim(2)
    W.give("ChocolateButter")
    sim(25)
    expect((W.sellRemoteCalls or 0) >= 1, "it tried the remote first")
    expect(names(W.sold) == "ChocolateButter", "then sold at the prompt instead: [" .. names(W.sold) .. "]")
    expect(#W.waxed == 0, "still never waxed")
end

S.gift_thanks = function()
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    W.give("SaltedButter", "Dee")
    sim(2)
    local thanked
    for _, c in ipairs(SERVER_CALLS) do if c.name == "GiftThanks" then thanked = c.args[1] end end
    expect(thanked == "x", "it thanks the sender with the gift id, like the game does")
end


-- ---------------------------------------------------------------- hide, configs, autoexec, rejoin
S.hide_ui = function()
    local W, SAB = setup({})
    local pgui = W.player:FindFirstChild("PlayerGui")
    local tog = pgui:FindFirstChild("SABToggle")
    expect(tog ~= nil, "the floating button has its own layer")
    start(SAB)
    sim(1)
    SAB.U.tgBtn.MouseButton1Click:Fire()
    sim(0.5)
    expect(SAB.U.root.Visible == false, "tapping it hides the window")
    expect(tog.Parent ~= nil and SAB.U.tgRoot.Visible ~= false, "but the button itself stays")
    -- the farm keeps working while hidden
    W.putOnPad("ApplePieButter")
    sim(8)
    expect(names(W.bought) == "ApplePieButter" and #W.waxed == 1, "it keeps farming while hidden")
    SAB.U.tgBtn.MouseButton1Click:Fire()
    sim(0.5)
    expect(SAB.U.root.Visible == true, "tapping again brings it back")
    -- and KILL removes both layers
    click(SAB.U.killB)
    sim(1)
    expect(pgui:FindFirstChild("SABToggle") == nil and findGui(W) == nil, "KILL removes the button too")
end

S.hide_drag = function() -- a real phone touch lands on the button (it covers the frame), so drive it there
    local W, SAB = setup({})
    sim(1)
    local p0 = SAB.U.tgRoot.Position
    local function touch(x, y)
        local inp = { UserInputType = "UserInputType.Touch", Position = Vector3.new(x, y, 0), UserInputState = "UserInputState.Begin" }
        inp.Changed = { Connect = function(_, f) inp._cb = f return { Disconnect = function() end } end }
        return inp
    end
    local inp = touch(100, 100)
    SAB.U.tgBtn.InputBegan:Fire(inp)
    sim(0.1)
    W.uis.InputChanged:Fire({ UserInputType = "UserInputType.Touch", Position = Vector3.new(220, 260, 0) })
    sim(0.1)
    inp.UserInputState = "UserInputState.End"
    inp._cb()
    SAB.U.tgBtn.MouseButton1Click:Fire() -- Roblox also reports a click when the finger lifts over the button
    sim(0.2)
    expect(SAB.U.tgRoot.Position.X.Offset == p0.X.Offset + 120 and SAB.U.tgRoot.Position.Y.Offset == p0.Y.Offset + 160,
        "dragging the button moves it")
    expect(SAB.U.root.Visible == true, "a drag does not count as a tap")
    expect(SAB.S.togPos ~= nil, "and the new spot is remembered")
    -- a plain tap: press, lift without moving, click -> toggles exactly once
    local tap = touch(220, 260)
    SAB.U.tgBtn.InputBegan:Fire(tap)
    sim(0.05)
    tap.UserInputState = "UserInputState.End"
    tap._cb()
    SAB.U.tgBtn.MouseButton1Click:Fire()
    sim(0.2)
    expect(SAB.U.root.Visible == false, "a tap hides the window (once, not twice)")
    -- a release the input object never reports still ends the drag (UserInputService catches it)
    local lost = touch(220, 260)
    SAB.U.tgBtn.InputBegan:Fire(lost)
    W.uis.InputChanged:Fire({ UserInputType = "UserInputType.Touch", Position = Vector3.new(240, 280, 0) })
    W.uis.InputEnded:Fire(lost)
    sim(0.1)
    W.uis.InputChanged:Fire({ UserInputType = "UserInputType.Touch", Position = Vector3.new(400, 400, 0) })
    sim(0.1)
    expect(SAB.U.tgRoot.Position.X.Offset == p0.X.Offset + 140, "after the release it stops following the finger")
    expect(SAB.U.tgRoot.Size.X.Offset == 52, "the button is 52 px (v45)")
end

S.cfg_save_load = function()
    FS = {}
    local W, SAB = setup({})
    sim(1)
    SAB.CFG.Every = 25
    SAB.CFG.Collect = false
    SAB.CFG.Targets = { applepie = true, breakfast = true }
    SAB.U.root.Position = UDim2.new(0, 77, 0, 123)
    SAB.U.cfgName.Text = "night"
    click(SAB.U.cfgSave)
    sim(0.5)
    expect(FS["SAB/configs/night.txt"] ~= nil, "it wrote the config file")
    expect(has(SAB.U.cfgMsg.Text, "saved as night"), "and said so: [" .. SAB.U.cfgMsg.Text .. "]")
    -- mess everything up, then load it back
    SAB.CFG.Every, SAB.CFG.Collect, SAB.CFG.Targets = 99, true, { tiramisu = true }
    click(SAB.U.cfgLoad)
    sim(0.5)
    expect(SAB.CFG.Every == 25, "interval came back (" .. SAB.CFG.Every .. ")")
    expect(SAB.CFG.Collect == false, "toggle came back")
    expect(SAB.CFG.Targets.applepie and SAB.CFG.Targets.breakfast and not SAB.CFG.Targets.tiramisu,
        "the ticked butters came back, and only those")
    expect(SAB.U.secB.Text == "25" and has(SAB.U.colT.Text, "OFF"), "the controls show the loaded values")
    expect(SAB.U.root.Position.X.Offset == 77, "the window went back where it was")
end

S.cfg_autoload = function()
    FS = {}
    local W, SAB = setup({})
    sim(1)
    SAB.CFG.Targets = { cherry = true }
    SAB.CFG.Every = 7
    SAB.U.cfgName.Text = "mine"
    click(SAB.U.cfgSave)
    sim(0.3)
    click(SAB.U.cfgAuto)
    sim(0.3)
    expect(FS["SAB/autoload_o_oFlame3.txt"] == "mine", "it remembered which config to load")
    expect(has(SAB.U.cfgAuto.Text, "mine"), "the button says so: [" .. SAB.U.cfgAuto.Text .. "]")
    click(SAB.U.killB)
    sim(1)
    -- a brand new run must come up with those settings already in place
    local W2 = buildWorld({})
    local SAB2 = runScript(SCRIPT)
    sim(1)
    expect(SAB2.CFG.Every == 7 and SAB2.CFG.Targets.cherry == true and SAB2.CFG.Targets.applepie == nil,
        "the next run loaded the config by itself")
    expect(SAB2.S.autoload == "mine", "and knows which one it was")
    click(SAB2.U.cfgAuto) -- turning it off again
    sim(0.3)
    expect(FS["SAB/autoload_o_oFlame3.txt"] == nil or FS["SAB/autoload_o_oFlame3.txt"] == "", "it can be switched off")
end

S.cfg_autoload_accounts = function() -- six accounts, one executor workspace: each loads its own config
    FS = {}
    FS["SAB/configs/mainc.txt"] = "V|1\nN|Every|11\nT|-\nT|cherry"
    FS["SAB/configs/altc.txt"] = "V|1\nN|Every|22\nT|-\nT|applepie"
    FS["SAB/autoload_o_oFlame3.txt"] = "mainc"
    FS["SAB/autoload_SomeAlt.txt"] = "altc"
    FS["SAB/autoload.txt"] = "altc" -- the old shared file: an account with its own file ignores it
    local W = buildWorld({})
    local SAB = runScript(SCRIPT)
    sim(1)
    expect(SAB.S.autoload == "mainc" and SAB.CFG.Every == 11, "this account loaded its own config (" .. tostring(SAB.S.autoload) .. ")")
    click(SAB.U.cfgAuto) -- off for this account only
    sim(0.3)
    expect(FS["SAB/autoload_SomeAlt.txt"] == "altc", "the other account's choice is untouched")
    click(SAB.U.killB)
    sim(1)
    local W2 = buildWorld({})
    local SAB2 = runScript(SCRIPT)
    sim(1)
    expect(SAB2.S.autoload == nil, "switched off stays off - the old shared file does not take over")
end
S.cfg_autoload_legacy = function() -- an account with no file of its own still reads the old shared one
    FS = {}
    FS["SAB/configs/old.txt"] = "V|1\nN|Every|33\nT|-\nT|cherry"
    FS["SAB/autoload.txt"] = "old"
    local W = buildWorld({})
    local SAB = runScript(SCRIPT)
    sim(1)
    expect(SAB.S.autoload == "old" and SAB.CFG.Every == 33, "the old shared autoload still works")
end

S.autoexec = function()
    FS = {}
    local W, SAB = setup({})
    sim(1)
    click(SAB.U.autoB)
    sim(0.5)
    local stub = FS["autoexec/SAB_autoload.lua"]
    expect(stub ~= nil, "it wrote the autoexec loader")
    expect(has(SAB.U.autoMsg.Text, "installed"), "and said so: [" .. SAB.U.autoMsg.Text .. "]")
    click(SAB.U.killB)
    sim(1)
    -- now prove the loader actually finds and runs a saved copy of the script
    local src = io.open(SCRIPT):read("a")
    FS["scripts/SAB_Farm_v15.lua"] = src
    local W2 = buildWorld({})
    local fn = load(stub)
    expect(fn ~= nil, "the loader is valid Lua")
    fn()
    sim(25) -- GitHub is unreachable here: three tries, then the saved copy
    expect(GENV.SAB ~= nil and findGui(W2) ~= nil, "the loader started the farm on its own")
end

S.rejoin = function()
    FS, QUEUED = {}, {}
    local W = buildWorld({})
    addTeleport(W)
    FS["scripts/SAB_Farm_v15.lua"] = "-- pretend this is the saved script"
    local SAB = runScript(SCRIPT)
    sim(2)
    expect(has(SAB.U.rejMsg.Text, "GitHub") and has(SAB.U.rejMsg.Text, "SAB_Farm_v15.lua"), "it says it restarts from GitHub, with the saved copy as backup: [" .. SAB.U.rejMsg.Text:gsub("\n", " ") .. "]")
    fakeDisconnect(W)
    sim(3)
    expect(W.teleports >= 1, "a disconnect prompt makes it rejoin (" .. W.teleports .. ")")
    expect(W.teleportTo == 80959592833753, "back into the same game")
    expect(#QUEUED == 1 and has(QUEUED[1], "SAB autoloader v2"), "and it queued the loader to start again there")
end

S.rejoin_off = function()
    FS, QUEUED = {}, {}
    local W = buildWorld({})
    addTeleport(W)
    local SAB = runScript(SCRIPT)
    sim(2)
    SAB.CFG.Rejoin = false
    fakeDisconnect(W)
    sim(3)
    expect(W.teleports == 0, "with AUTO REJOIN off it stays put")
    W.guiService.ErrorMessageChanged:Fire()
    sim(2)
    expect(W.teleports == 0, "an error message does not move it either")
    SAB.CFG.Rejoin = true
    click(SAB.U.rejB)
    sim(2)
    expect(W.teleports >= 1, "the REJOIN NOW button still works")
end


-- ---------------------------------------------------------------- starting with nobody watching
S.autostart = function()
    FS = {}
    local W, SAB = setup({})
    sim(3)
    expect(SAB.S.running == true, "a fresh run starts farming on its own")
    W.putOnPad("ApplePieButter")
    sim(8)
    expect(names(W.bought) == "ApplePieButter", "and farms without a single tap")
end

S.autostart_saved = function()
    FS = {}
    local W, SAB = setup({})
    sim(3)
    -- stop it, save, and that is what the config should remember
    click(SAB.U.startB)
    sim(0.5)
    expect(SAB.S.running == false and SAB.CFG.AutoStart == false, "STOP also turns off start-on-load")
    SAB.U.cfgName.Text = "paused"
    click(SAB.U.cfgSave)
    -- now start it again and save that under another name
    click(SAB.U.startB)
    sim(0.5)
    expect(SAB.CFG.AutoStart == true, "START turns it back on")
    SAB.U.cfgName.Text = "running"
    click(SAB.U.cfgSave)
    sim(0.3)
    click(SAB.U.cfgAuto) -- load "running" every launch
    sim(0.3)
    click(SAB.U.killB)
    sim(1)
    -- a brand new session must come up farming, with nobody there
    local W2 = buildWorld({})
    local SAB2 = runScript(SCRIPT)
    sim(4)
    expect(SAB2.S.running == true, "the next run started itself from the saved config")
    W2.putOnPad("ApplePieButter")
    sim(8)
    expect(names(W2.bought) == "ApplePieButter", "and it is really farming")
    -- and the paused config must NOT start
    SAB2.U.cfgName.Text = "paused"
    click(SAB2.U.cfgLoad)
    sim(1)
    expect(SAB2.S.running == false, "loading the paused config stops it again")
end

S.autostart_waits = function() -- the plot is not there yet when the script loads
    FS = {}
    local W = buildWorld({})
    local plots = GAME_SERVICES.Workspace:FindFirstChild("Plots")
    local mine = plots:FindFirstChild("4")
    mine.Parent = nil -- the world is still loading
    local SAB = runScript(SCRIPT)
    sim(5)
    expect(SAB.S.running == false, "it does not start while the plot is missing")
    expect(has(reason(SAB), "waiting") or has(reason(SAB), "plot"), "and says what it is waiting for: [" .. reason(SAB) .. "]")
    mine.Parent = plots -- the plot arrives
    sim(4)
    expect(SAB.S.running == true, "it starts as soon as the plot shows up")
end

S.cap_retry = function() -- stopped by a failure, nobody there to press START again
    FS = {}
    local W, SAB = setup({ placeBroken = true })
    sim(3)
    W.putOnPad("ApplePieButter")
    sim(20)
    expect(SAB.S.capHit == true and SAB.S.running == false, "two failed waxes stop it")
    local restarted = false
    for _ = 1, 340 do -- watch every second for it actually running again
        sim(1)
        if SAB.S.running then restarted = true break end
    end
    expect(restarted, "with auto start on it really is running again 5 minutes later, not just saying so")
end


-- ---------------------------------------------------------------- knowing what is in your hands
S.carry_attribute = function() -- exactly what went wrong in game: plot holder empty, attribute set
    local W, SAB = setup({ carry = "attr" })
    start(SAB)
    sim(2)
    expect(#W.equipped:GetChildren() == 0, "the plot holder is empty, like the real game")
    W.putOnPad("ApplePieButter")
    sim(10)
    expect(names(W.bought) == "ApplePieButter", "bought it")
    expect(names(W.waxed) == "ApplePieButter", "AND waxed it: [" .. names(W.waxed) .. "]")
    expect(not has(SAB.U.log.Text, "hands are empty"), "never said hands are empty")
end

S.carry_character = function() -- the butter hangs off the character instead
    local W, SAB = setup({ carry = "char" })
    start(SAB)
    sim(2)
    W.putOnPad("ApplePieButter")
    sim(10)
    expect(names(W.waxed) == "ApplePieButter", "found it on the character and waxed it")
    expect(SAB.S.carrySrc == nil or SAB.S.carrySrc == "character" or SAB.S.carrySrc == "attribute",
        "it knows where it read that from (" .. tostring(SAB.S.carrySrc) .. ")")
end

S.carry_manual_wax = function() -- the WAX button must work too
    local W, SAB = setup({ carry = "attr" })
    sim(2)
    click(SAB.U.startB) -- stop it, so only the button acts
    W.hold("ApplePieButter")
    sim(1)
    click(SAB.U.plB)
    sim(4)
    expect(names(W.waxed) == "ApplePieButter", "the manual WAX button places it: [" .. names(W.waxed) .. "]")
end

S.carry_gift_attr = function() -- a gift that only shows up as the attribute is still sold, never waxed
    local W, SAB = setup({ carry = "attr" })
    start(SAB)
    sim(2)
    W.give("ChocolateButter")
    sim(20)
    expect(#W.waxed == 0, "not waxed")
    expect(names(W.sold) == "ChocolateButter", "sold: [" .. names(W.sold) .. "]")
end

-- ---------------------------------------------------------------- fits the screen either way up
local function absY(f) return f.AbsolutePosition.Y end
local function absX(f) return f.AbsolutePosition.X end
S.layout_landscape = function()
    local W = buildWorld({ vpx = 960, vpy = 400 }) -- a phone on its side
    local SAB = runScript(SCRIPT)
    sim(2)
    local b = SAB.U.tgRoot
    expect(absY(b) >= 0 and absY(b) <= 400 - 40, "the round button is on screen in landscape (y=" .. absY(b) .. ")")
    expect(absX(b) >= 0 and absX(b) <= 960 - 40, "and across (x=" .. absX(b) .. ")")
    expect(absY(SAB.U.root) >= 0 and absY(SAB.U.root) < 400, "the window too (y=" .. absY(SAB.U.root) .. ")")
end

S.layout_rotate = function()
    local W = buildWorld({ vpx = 420, vpy = 900 }) -- portrait
    local SAB = runScript(SCRIPT)
    sim(2)
    SAB.U.tgRoot.Position = UDim2.new(0, 20, 0, 760) -- you drag it low down
    SAB.U.root.Position = UDim2.new(0, -200, 0, 600) -- and shove the window off the left
    sim(1)
    W_CAM.ViewportSize = Vector3.new(900, 420, 0) -- now turn the phone
    W_CAM:GetPropertyChangedSignal("ViewportSize"):Fire()
    sim(2)
    expect(absY(SAB.U.tgRoot) <= 420 - 40, "the button is pulled back on screen (y=" .. absY(SAB.U.tgRoot) .. ")")
    expect(absY(SAB.U.root) <= 420 - 40, "so is the window (y=" .. absY(SAB.U.root) .. ")")
    expect(absX(SAB.U.root) > -280, "and it is not lost off the left edge (x=" .. absX(SAB.U.root) .. ")")
end

S.layout_saved = function() -- a position saved in portrait must not strand the button in landscape
    FS = {}
    local W = buildWorld({ vpx = 420, vpy = 900 })
    local SAB = runScript(SCRIPT)
    sim(2)
    SAB.U.tgRoot.Position = UDim2.new(0, 30, 0, 800)
    SAB.U.cfgName.Text = "portrait"
    click(SAB.U.cfgSave)
    sim(0.5)
    click(SAB.U.cfgAuto)
    sim(0.5)
    click(SAB.U.killB)
    sim(1)
    local W2 = buildWorld({ vpx = 960, vpy = 400 }) -- reopened on its side
    local SAB2 = runScript(SCRIPT)
    sim(2)
    expect(absY(SAB2.U.tgRoot) <= 400 - 40, "the saved spot is clamped into view (y=" .. absY(SAB2.U.tgRoot) .. ")")
end


S.crate_preexisting = function() -- a crate already sitting on the stand before the script runs
    local W = buildWorld({})
    rollCrate(W, "Picnic", "ApplePieButter", { already = true })
    local SAB = runScript(SCRIPT)
    sim(20)
    expect(W.crateOpened == true, "it found the crate on the stand and opened it")
    sim(10)
    expect(names(W.waxed) == "ApplePieButter", "and waxed what came out")
end

S.crate_spurious = function() -- crate data with no crate of ours must not stall the farm
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    W.evCrate.OnClientEvent:Fire(CRATES.Picnic, false) -- data only, nothing rolled, nothing on the stand
    sim(1)
    W.putOnPad("ApplePieButter")
    sim(10)
    expect(names(W.bought) == "ApplePieButter", "it kept farming instead of hunting a crate that is not there")
    expect(SAB.LEARN.order.Picnic ~= nil, "and still learned the order from it")
end


-- ---------------------------------------------------------------- the crate window itself





-- ---------------------------------------------------------------- hide, configs, autoexec, rejoin

-- ---------------------------------------------------------------- starting with nobody watching

-- ---------------------------------------------------------------- knowing what is in your hands
-- ---------------------------------------------------------------- fits the screen either way up


-- ---------------------------------------------------------------- the crate window itself







-- ---------------------------------------------------------------- the crate window itself
local function shownNow(W) return W.crateFrame.Visible == true end

S.crate_window_closes = function() -- the v18 bug: window left on screen, X dead
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(25)
    expect(W.crateOpened == true, "opened")
    expect(W.crateUI.busy == false, "the game's buttons are not left stuck mid-press")
    expect(not shownNow(W), "the window is not left on screen")
    expect(not W.darken.Visible, "nor the dark layer behind it")
    rollCrate(W, "Picnic", "CinnamonRollButter")
    SAB.CFG.Crates = false
    sim(4)
    youOpenCrate(W)
    sim(0.5)
    expect(shownNow(W), "a window you open yourself shows")
    W.xBtn._vim()
    sim(0.3)
    expect(not shownNow(W), "and its X closes it")
end

S.crate_no_dark = function() -- the v19 bug: darkened screen that eats touches, dead buttons
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(25)
    expect(W.crateOpened == true, "first crate opened")
    expect(not W.darken.Visible, "the screen is not left darkened after it")
    expect(not W.crateUI.open_, "the game's menu really closed, its own way")
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(25)
    expect(W.crateOpened == true, "the NEXT crate opens too (its buttons were not left dead)")
    expect(not has(reason(SAB), "could not press"), "no 'could not press' complaint: [" .. reason(SAB) .. "]")
    expect(not W.darken.Visible and not W.crateFrame.Visible, "and the screen is clear again")
    expect(names(W.waxed) == "ApplePieButter", "the Apple Pie from it was waxed")
end

S.crate_user_window = function() -- you open it: it shows, and it is yours for a minute
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "ApplePieButter")
    SAB.CFG.Crates = false -- so the script does not get there before you
    sim(4)
    youOpenCrate(W)
    SAB.CFG.Crates = true
    sim(1)
    expect(shownNow(W), "your window shows")
    expect(has(reason(SAB), "yours"), "the script says it is yours: [" .. reason(SAB) .. "]")
    sim(30)
    expect(W.crateOpened == false and shownNow(W), "it leaves it alone while you decide")
    sim(40)
    expect(W.crateOpened == true, "after a minute untouched it steps in so rolling is not blocked")
    sim(3)
    expect(not W.darken.Visible, "and the screen is clear afterwards")
end

S.crate_user_after_hidden = function() -- after the script handles one, yours still shows normally
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(25)
    expect(W.crateOpened == true and not shownNow(W), "the script handled one")
    SAB.CFG.Crates = false
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(4)
    youOpenCrate(W)
    sim(1)
    expect(shownNow(W), "then the one you opened yourself is visible")
end

S.crate_stuck_cleanup = function() -- wedged by something else: try the game's X, then tell you
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CinnamonRollButter")
    SAB.CFG.Crates = false
    sim(4)
    youOpenCrate(W)
    sim(0.5)
    W.crateUI.shownAt = -100
    W.openBtn._vim() -- you tap Open
    W.crateUI.busy = true -- and something leaves the game's window busy: it will not close now
    sim(9) -- a window you opened gets a few seconds before it presses X
    expect(W.crateOpened == true, "the crate opened")
    expect((W.xPresses or 0) >= 1, "it tried the game's own X")
    expect(W.crateFrame.Visible == true, "it did NOT hide the game's window behind its back")
    expect(has(SAB.U.log.Text, "tap its X"), "and told you instead")
end


-- ---------------------------------------------------------------- only the crates you tick
S.crate_unticked = function() -- a crate you did not tick is not touched at all
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    local cash0 = W.cash
    local shows0 = W.crateUI.shows
    rollCrate(W, "Sugar Rush", "TiramisuButter")
    sim(4)
    W.putOnPad("ApplePieButter") -- and the farm carries on as normal meanwhile
    sim(14)
    expect((W.cratePrompted or 0) == 0, "it never walked over to the crate")
    expect(W.crateUI.shows == shows0, "its window was never brought up")
    expect(not W.crateOpened and not W.crateDiscarded, "neither opened nor discarded - left to the game")
    expect(names(W.bought) == "ApplePieButter", "and it kept farming: [" .. names(W.bought) .. "]")
    expect(has(SAB.U.log.Text, "not ticked"), "the log says why it left it alone")
end

S.crate_ticked_other = function() -- tick Sugar Rush Crate and it opens that one too
    local W, SAB = setup({})
    SAB.CFG.CrateTicks.sugarrushcrate = true
    SAB.CFG.Targets.tiramisu = true
    start(SAB)
    sim(1)
    rollCrate(W, "Sugar Rush", "TiramisuButter")
    sim(25)
    expect(W.crateOpened == true, "a ticked Sugar Rush Crate is opened")
    expect(names(W.waxed) == "TiramisuButter", "and its ticked Tiramisu waxed")
end

-- ---------------------------------------------------------------- opening with no window at all
S.crate_learn_direct = function()
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CinnamonRollButter") -- first one: by the button, while it watches
    sim(25)
    expect(W.crateOpened == true, "first crate opened by its button")
    expect(SAB.S ~= nil and has(SAB.U.log.Text, "learned how to open crates directly"), "and it learned the call")
    local shows, prompted = W.crateUI.shows, W.cratePrompted or 0
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(20)
    expect(W.crateOpened == true, "the next crate opened")
    expect(W.crateUI.shows == shows, "WITHOUT the game's window ever coming up")
    expect((W.cratePrompted or 0) == prompted, "without even walking to the crate")
    expect(not W.darken.Visible, "the screen stayed clear")
    sim(10)
    expect(names(W.waxed) == "ApplePieButter", "and the Apple Pie was waxed")
end

S.crate_learn_window = function() -- a server that insists the window is up first
    local W, SAB = setup({ crateNeedsView = true })
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(25)
    expect(W.crateOpened == true, "first crate opened by its button")
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(30)
    expect(W.crateOpened == true, "the next one still opens: it brings the window up, then sends the call")
    expect(not W.darken.Visible and not W.crateFrame.Visible, "and the window is gone afterwards")
    expect(has(SAB.U.log.Text, "window up first") or SAB.U.log.Text:find("window up", 1, true),
        "it noted that this server needs the window")
    local rej = W.crateRejected or 0
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(30)
    expect(W.crateOpened == true and (W.crateRejected or 0) == rej, "and does not waste a try going direct again")
end

S.crate_learn_persist = function()
    FS = {}
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(25)
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(25) -- second one direct, so the mode is known too
    sim(25) -- let it save
    click(SAB.U.killB)
    sim(1)
    expect(FS["SAB_order.txt"] and FS["SAB_order.txt"]:find("A|1|InvokeServer", 1, true), "the call was saved to your phone")
    local W2 = buildWorld({})
    local SAB2 = runScript(SCRIPT)
    sim(3)
    local shows = W2.crateUI.shows
    rollCrate(W2, "Picnic", "ApplePieButter")
    sim(20)
    expect(W2.crateOpened == true and W2.crateUI.shows == shows, "a new session opens its very first crate with no window")
end

S.crate_learn_relearn = function() -- the game changes its call: fall back to the button and learn again
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(25)
    W.openWord = "OpenCrate" -- an update changes what Open! sends
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(35)
    expect(W.crateOpened == true, "it still opened, by the button")
    expect(has(SAB.U.log.Text, "did not work") or has(SAB.U.log.Text, "back to pressing"), "after saying the old call stopped working")
    local shows = W.crateUI.shows
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(25)
    expect(W.crateOpened == true and W.crateUI.shows == shows, "then learned the new call and went back to no window")
end

S.crate_learn_manual = function() -- you open one crate yourself; it learns from you
    local W, SAB = setup({})
    SAB.CFG.Crates = false
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(4)
    youOpenCrate(W)
    sim(1)
    W.openBtn._vim() -- your finger on Open!
    sim(5)
    expect(W.crateOpened == true, "your crate opened")
    SAB.CFG.Crates = true
    local shows = W.crateUI.shows
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(20)
    expect(W.crateOpened == true and W.crateUI.shows == shows, "and the script's next crate opened with no window")
end

-- ---------------------------------------------------------------- the CRATES tab
S.crate_menu = function()
    FS = {}
    GENV.SAB_TEST_NOTICK = true
    local W, SAB = setup({ crateTick = false })
    GENV.SAB_TEST_NOTICK = nil
    sim(1)
    click(SAB.U.tabCrt)
    sim(0.5)
    expect(SAB.U.crt.Visible, "the CRATES tab opens")
    local titles = {}
    for _, d in ipairs(SAB.U.crt:GetDescendants()) do
        if d.ClassName == "TextLabel" and d.Text:find("Crate") and d.Parent and d.Parent.ClassName == "TextButton" then titles[#titles + 1] = d.Text:gsub("^%s+", "") end
    end
    expect(#titles == 10, "all ten crates are listed (" .. #titles .. ")")
    expect(titles[1] == "Picnic Crate" and titles[#titles] == "Snack Crate", "best first (v45): " .. tostring(titles[1]) .. " ... " .. tostring(titles[#titles]))
    expect(next(SAB.CFG.CrateTicks) == nil, "no crate ticked by default (v38: BEST CRATE picks the best one)")
    -- tap Sugar Rush Crate's row
    local row
    for _, d in ipairs(SAB.U.crt:GetDescendants()) do
        if d.ClassName == "TextLabel" and d.Text:find("Sugar Rush Crate") then row = d.Parent end
    end
    click(row)
    sim(0.2)
    expect(SAB.CFG.CrateTicks.sugarrushcrate == true, "tapping a crate ticks it")
    -- a crate the game reports for the first time joins the list, priced, in order
    W.evCrate.OnClientEvent:Fire({ rarity = "Galactic", name = "GalaxyCrate", title = "Galaxy Crate", price = 5e18,
        contents = { { butter = "SugarButter", chance = 100 } } }, false)
    sim(1.5)
    titles = {}
    for _, d in ipairs(SAB.U.crt:GetDescendants()) do
        if d.ClassName == "TextLabel" and d.Text:find("Crate") and d.Parent and d.Parent.ClassName == "TextButton" then titles[#titles + 1] = d.Text:gsub("^%s+", "") end
    end
    expect(titles[1] == "Galaxy Crate", "a new crate appears, on top because its rarity is new: " .. tostring(titles[1]))
    -- saved and loaded with a config, including "none ticked"
    SAB.CFG.CrateTicks = {}
    SAB.U.cfgName.Text = "nocrates"
    click(SAB.U.cfgSave)
    sim(0.3)
    SAB.CFG.CrateTicks = { picniccrate = true, dreamcrate = true }
    click(SAB.U.cfgLoad)
    sim(0.3)
    expect(next(SAB.CFG.CrateTicks) == nil, "a config saved with no crates ticked loads with none ticked")
end

S.link_upload = function()
    local W, SAB = setup({})
    sim(1)
    request = function(t)
        LINK_REQ = t
        return { StatusCode = 201, Body = "https://paste.rs/AbC\n" }
    end
    click(SAB.U.linkB)
    sim(1)
    expect(LINK_REQ and LINK_REQ.Url == "https://paste.rs/" and LINK_REQ.Body:find("CRATE OPENING", 1, true), "LINK uploads a fresh dump")
    expect(has(SAB.U.out.Text, "https://paste.rs/AbC"), "and shows the link: [" .. SAB.U.out.Text:gsub("\n", " ") .. "]")
end


S.crate_learn_id = function() -- the game sends a per-crate id: it must be swapped for the next crate's
    local W, SAB = setup({})
    local n = 0
    W.idCrates = true
    -- every crate carries a fresh id; Open! sends that id and the server checks it
    local rc = rollCrate
    rollCrate = function(W2, rar, result, opts)
        n = n + 1
        CRATES[rar].id = "crate-" .. n .. "-x9"
        rc(W2, rar, result, opts)
    end
    local inv = W.crateAction._invoke
    W.crateAction._invoke = function(action, id)
        if W.crateLive and id ~= W.crateLive.id then W.badId = (W.badId or 0) + 1 return false end
        return inv(action)
    end
    local ui = W.crateUI
    -- the game's Open! sends the id too
    for _, c in ipairs(ui.open.Activated.fns) do c.connected = false end
    ui.open.Activated:Connect(function(input)
        if not W.crateFrame.Visible then return end
        W.crateAction:InvokeServer("open", W.crateLive and W.crateLive.id)
    end)
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(25)
    local shows = ui.shows
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(20)
    rollCrate = rc
    expect(W.crateOpened == true and ui.shows == shows, "the next crate opened directly, with its own id")
    expect((W.badId or 0) == 0, "it never sent a stale id")
end


S.crate_learn_giveup = function() -- Open! sends a one-time code: replays can never work, so stop trying
    local W, SAB = setup({})
    local used, n = {}, 0
    local inv = W.crateAction._invoke
    W.crateAction._invoke = function(action, code)
        if code == nil or used[code] then W.replayRejected = (W.replayRejected or 0) + 1 return false end
        used[code] = true
        return inv(action)
    end
    local ui = W.crateUI
    for _, c in ipairs(ui.open.Activated.fns) do c.connected = false end
    ui.open.Activated:Connect(function(input)
        if not W.crateFrame.Visible then return end
        n = n + 1
        W.crateAction:InvokeServer("open", "nonce" .. n .. "q")
    end)
    start(SAB)
    sim(1)
    for i = 1, 5 do
        rollCrate(W, "Picnic", "CinnamonRollButter")
        sim(35)
        expect(W.crateOpened == true, "crate " .. i .. " still opened (by the button)")
    end
    expect(SAB.U.log.Text:find("failed 3 times", 1, true) ~= nil or (W.replayRejected or 0) <= 6,
        "after 3 failed direct tries it stops trying (rejected " .. tostring(W.replayRejected) .. ")")
    local before = W.replayRejected or 0
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(35)
    expect((W.replayRejected or 0) == before, "and no longer wastes time on it")
end


S.crate_no_vim = function() -- an executor without real taps: the fallback must not jam the window
    local W, SAB = setup({ vim = false })
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CinnamonRollButter")
    sim(25)
    expect(W.crateOpened == true, "the crate opened by firing the button")
    expect(W.crateUI.busy == false, "the game's button finished its work (it got a tap position)")
    expect(not W.crateFrame.Visible and not W.darken.Visible, "and the window closed")
end


-- ---------------------------------------------------------------- the game's Auto Roll pass
local AR_RULES = "adv:;butters:ApplePieButter;crates:PicnicCrate"
local function arRoundTrip(proto)
    FS = {}
    -- session 1: a fresh join, you set Auto Roll up once in the game's own menu
    local W, SAB = setup({ arFresh = true, arProto = proto })
    sim(3)
    expect(W.player:GetAttribute("AutoRollOn") == false, "a fresh join starts with Auto Roll off")
    W.youSetAutoRoll(true)
    sim(3)
    expect(SAB.U.log.Text:find("learned an Auto Roll", 1, true) ~= nil, "it learned from what you did")
    expect(SAB.CFG.AutoRoll == true and SAB.CFG.ARrules == AR_RULES, "the switch and your choices follow the game")
    SAB.U.cfgName.Text = "farm"
    click(SAB.U.cfgSave)
    sim(0.5)
    click(SAB.U.cfgAuto)
    sim(0.5)
    click(SAB.U.killB)
    sim(1)
    -- session 2: rejoined, Auto Roll is off again with no choices; nobody touches anything
    local W2 = buildWorld({ arFresh = true, arProto = proto })
    W2.queue = { "SugarButter", "CookieButter" }
    local SAB2 = runScript(SCRIPT)
    sim(15)
    expect(W2.player:GetAttribute("AutoRollRules") == AR_RULES, "your choices are back: " .. tostring(W2.player:GetAttribute("AutoRollRules")))
    expect(W2.player:GetAttribute("AutoRollOn") == true, "and Auto Roll is switched on again")
    sim(8)
    expect(SAB2.S.rolls >= 1, "and it is really rolling (" .. SAB2.S.rolls .. " rolls)")
    return W2, SAB2
end
S.ar_whole = function() arRoundTrip("whole") end
S.ar_ticks = function() arRoundTrip("ticks") end
S.ar_start = function() arRoundTrip("start") end

S.ar_switch = function() -- the script's own switch, both ways
    local W, SAB = setup({ arFresh = true, arProto = "whole" })
    sim(3)
    W.youSetAutoRoll(true)
    sim(3)
    click(SAB.U.arT) -- off
    sim(6)
    expect(W.player:GetAttribute("AutoRollOn") == false and SAB.CFG.AutoRoll == false, "the switch turns the game's Auto Roll off")
    click(SAB.U.arT) -- on
    sim(6)
    expect(W.player:GetAttribute("AutoRollOn") == true and SAB.CFG.AutoRoll == true, "and back on")
end

S.ar_unlearned = function() -- wanted on, but it has never seen how: say so, send nothing
    FS = {}
    FS["SAB/autoload.txt"] = "x"
    FS["SAB/configs/x.txt"] = "V|1\nB|AutoRoll|1\nB|AutoStart|1\nS|rules|" .. AR_RULES .. "\nS|stop|Picnic\nT|-\nT|applepie"
    local W = buildWorld({ arFresh = true, arProto = "whole" })
    local SAB = runScript(SCRIPT)
    sim(15)
    expect((W.arCalls or 0) == 0, "it sends nothing it has not learned")
    expect(SAB.U.arL.Text:find("once in the game", 1, true) ~= nil, "and tells you what to do: [" .. SAB.U.arL.Text .. "]")
end

S.ar_keepon = function()
    local W, SAB = setup({ arFresh = true, arProto = "whole" })
    sim(3)
    W.youSetAutoRoll(true)
    sim(3)
    W.arSetOn(false) -- the game switches it off by itself
    sim(40)
    expect(W.player:GetAttribute("AutoRollOn") == true, "it switches it back on while the pad is empty")
    W.putOnPad("CookieButter") -- something sits on the pad...
    W.arSetOn(false)
    sim(40)
    expect(W.player:GetAttribute("AutoRollOn") == false, "but never while something is on the pad")
end


S.ar_game_still_works = function() -- with the script loaded, the game's own Auto Roll menu must still work
    local W, SAB = setup({ arFresh = true, arProto = "whole" })
    sim(3)
    W.youSetAutoRoll(true)
    sim(3)
    expect(W.player:GetAttribute("AutoRollRules") == "adv:;butters:ApplePieButter;crates:PicnicCrate",
        "your choices in the game's menu reached the server")
    expect(W.player:GetAttribute("AutoRollOn") == true, "and switching it on in the game worked")
end

S.hook_passes_everything = function() -- every remote the game fires still arrives as itself
    local W, SAB = setup({})
    sim(3)
    SERVER_CALLS = {}
    W.arRemote:FireServer("toggle")
    W.crateAction:InvokeServer("discard")
    W.evSell:FireServer()
    sim(2)
    local got = {}
    for _, c in ipairs(SERVER_CALLS) do got[#got + 1] = c.name .. ":" .. tostring(c.method) end
    local txt = table.concat(got, " ")
    expect(txt:find("AutoRollAction:FireServer", 1, true) ~= nil, "AutoRollAction arrived as FireServer")
    expect(txt:find("CrateAction:InvokeServer", 1, true) ~= nil, "CrateAction arrived as InvokeServer")
    expect(txt:find("SellSquishy:FireServer", 1, true) ~= nil, "others pass straight through: [" .. txt .. "]")
end


---------------------------------------------------------------- v25: crates since the Nov update
S.crate_far_refused = function() -- the mock behaves like today's server
    local W, SAB = setup({})
    sim(1)
    SAB.CFG.Crates = false
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(4)
    local hrp = W.player.Character.HumanoidRootPart
    hrp.CFrame = CFrame.new(W.crateStand.Spot.Position + Vector3.new(40, 0, 0))
    local r = W.crateAction:InvokeServer("open")
    expect(type(r) == "table" and r.ok == false and W.crateOpened ~= true, "from 40 studs away the server refuses")
    hrp.CFrame = CFrame.new(W.crateStand.Spot.Position + Vector3.new(3, 0, 0))
    r = W.crateAction:InvokeServer("open")
    expect(type(r) == "table" and r.ok == true and r.prize == "ApplePieButter", "next to the stand it opens and names the prize")
end
S.crate_slow_land = function() -- v26 overnight stall: the crate sat on the pad 30 s before landing
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "ApplePieButter", { delay = 30 })
    local onPad = mkp("Model", "PicnicCrate", W.rolled) -- the pad shows the crate until it lands
    task.delay(29.9, function() onPad.Parent = nil end)
    sim(29)
    expect((SAB.CRATE.summonFails or 0) == 0, "no failures counted while it had not landed (" .. tostring(SAB.CRATE.summonFails) .. ")")
    expect(has(SAB.S.reason, "waiting for it to land"), "says it is landing: " .. SAB.S.reason)
    sim(10)
    expect(W.crateOpened == true, "opened once it landed")
    expect(not has(SAB.S.reason, "by hand"), "never asks you to open it: " .. SAB.S.reason)
end
S.crate_lockout_recovers = function() -- the overnight state (3 failures) clears by itself
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    W.crateStand.Spot.Name = "Hidden"
    rollCrate(W, "Picnic", "ApplePieButter", { noPrompt = true })
    sim(5)
    SAB.CRATE.summonFails, SAB.CRATE.lastFail = 3, _G.tick() -- exactly what the phone showed this morning
    sim(2)
    expect(has(SAB.S.reason, "trying again in"), "says it will try again: " .. SAB.S.reason)
    W.crateStand.Hidden.Name = "Spot"
    W.cratePrompt.Enabled, W.cratePrompt.ObjectText = true, "Picnic Crate"
    sim(60)
    expect(W.crateOpened == true, "it tried again by itself and opened it: " .. SAB.S.reason)
    expect(W.crateDiscarded ~= true, "not discarded")
end
S.crate_giveup_discard = function() -- a crate that never opens is discarded after 10 min so rolling goes on
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    W.openWord = "nope" -- the server never opens it
    rollCrate(W, "Picnic", "ApplePieButter", { noPrompt = true })
    sim(400)
    expect(W.crateDiscarded ~= true and W.crateOpened ~= true and SAB.CRATE.waiting, "still trying at ~7 min: " .. SAB.S.reason)
    sim(260)
    expect(W.crateDiscarded == true, "discarded after 10 min")
    expect(has(table.concat(SAB.logAll, "\n"), "DISCARDED Picnic Crate after 10 min"), "and says so in the log")
    expect(not SAB.CRATE.waiting, "nothing left waiting")
end
S.perf_calm = function() -- NO ANIMATIONS: only the game's eye-candy loops stop, and they come back
    local W, SAB = setup({})
    local RunS = game:GetService("RunService")
    local ENV = {}
    getfenv = function(f) return ENV[f] or {} end
    local function fakeScript(path) return { GetFullName = function() return path end } end
    local n = { glaze = 0, squish = 0, plot = 0 }
    local fg = function() n.glaze = n.glaze + 1 end
    local fs = function() n.squish = n.squish + 1 end
    local fp = function() n.plot = n.plot + 1 end
    ENV[fg] = { script = fakeScript("Players.o_oFlame3.PlayerScripts.LocalScript.GlazeHandler") }
    ENV[fs] = { script = fakeScript("Players.o_oFlame3.PlayerScripts.LocalScript.SquishyHandler") }
    ENV[fp] = { script = fakeScript("Players.o_oFlame3.PlayerScripts.LocalScript.PlotHandler") }
    RunS.Heartbeat:Connect(fg) RunS.Heartbeat:Connect(fs) RunS.Heartbeat:Connect(fp)
    sim(1)
    local g0, p0 = n.glaze, n.plot
    expect(g0 > 0 and p0 > 0, "all three run at first")
    click(SAB.U.pfCalm)
    sim(0.2)
    local g1, s1, p1 = n.glaze, n.squish, n.plot
    sim(2)
    expect(n.glaze == g1 and n.squish == s1, "glaze + stack squish loops stopped")
    expect(n.plot > p1, "the game's plot logic still runs")
    expect(SAB.U.pfCalm.Text == "NO ANIMATIONS: ON", "button: " .. SAB.U.pfCalm.Text)
    click(SAB.U.pfCalm)
    sim(1)
    expect(n.glaze > g1 and n.squish > s1, "switched off: they run again")
    click(SAB.U.pfCalm)
    sim(0.5)
    local g2 = n.glaze
    click(SAB.U.killB)
    sim(1)
    expect(n.glaze > g2, "KILL puts them back too")
    getfenv = nil
end
S.perf_calm_walk = function() -- NO ANIMATIONS stops the pet walker: adopted pets used to freeze at the pen for good
    local W, SAB = setup({})
    debug.getupvalues = debug.getupvalues or function(f)
        local t, i = {}, 1
        while true do local n, v = debug.getupvalue(f, i) if not n then break end t[i] = v i = i + 1 end
        return t
    end
    -- a walker like the game's (PetHandler.Walker): its frame loop is what NO ANIMATIONS stops
    local all = {}
    local Wk = {}
    Wk.__index = Wk
    function Wk.new(model, pos) local w = setmetatable({ model = model, position = pos, target = nil }, Wk) all[w] = true return w end
    function Wk.walkTo(self, t, sp, cb) self.target, self.onArrive = t, cb end
    function Wk.teleport(self, p) self.position = p end
    function Wk.render(self) end
    function Wk.destroy(self) self.destroyed = true all[self] = nil end
    local ps = W.player:FindFirstChild("PlayerScripts") or mkp("Folder", "PlayerScripts", W.player)
    local ls = ps:FindFirstChild("LocalScript") or mkp("LocalScript", "LocalScript", ps)
    local ph = ls:FindFirstChild("PetHandler") or mkp("ModuleScript", "PetHandler", ls)
    mkp("ModuleScript", "Walker", ph)._module = Wk
    local pm = mkp("Folder", "PetModels", GAME_SERVICES.Workspace)
    local function petModel(label)
        local m = mkp("Model", "Unicorn", pm)
        local body = mkp("Part", "Body", m)
        local bb = mkp("BillboardGui", "PetBillboard", body)
        mkp("TextLabel", "TimerLabel", bb, { Text = label })
        return m
    end
    -- 2 adoptions already stuck on their way home, 1 pen pet stopped mid-wander
    local a1 = Wk.new(petModel("to Zay's plot!"), Vector3.new(0, 0, 0)) a1:walkTo(Vector3.new(50, 0, 0), 6, function() error("not for stuck ones") end)
    local a2 = Wk.new(petModel("to o_oFlame3's plot!"), Vector3.new(0, 0, 0)) a2:walkTo(Vector3.new(60, 0, 0), 6, function() end)
    local pen = Wk.new(petModel("12m 00s"), Vector3.new(1, 0, 1)) pen:walkTo(Vector3.new(5, 0, 5), 2)
    click(SAB.U.pfCalm)
    sim(0.5)
    expect(a1.model.Parent == nil and a2.model.Parent == nil and a1.destroyed, "the stuck adoption walks are cleared")
    expect(pen.model.Parent == pm and pen.target == nil and pen.position.X == 5 and pen.position.Z == 5, "the pen pet is put where it was going, not removed")
    local arrived = false
    local a3 = Wk.new(petModel("to Zay's plot!"), Vector3.new(0, 0, 0))
    a3:walkTo(Vector3.new(70, 0, 0), 6, function() arrived = true end)
    sim(0.1)
    expect(arrived and a3.position.X == 70 and a3.target == nil, "a new adoption arrives at once: the game hands it over")
    click(SAB.U.pfCalm)
    sim(0.5)
    local a4 = Wk.new(petModel("to Zay's plot!"), Vector3.new(0, 0, 0))
    a4:walkTo(Vector3.new(80, 0, 0), 6)
    expect(a4.target ~= nil and a4.target.X == 80, "switched off: pets walk again (the game's own walkTo)")
end
S.buy_missed_retry = function() -- the server ignores the first press (just teleported in): again in ~1 s, not 8
    local W, SAB = setup({ autoOn = true })
    tick(SAB, "applepie", true)
    W.queue = { "ApplePieButter" }
    W.nextRollAt = CLOCK + 2
    W.ignoreBuys = 2 -- both ways of pressing are ignored once
    start(SAB)
    local t0 = CLOCK
    while #W.bought == 0 and CLOCK - t0 < 20 do sim(0.25) end
    expect((W.ignoredBuys or 0) >= 1, "a press was ignored")
    expect(names(W.bought) == "ApplePieButter", "then bought: [" .. names(W.bought) .. "]")
    expect(CLOCK - t0 < 11, ("bought %.1fs after start (the old 8 s wait made it ~15)"):format(CLOCK - t0))
    expect(not has(table.concat(SAB.logAll, "\n"), "cash short"), "never called it a cash problem")
end
S.crate_near = function()
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(6)
    expect(W.crateOpened == true, "the Picnic crate was opened")
    expect((W.cratePrompted or 0) == 0, "without pressing its prompt (no window)")
    expect(W.viewing ~= true, "its window never came up")
    expect((W.crateFar or 0) == 0, "it never asked from too far away (" .. tostring(W.crateFar) .. ")")
    expect(SAB.S.crates == 1, "counted it")
    local lg = table.concat(SAB_LOGS and SAB_LOGS() or {}, "\n")
    sim(14)
    expect(names(W.waxed) == "ApplePieButter", "and waxed the Apple Pie it gave: [" .. names(W.waxed) .. "]")
end
S.crate_near_lag = function() -- the prompt stays lit after the crate is gone: no second go at it
    local W, SAB = setup({})
    W.promptLag = 2
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "CantaloupeButter")
    sim(15)
    expect(W.crateOpened == true and SAB.S.crates == 1, "opened once and counted once (" .. SAB.S.crates .. ")")
    expect((SAB.CRATE.nearFails or 0) == 0, "no failed tries afterwards (" .. tostring(SAB.CRATE.nearFails) .. ")")
    expect(not has(SAB.U.log.Text, "would not open"), "nothing about a refusal in the log")
    expect((W.crateActions or 0) == 1, "asked the server once (" .. tostring(W.crateActions) .. ")")
end
S.crate_near_unticked = function()
    local W, SAB = setup({})
    start(SAB)
    sim(1)
    rollCrate(W, "Sugar Rush", "TiramisuButter")
    sim(15)
    expect(W.crateOpened ~= true, "a crate that is not ticked is left alone")
    expect((W.crateActions or 0) == 0, "not even asked about")
end
S.crate_near_fallback = function() -- a server that again wants the window up: falls back to it
    local W, SAB = setup({ crateNeedsView = true })
    start(SAB)
    sim(1)
    rollCrate(W, "Picnic", "ApplePieButter")
    sim(25)
    expect(W.crateOpened == true, "opened through the window instead")
    expect((SAB.CRATE.nearFails or 0) == 1, "after the stand way was refused once (" .. tostring(SAB.CRATE.nearFails) .. ")")
end

---------------------------------------------------------------- v25: pets
local function petWorld(o, cash)
    local W, SAB = setup({ cash = cash or 1e20, waxTime = o.waxTime })
    setupPets(W, o)
    sim(1)
    return W, SAB
end
local function countIn(list, f) local n = 0 for _, v in ipairs(list) do if f(v) then n = n + 1 end end return n end
S.pet_adopt = function()
    local W, SAB = petWorld({})
    SAB.CFG.PetBuy = true
    SAB.CFG.Pets = { Koala = { b = true }, Capybara = { b = true, g = true } }
    local frog, koala, capy, bigCapy = W.addSpawn("Frog"), W.addSpawn("Koala"), W.addSpawn("Capybara", ""), W.addSpawn("Capybara", "Big")
    sim(4)
    local got = {}
    for _, p in ipairs(W.pd.pets) do got[#got + 1] = (p.variant ~= "" and p.variant .. " " or "") .. p.name end
    table.sort(got)
    expect(table.concat(got, ",") == "Big Capybara,Koala", "adopted the Koala and only the Big Capybara: [" .. table.concat(got, ",") .. "]")
    expect(frog:GetAttribute("A_471277440") == nil, "the Frog (not ticked) was left")
    expect(capy:GetAttribute("A_471277440") == nil, "the plain Capybara was left (BIG only)")
    sim(20)
    expect(#W.adopts == 2, "never asked twice for the same pen pet (" .. #W.adopts .. " asks)")
end
S.pet_adopt_money = function()
    local W, SAB = petWorld({}, 1e6)
    SAB.CFG.PetBuy = true
    SAB.CFG.Pets = { Koala = { b = true } }
    W.addSpawn("Koala")
    sim(6)
    expect(#W.adopts == 0, "no adopt asked for while short of money")
    expect(has(SAB.PX.buyMsg, "need $"), "says how much it needs: [" .. tostring(SAB.PX.buyMsg) .. "]")
    W.cash = 1e12
    W.player:SetAttribute("BoardValueMoney", W.cash)
    sim(8)
    expect(#W.pd.pets == 1, "adopted once the money was there")
end
S.pet_adopt_full = function()
    local W, SAB = petWorld({ maxOwned = 1, pets = { { id = "1", name = "Frog", variant = "" } } })
    SAB.CFG.PetBuy = true
    SAB.CFG.Pets = { Koala = { b = true } }
    W.addSpawn("Koala")
    sim(6)
    expect(#W.adopts == 0, "no adopt with a full pet bag")
    expect(has(SAB.PX.buyMsg, "1/1"), "says the bag is full: [" .. tostring(SAB.PX.buyMsg) .. "]")
end
S.pet_adopt_off = function()
    local W, SAB = petWorld({})
    SAB.CFG.Pets = { Koala = { b = true } }
    W.addSpawn("Koala")
    sim(6)
    expect(#W.adopts == 0, "with AUTO ADOPT off nothing is adopted")
end
S.pet_wish = function()
    PET_INFO.Wish.maxStacks = 1 -- (the game before stacking: one wish per pet)
    local W, SAB = petWorld({})
    W.othersWish("Unicorn", 30) -- someone else's wish, 30 s left
    SAB.CFG.PetWish = true
    SAB.CFG.Pets = { Snail = { w = true }, Unicorn = { w = true } }
    local t0 = CLOCK
    sim(3)
    expect(countIn(W.wishCalls, function(c) return c[2] == "Snail" end) == 1, "wished for the Snail straight away")
    expect(countIn(W.wishCalls, function(c) return c[2] == "Unicorn" end) == 0, "left the Unicorn alone while someone's wish runs")
    sim(t0 + 34 - CLOCK)
    local u = {}
    for _, c in ipairs(W.wishCalls) do if c[2] == "Unicorn" then u[#u + 1] = c[3] - t0 end end
    expect(#u == 1 and u[1] >= 30 and u[1] <= 31.6, "wished for the Unicorn within 1.6 s of that wish ending (" .. tostring(u[1]) .. ")")
    sim(t0 + 1203 - CLOCK)
    expect(countIn(W.wishCalls, function(c) return c[2] == "Snail" end) == 2, "renewed the Snail when its 20 min ran out")
    expect(#W.wishCalls <= 4, "no spamming (" .. #W.wishCalls .. " calls)")
end
S.pet_wish_race = function() -- another player grabs it the moment it ends: no error, just waits
    PET_INFO.Wish.maxStacks = 1 -- (the game before stacking: one wish per pet)
    local W, SAB = petWorld({})
    W.othersWish("Snail", 5)
    SAB.CFG.PetWish = true
    SAB.CFG.Pets = { Snail = { w = true } }
    local t0 = CLOCK
    task.delay(4.99, function() W.othersWish("Snail", 60) end)
    sim(30)
    local lg = SAB.U.log.Text
    expect(not has(lg, "wish Snail failed") and not has(lg, "wish failed"), "nothing alarming in the log")
    expect(countIn(W.wishCalls, function(c) return c[2] == "Snail" end) <= 1, "it did not hammer the server")
    sim(40)
    expect(countIn(W.wishCalls, function(c) return c[2] == "Snail" and c[3] - t0 >= 64.98 and c[3] - t0 < 67 end) == 1,
        "and took it as soon as the other wish ended (" .. (function() local o = {} for _, c in ipairs(W.wishCalls) do o[#o + 1] = string.format("%.2f", c[3] - t0) end return table.concat(o, ",") end)() .. ")")
end
S.pet_wish_credit = function()
    PET_INFO.Wish.maxStacks = 1 -- (the game before stacking: one wish per pet)
    local W, SAB = petWorld({ credits = 1 })
    local cash0 = W.cash
    SAB.CFG.PetWish = true
    SAB.CFG.Pets = { Snail = { w = true } }
    sim(3)
    expect(W.wishCalls[1] and W.wishCalls[1][1] == "wishCredit", "used the free wish first")
    expect(W.cash == cash0, "no money spent")
end
S.pet_wish_money = function()
    PET_INFO.Wish.maxStacks = 1 -- (the game before stacking: one wish per pet)
    local W, SAB = petWorld({}, 1e10)
    SAB.CFG.PetWish = true
    SAB.CFG.Pets = { Snail = { w = true } }
    sim(5)
    expect(#W.wishCalls == 0, "no wish when it cannot pay 2x the price")
    expect(has(SAB.PX.wishMsg, "need $"), "says what it needs: [" .. tostring(SAB.PX.wishMsg) .. "]")
end

---------------------------------------------------------------- v25: teams
local TEAMS = { { name = "money", pets = { "1", "2" } }, { name = "glaze", pets = { "3", "4" } }, { name = "time", pets = { "5", "6" } } }
local TATTR = { money = { PetIncomeMult = 1.5 }, glaze = { PetGlazeBonus = 0.095, PetIncomeMult = 1.5 }, time = { PetWaxSpeed = 0.425 } }
local function teamWorld(waxTime)
    local W, SAB = petWorld({ teams = TEAMS, equipped = { "1", "2" }, teamAttrs = TATTR, waxTime = waxTime })
    SAB.CFG.Teams, SAB.CFG.TeamNormal, SAB.CFG.TeamGlaze, SAB.CFG.GlazeLead = true, "money", "glaze", 45
    GENV.SAB_GLAZELEAD = false -- (Dec 24: the 20 s cap has its own test, team_lead_cap)
    return W, SAB
end
local function runWax(W, k, secs, nm) -- a wax that finishes in secs at the speed worn now
    local pp = W.stations[k]
    local h = pp.Parent
    local st = h.Parent
    local m = Instance.new("Model")
    m.Name = nm or "ApplePieButter"
    m.Parent = h
    pp.Enabled = false
    W.startPour(st, pp, h, m.Name, secs * W.waxMult(false))
    return st
end
S.team_glaze = function()
    local W, SAB = teamWorld()
    runWax(W, 3, 100)
    sim(30)
    expect(W.petTeamName() == "money", "money team while the wax has 70 s left")
    sim(26) -- 44 s left
    expect(W.petTeamName() == "glaze", "glaze team on with 44 s left")
    sim(50)
    expect(#W.glazeRolls == 1 and W.glazeRolls[1].team == "glaze" and W.glazeRolls[1].glaze == 0.095,
        "the glaze was rolled with the glaze team on (" .. tostring(W.glazeRolls[1] and W.glazeRolls[1].team) .. ")")
    sim(5)
    expect(W.petTeamName() == "money", "money team back after it finished")
end
S.team_lead_cap = function() -- (Dec 24) the lead is capped (20 s here; 4 s since Dec 25: team_tail) unless switched off
    local W, SAB = teamWorld()
    GENV.SAB_GLAZELEAD = 20
    runWax(W, 3, 100)
    sim(70) -- 30 s left
    expect(W.petTeamName() == "money", "money team still on with 30 s left")
    sim(14) -- 16 s left
    expect(W.petTeamName() == "glaze", "glaze team on with 16 s left")
    sim(25)
    expect(#W.glazeRolls == 1 and W.glazeRolls[1].team == "glaze", "the glaze was still rolled with the glaze team on")
    local st = runWax(W, 5, 4000)
    sim(20)
    W.help(st, 60) -- a help can take it down to 60 s, never lower
    sim(75)
    expect(#W.glazeRolls == 2 and W.glazeRolls[2].team == "glaze", "after a help to 60 s too")
    sim(5)
    expect(W.petTeamName() == "money", "money team back")
end
S.team_tail = function() -- (Dec 25) the glaze is rolled when the butter lands, ~3 s after the station clears
    local function world(tail, waxes)
        local W, SAB = teamWorld()
        GENV.SAB_GLAZELEAD, GENV.SAB_GLAZETAIL = nil, tail
        for i, s in ipairs(waxes) do runWax(W, i + 1, s) end
        return W, SAB
    end
    local W = world(nil, { 60 })
    sim(45)
    expect(W.petTeamName() == "money", "15 s left: the money team is still on")
    sim(26)
    local l = W.glazeLands or {}
    expect(#l == 1 and l[1].team == "glaze", "glaze team on when the butter lands (" .. tostring(l[1] and l[1].team) .. ")")
    sim(5)
    expect(W.petTeamName() == "money", "money team back after the landing")
    local W2 = world(nil, { 60, 61, 64, 90 })
    sim(115)
    local n = 0
    for _, x in ipairs(W2.glazeLands or {}) do if x.team == "glaze" then n = n + 1 end end
    expect(#(W2.glazeLands or {}) == 4 and n == 4, "finishes close together: every landing covered (" .. n .. "/4)")
    local W3 = world(nil, {}) -- no countdown to read: nobody covers the finish, the tail still covers the landing
    local st = runWax(W3, 4, 50)
    W3.labelFrozen = { [st] = true }
    sim(65)
    l = W3.glazeLands or {}
    expect(#l == 1 and l[1].team == "glaze", "an uncovered finish: glaze team on before it lands (" .. tostring(l[1] and l[1].team) .. ")")
    GENV.SAB_GLAZEANY = false
    local W4 = world(1.5, { 60 })
    sim(75)
    l = W4.glazeLands or {}
    expect(#l == 1 and l[1].team == "money", "switched off: off again 1.5 s after the finish, as before")
    GENV.SAB_GLAZETAIL, GENV.SAB_GLAZEANY = nil, nil
end
S.team_help = function() -- a help drops a long wax to 60 s left: the glaze team still makes it
    local W, SAB = teamWorld()
    local st = runWax(W, 5, 4000)
    sim(20)
    expect(W.petTeamName() == "money", "money team on a long wax")
    W.help(st, 60)
    sim(17)
    expect(W.petTeamName() == "glaze", "glaze team on within the lead after the help")
    sim(50)
    expect(W.glazeRolls[1] and W.glazeRolls[1].team == "glaze", "rolled with the glaze team")
end
S.team_many = function() -- two waxes finishing 20 s apart: glaze stays on across both
    local W, SAB = teamWorld()
    runWax(W, 2, 60)
    runWax(W, 7, 80)
    sim(100)
    expect(#W.glazeRolls == 2 and W.glazeRolls[1].team == "glaze" and W.glazeRolls[2].team == "glaze", "both rolled with the glaze team")
    sim(5)
    expect(W.petTeamName() == "money", "then money again")
end
S.team_wax_place = function() -- the WAX team is on while a butter is placed
    local W, SAB = teamWorld(3000)
    SAB.CFG.TeamWax = "time"
    W.autoOn, W.queue = true, { "ApplePieButter" }
    W.nextRollAt = CLOCK + 1
    start(SAB)
    sim(30)
    expect(#W.waxed == 1, "placed the Apple Pie")
    expect(W.waxed[1] and W.waxed[1].waxSpeed == 0.425, "with the time team's wax speed (" .. tostring(W.waxed[1] and W.waxed[1].waxSpeed) .. ")")
    sim(5)
    expect(W.petTeamName() == "money", "money team back afterwards")
end
S.team_wax_early = function() -- (Dec 24) the wax team goes on while the butter is being bought
    local function run(off)
        local W, SAB = teamWorld(3000)
        GENV.SAB_EARLYWAX = off
        SAB.CFG.TeamWax = "time"
        W.autoOn, W.queue = true, { "ApplePieButter" }
        W.nextRollAt = CLOCK + 1
        start(SAB)
        local at, bought, waxed, early
        for _ = 1, 600 do
            sim(0.05)
            if not bought and SAB.S.bought == 1 then bought, early = CLOCK, W.petTeamName() == "time" end
            if not waxed and #W.waxed == 1 then waxed = CLOCK break end
        end
        return W, waxed and bought and (waxed - bought), early, SAB
    end
    local W, d, early = run(nil)
    expect(early and d, "wax team on by the time it is bought")
    expect(W.waxed[1].waxSpeed == 0.425, "placed with it (" .. tostring(W.waxed[1].waxSpeed) .. ")")
    sim(5)
    expect(W.petTeamName() == "money", "money team back afterwards")
    local W2, d2, early2 = run(false)
    expect(d2 and not early2 and W2.waxed[1].waxSpeed == 0.425, "switched off: after the buy, as before")
    expect(d and d2 and d < d2 - 0.25, ("quicker from the buy to the wax: %.2f s, was %.2f s"):format(d or -1, d2 or -1))
    GENV.SAB_EARLYWAX = nil
end
S.team_place_waits = function() -- a glaze finish is due: placing waits for it
    local W, SAB = teamWorld(3000)
    SAB.CFG.TeamWax = "time"
    runWax(W, 1, 40)
    W.autoOn, W.queue = true, { "ApplePieButter" }
    W.nextRollAt = CLOCK + 1
    start(SAB)
    sim(12)
    expect(#W.waxed == 0 and has(reason(SAB), "glaze"), "waits while the glaze team covers a finish: [" .. reason(SAB) .. "]")
    sim(60)
    expect(#W.waxed == 1 and W.waxed[1].waxSpeed == 0.425, "then places with the time team")
    expect(W.glazeRolls[1] and W.glazeRolls[1].team == "glaze", "and the finish had the glaze team")
end
S.team_off = function()
    local W, SAB = teamWorld()
    SAB.CFG.Teams = false
    runWax(W, 3, 30)
    sim(60)
    expect(#W.teamCalls == 0, "AUTO TEAMS off: no team switches")
end
S.cfg_pets_teams = function()
    local W, SAB = teamWorld()
    SAB.CFG.Pets = { Snail = { w = true, b = true }, Capybara = { b = true, g = true } }
    SAB.CFG.PetBuy, SAB.CFG.PetWish, SAB.CFG.TeamWax, SAB.CFG.GlazeLead = true, true, "time", 30
    SAB.U.cfgName.Text = "pets"
    click(SAB.U.cfgSave)
    sim(1)
    SAB.CFG.Pets, SAB.CFG.PetBuy, SAB.CFG.PetWish, SAB.CFG.Teams = {}, false, false, false
    SAB.CFG.TeamNormal, SAB.CFG.TeamGlaze, SAB.CFG.TeamWax, SAB.CFG.GlazeLead = "", "", "", 45
    click(SAB.U.cfgLoad)
    sim(1)
    local C = SAB.CFG
    expect(C.Pets.Snail and C.Pets.Snail.w and C.Pets.Snail.b and not C.Pets.Snail.g, "Snail: buy + wish came back")
    expect(C.Pets.Capybara and C.Pets.Capybara.b and C.Pets.Capybara.g and not C.Pets.Capybara.w, "Capybara: buy, Big only")
    expect(C.PetBuy and C.PetWish and C.Teams, "switches came back")
    expect(C.TeamNormal == "money" and C.TeamGlaze == "glaze" and C.TeamWax == "time" and C.GlazeLead == 30, "teams and lead came back")
end
S.ui_pets = function()
    local W, SAB = petWorld({})
    click(SAB.U.tabPet)
    sim(1)
    local PX = SAB.PX
    expect(PX.built and PX.rows and PX.rows.Snail ~= nil, "the PETS list was built")
    click(PX.rows.Koala.b) -- (v45: one chip, off -> any size -> Big only -> off)
    expect(SAB.CFG.Pets.Koala and SAB.CFG.Pets.Koala.b and not SAB.CFG.Pets.Koala.g and PX.rows.Koala.b.Text == "Any size", "first tap: any size")
    click(PX.rows.Koala.b)
    click(PX.rows.Snail.w)
    expect(SAB.CFG.Pets.Koala and SAB.CFG.Pets.Koala.b and SAB.CFG.Pets.Koala.g, "BUY and BIG set on the Koala")
    expect(PX.rows.Koala.b.Text == "Big only" and PX.rows.Koala.st.b == "BIG", "the chip reads Big only")
    expect(SAB.CFG.Pets.Snail and SAB.CFG.Pets.Snail.w, "WISH set on the Snail")
    click(PX.rows.Snail.w)
    expect(SAB.CFG.Pets.Snail == nil, "and cleared again")
    click(SAB.U.pbT)
    expect(SAB.CFG.PetBuy == true and SAB.U.pbT.Text == "AUTO ADOPT: ON", "AUTO ADOPT switch")
    W.othersWish("Koala", 300)
    sim(2)
    expect(has(PX.rows.Koala.desc.Text, "wishing 5m"), "running wishes show on the row: [" .. PX.rows.Koala.desc.Text .. "]")
end
S.ui_teams = function()
    local W, SAB = petWorld({ teams = TEAMS, equipped = { "1", "2" }, teamAttrs = TATTR })
    click(SAB.U.tabTeam)
    sim(1)
    local TM = SAB.TM
    expect(TM.built, "the TEAMS tab was built")
    click(SAB.U.tmT)
    expect(SAB.CFG.Teams and SAB.CFG.TeamNormal == "money", "AUTO TEAMS on starts from the team you wear")
    click(TM.pick.TeamGlaze)
    expect(SAB.CFG.TeamGlaze == "money", "picker steps to the first team")
    click(TM.pick.TeamGlaze)
    expect(SAB.CFG.TeamGlaze == "glaze" and TM.pick.TeamGlaze.Text == "glaze", "and on to glaze")
    runWax(W, 4, 500)
    sim(2)
    expect(has(SAB.U.tmList.Text, "st 4") and has(SAB.U.tmList.Text, "8:1"), "your waxes are listed with time left: [" .. SAB.U.tmList.Text .. "]")
end

---------------------------------------------------------------- v25: smoother running
local function perfWorld()
    local W, SAB = setup({})
    local plotM = W.plot
    W.bb1 = Instance.new("BillboardGui") W.bb1.Name = "IncomeGui" W.bb1.Enabled = true W.bb1.Parent = plotM
    W.pe1 = Instance.new("ParticleEmitter") W.pe1.Name = "Sparkles" W.pe1.Enabled = true W.pe1.Parent = plotM
    W.mainGui = Instance.new("ScreenGui") W.mainGui.Name = "MainGui" W.mainGui.Enabled = true
    W.mainGui.Parent = W.player.PlayerGui
    sim(1)
    return W, SAB
end
S.perf_lite = function()
    local W, SAB = perfWorld()
    click(SAB.U.pfLite)
    sim(2)
    expect(W.bb1.Enabled == false and W.pe1.Enabled == false, "LITE turned off floating labels and sparkles")
    expect(W.blur.Enabled == false and W.lighting.GlobalShadows == false and W.terrain.Decoration == false, "and the lighting extras")
    local late = Instance.new("BillboardGui") late.Name = "InfoGui" late.Enabled = true late.Parent = W.plot
    sim(2)
    expect(late.Enabled == false, "a label that appears later is turned off too")
    expect(SAB.U.pfLite.Text == "LITE MODE: ON", "button says ON")
    -- a wax station timer that was off when LITE began; the game switches it on when a wax starts
    local timer = Instance.new("BillboardGui") timer.Name = "TimerGui" timer.Enabled = false timer.Parent = W.plot
    sim(2)
    timer.Enabled = true -- the game
    sim(1.5) -- (a sweep once a second, no watcher per label)
    expect(timer.Enabled == false, "a timer the game switches on later stays off")
    click(SAB.U.pfLite)
    sim(1)
    expect(W.bb1.Enabled and W.pe1.Enabled and late.Enabled and W.blur.Enabled and W.lighting.GlobalShadows and W.terrain.Decoration,
        "switching it off puts everything back")
    expect(timer.Enabled == true, "including that timer, which the game wanted on")
end
S.perf_lite_farm = function() -- the farm still buys and waxes with LITE on
    local W, SAB = setup({ autoOn = true, stopRule = function(n) return n == "ApplePieButter" end })
    click(SAB.U.pfLite)
    W.queue = { "SugarButter", "ApplePieButter" }
    W.nextRollAt = CLOCK + 1
    start(SAB)
    sim(30)
    expect(names(W.bought) == "ApplePieButter" and names(W.waxed) == "ApplePieButter", "bought and waxed the Apple Pie: [" .. names(W.waxed) .. "]")
end
S.perf_hud = function()
    local W, SAB = perfWorld()
    click(SAB.U.pfHud)
    sim(1)
    local ours = W.player.PlayerGui:FindFirstChild("SABFarmGui")
    expect(W.mainGui.Enabled == false, "the game's screens are hidden")
    expect(ours and rawget(ours, "_p").Enabled ~= false, "this window stays")
    local g2 = Instance.new("ScreenGui") g2.Name = "Popup" g2.Enabled = true g2.Parent = W.player.PlayerGui
    sim(1)
    expect(g2.Enabled == false, "a screen the game adds later is hidden too")
    click(SAB.U.pfHud)
    sim(1)
    expect(W.mainGui.Enabled and g2.Enabled, "and both come back")
end
S.perf_render_fps = function()
    local W, SAB = perfWorld()
    local pg = W.player:FindFirstChild("PlayerGui")
    click(SAB.U.pfRender)
    expect(W.render3d == false, "STOP 3D stops the 3D view")
    local bl = pg:FindFirstChild("SABBlack")
    expect(bl and bl.DisplayOrder < -1 and bl:FindFirstChild("Black"), "and shows black (under the game's UI and CHURN's window) instead of Roblox's white")
    click(SAB.U.pfRender)
    expect(W.render3d == true, "and starts it again")
    expect(pg:FindFirstChild("SABBlack") == nil, "the black goes with it")
    SAB.CFG.RenderBlack = false
    click(SAB.U.pfRender)
    expect(W.render3d == false and pg:FindFirstChild("SABBlack") == nil, "RenderBlack off: the white view as before")
    click(SAB.U.pfRender)
    SAB.CFG.RenderBlack = true
    local seen = {}
    for _ = 1, 4 do click(SAB.U.pfFps) seen[#seen + 1] = tostring(FPS_CAP) end
    expect(table.concat(seen, ",") == "30,15,10,60", "FPS CAP steps 30, 15, 10, back to the game's 60: " .. table.concat(seen, ","))
end
S.perf_mem = function()
    local W, SAB = perfWorld()
    addTeleport(W)
    local ts = game:GetService("TeleportService")
    ts._p.TeleportToPlaceInstance = function(_, place, job) W.sameServer = (W.sameServer or 0) + 1 end
    W.memMb = 1200
    sim(40)
    expect((W.sameServer or 0) == 0, "no rejoin under the limit (1250 MB)")
    W.memMb = 1400
    sim(12)
    expect((W.sameServer or 0) == 0, "not on a short spike (12 s)")
    sim(12)
    expect(W.sameServer == 1, "rejoined this same server after 20 s over the limit (" .. tostring(W.sameServer) .. ") " .. SAB.U.log.Text:gsub("\n", " | "):sub(1, 300))
    expect(#QUEUED >= 1 or SAB.S.selfPath == nil, "and queued itself for the rejoin")
    sim(60)
    expect(W.sameServer == 1, "only once")
end
S.perf_cfg = function()
    local W, SAB = perfWorld()
    click(SAB.U.pfLite)
    click(SAB.U.pfFps)
    SAB.U.pfMem.Text = "3000"
    SAB.U.pfMem.FocusLost:Fire() -- (v45: no SET button, leaving the field sets it)
    SAB.U.cfgName.Text = "night"
    click(SAB.U.cfgSave)
    sim(1)
    click(SAB.U.pfLite)
    SAB.CFG.FpsCap, SAB.CFG.MemLimit = 0, 2000
    sim(1)
    expect(W.bb1.Enabled == true, "lite off before loading")
    click(SAB.U.cfgLoad)
    sim(2)
    expect(SAB.CFG.Lite and SAB.CFG.FpsCap == 30 and SAB.CFG.MemLimit == 3000, "settings came back")
    expect(W.bb1.Enabled == false and FPS_CAP == 30, "and took effect")
end
S.perf_kill = function()
    local W, SAB = perfWorld()
    click(SAB.U.pfLite) click(SAB.U.pfHud) click(SAB.U.pfRender) click(SAB.U.pfFps)
    sim(2)
    click(SAB.U.killB)
    sim(1)
    expect(W.bb1.Enabled and W.mainGui.Enabled and W.render3d and FPS_CAP == 60 and W.blur.Enabled,
        "KILL puts the game back exactly as it was")
    expect(W.player:FindFirstChild("PlayerGui"):FindFirstChild("SABBlack") == nil, "KILL takes the black screen away too")
end

S.team_full = function() -- every station busy: the FULL team (money + stir); a free station: NORMAL again
    local W, SAB = teamWorld()
    SAB.CFG.TeamFull = "time"
    for k = 1, 18 do runWax(W, k, k == 1 and 120 or 3000) end
    sim(5)
    expect(W.petTeamName() == "time", "all 18 busy -> the full team (" .. tostring(W.petTeamName()) .. ")")
    sim(80) -- station 1 is inside the glaze lead now
    expect(W.petTeamName() == "glaze", "the glaze team still wins at a finish")
    sim(45)
    expect(W.glazeRolls[1] and W.glazeRolls[1].team == "glaze", "finished with glaze")
    sim(5)
    expect(W.petTeamName() == "money", "a free station -> the normal team (" .. tostring(W.petTeamName()) .. ")")
end
S.team_stale_end = function() -- placed on fast pets, slower pets after: PourEnd goes stale, the countdown does not
    local W, SAB = teamWorld()
    SAB.CFG.Teams = false
    SAB.TM.equip("time")
    sim(2)
    local st = runWax(W, 3, 100) -- PourEnd says 100 s
    sim(1)
    SAB.CFG.Teams = true -- the money team comes back: the wax really needs ~140 s now
    sim(60)
    expect(st:GetAttribute("PourEnd") - (SERVER_T0 + CLOCK) < 45, "(PourEnd is inside the lead by now)")
    expect(W.petTeamName() == "money", "no glaze team on the stale PourEnd (" .. tostring(W.petTeamName()) .. ")")
    sim(40)
    expect(W.petTeamName() == "glaze", "glaze team on by the station's own countdown")
    sim(60)
    expect(#W.glazeRolls == 1 and W.glazeRolls[1].team == "glaze", "rolled with the glaze team")
    local n = 0
    for _, l in ipairs(SAB.logAll) do if has(l, "on station 3") then n = n + 1 end end
    expect(SAB.TM.finished == 1 and n == 1, "the finish is counted and logged once (" .. SAB.TM.finished .. ", " .. n .. " lines)")
    sim(5)
    expect(W.petTeamName() == "money", "money team back")
end
S.team_lead_speed = function() -- on fast pets the lead is counted in glaze-team time
    local W, SAB = teamWorld()
    SAB.CFG.TeamFull = "time"
    for k = 1, 18 do runWax(W, k, k == 1 and 120 or 3000) end
    sim(45) -- about 37 s left at the full team's x1.425, which is ~53 s once the glaze team is on
    expect(W.petTeamName() == "time", "not yet: 37 s fast is 53 s slow (" .. tostring(W.petTeamName()) .. ")")
    sim(12)
    expect(W.petTeamName() == "glaze", "glaze team on at ~45 s in glaze-team time")
    local l = SAB.TM.left(W.stations[1].Parent.Parent)
    expect(l and l > 30 and l <= 50, "about 45 s left on the countdown after the switch (" .. tostring(l) .. ")")
    sim(60)
    expect(W.glazeRolls[1] and W.glazeRolls[1].team == "glaze", "finished with glaze")
end
S.team_label_stale = function() -- a new wax still showing the last one's "0-1:59" is not a finish
    local W, SAB = teamWorld()
    W.labelFrozen = {}
    local st = runWax(W, 4, 3000)
    W.labelFrozen[st] = true
    sim(6)
    expect(W.petTeamName() == "money" and SAB.TM.finished == 0, "no glaze team and no finish on a leftover done-text")
    expect(SAB.TM.list[1] and not SAB.TM.list[1].sure, "it uses the placing guess meanwhile")
    W.labelFrozen[st] = nil
    sim(2)
    expect(SAB.TM.list[1] and SAB.TM.list[1].sure and math.abs(SAB.TM.list[1].ends - SERVER_T0 - CLOCK - W.leftOf(st)) < 2,
        "then the countdown")
end
S.team_place_live = function() -- placing waits for the wax team only (its speed is live, no need to wait for the Elephant)
    local W, SAB = petWorld({ teams = TEAMS, equipped = { "1", "2" },
        teamAttrs = { money = { PetIncomeMult = 1.5 }, glaze = { PetGlazeBonus = 0.095 }, time = { PetWaxSpeed = 0.425, PetSocialWax = 0.2 } },
        pets = { { id = "5", name = "Elephant", variant = "" }, { id = "6", name = "Goat", variant = "Big" } }, waxTime = 3000 })
    SAB.CFG.Teams, SAB.CFG.TeamNormal, SAB.CFG.TeamGlaze, SAB.CFG.TeamWax = true, "money", "glaze", "time"
    W.autoOn, W.queue = true, { "ApplePieButter" }
    W.nextRollAt = CLOCK + 1
    start(SAB)
    sim(30)
    expect(#W.waxed == 1 and W.waxed[1].team == "time", "placed with the wax team on (" .. tostring(W.waxed[1] and W.waxed[1].team) .. ")")
    expect(W.petTeamName() == "money", "and the money team back after")
end
S.pet_naming = function() -- the game's "Name your pet" window is shut after an adopt
    local W, SAB = petWorld({})
    SAB.CFG.PetBuy = true
    SAB.CFG.Pets = { Snail = { b = true } }
    W.addSpawn("Snail")
    sim(2)
    expect(#W.pd.pets == 1, "adopted the Snail")
    sim(2.5)
    expect(W.nameOpens == 1, "the game opened its naming window")
    sim(2)
    expect(W.nameGui.Visible == false and W.nameCloses == 1, "closed it the game's way (Later)")
    expect(not rawget(W.nameBox, "_p")._focused, "keyboard down")
    W.nameOpen("x") -- you open it yourself later
    sim(15)
    expect(W.nameGui.Visible == true, "a naming window you open yourself is left alone")
end
S.pet_naming_fallback = function() -- if the game's module can't be used, it is hidden by hand
    local W, SAB = petWorld({ namingNoRequire = true })
    SAB.CFG.PetBuy = true
    SAB.CFG.Pets = { Snail = { b = true } }
    W.addSpawn("Snail")
    sim(7)
    expect(W.nameOpens == 1 and W.nameGui.Visible == false and not rawget(W.nameBox, "_p")._focused, "hidden, keyboard down")
end
S.perf_lite_timer = function() -- the once-a-second sweep keeps station timers off even if a watch is lost
    local W, SAB = setup({})
    click(SAB.U.pfLite)
    sim(2)
    local tg = W.stations[2].Parent:FindFirstChild("TimerGui")
    expect(tg and tg.Enabled == false, "station timer off")
    local c = SAB.PF.watch[tg]
    if c then c:Disconnect() end
    tg.Enabled = true
    sim(1.5)
    expect(tg.Enabled == false, "and turned off again by the sweep")
    click(SAB.U.pfLite)
    sim(1)
    expect(tg.Enabled == true, "LITE off: the game's wish (on) is put back")
end

---------------------------------------------------------------- helping other players' waxes
local function homePos(W) return W.player.Character.HumanoidRootPart.Position end
S.help_steps = function() -- steps next to each wax it can help, helps once, and goes back
    local W, SAB = setup({ help = {} })
    local p0 = homePos(W)
    SAB.CFG.Help = true
    start(SAB)
    sim(12)
    local ok = 0
    for _, h in ipairs(W.helps) do if h.ok then ok = ok + 1 end end
    expect(ok == 3 and #W.helps == 3, "helped all 3 of casinkdinko's waxes, each once and never from too far (" .. ok .. "/" .. #W.helps .. ")")
    expect(SAB.HX.n == 3, "counted 3")
    for _, x in ipairs(W.helpSt) do expect(has(x.st:GetAttribute("Helpers"), "471277440"), "you are on station " .. x.st.Name .. "'s helpers") end
    expect((homePos(W) - p0).Magnitude < 25, "back where it was afterwards (" .. math.floor((homePos(W) - p0).Magnitude) .. " studs away)")
    sim(40)
    expect(#W.helps == 3, "no second help on the same waxes")
    local n = 0
    for _, l in ipairs(SAB.logAll) do if has(l, "HELPED casinkdinko's wax") then n = n + 1 end end
    expect(n == 3, "logged each help")
end
S.loop_dog = function() -- (Dec 24) a help the server never answers: the farm loop comes back by itself
    local W, SAB = setup({ help = {} })
    SAB.CFG.Help = true
    local old, hung = W.clanReq._invoke, 0
    W.clanReq._invoke = function(a, ...)
        if a == "help" and hung == 0 then hung = 1 while true do task.wait(1000) end end
        return old(a, ...)
    end
    start(SAB)
    sim(60)
    expect(hung == 1 and SAB.S.busy == true and SAB.HX.n == 0, "stuck in the help that never answered")
    sim(230)
    expect(SAB.S.hangs == 1, "noticed once after 4 min (" .. tostring(SAB.S.hangs) .. ")")
    expect(SAB.HX.n == 3, "and the farm helps again (" .. SAB.HX.n .. ")")
    sim(400)
    expect(SAB.S.hangs == 1, "a working loop is left alone")
end
S.help_rules = function() -- the game's own rules for its Help prompt
    local W, SAB = setup({ help = { players = {
        { name = "a", id = 11, plot = "1", x = 40, n = 4, left = { 3000, 50, 3000, 3000 },
          helpers = { "471277440", "", "1,2,3,4,5,6", "" } },
        { name = "b", id = 12, plot = "2", x = 40, z = -60, n = 1, short = true },
        { name = "c", id = 13, plot = "2", x = 70, z = -60, n = 1, off = true } } } })
    W.helpSt[4].st:SetAttribute("PourFull", true)
    SAB.CFG.Help = true
    start(SAB)
    sim(20)
    expect(#W.helps == 0, "none of these is helped (" .. #W.helps .. "): already helped, 50 s left, 6 helpers, their cap reached, a short wax, helping turned off")
    W.helpSt[4].st:SetAttribute("PourFull", nil)
    sim(20)
    expect(#W.helps == 1 and W.helps[1].st == W.helpSt[4].st and W.helps[1].ok, "and the one that opens up is")
end
S.help_farm_first = function() -- the farm's own work comes first; helping fills the gaps
    local W, SAB = setup({ autoOn = true, stopRule = function(n) return n == "ApplePieButter" end, help = { players = {
        { name = "a", id = 11, plot = "1", x = 40, n = 6 } } } })
    W.queue = { "SugarButter", "ApplePieButter" }
    W.nextRollAt = CLOCK + 2.5
    SAB.CFG.Help = true
    start(SAB)
    sim(30)
    expect(names(W.bought) == "ApplePieButter" and #W.waxed == 1, "the Apple Pie was still bought and waxed: [" .. names(W.bought) .. "]")
    expect(#W.helps == 6, "and all 6 waxes were helped around it (" .. #W.helps .. ")")
end
S.help_far_refused = function() -- if the server still says walk up, it stops after a few and waits
    local W, SAB = setup({ help = { range = 0.5, players = { { name = "a", id = 11, plot = "1", x = 40, n = 6 } } } })
    SAB.CFG.Help = true
    start(SAB)
    sim(35)
    expect(#W.helps == 15, "each wax tried from 3 spots (below/beside, then on top), gave up after 5 waxes (" .. #W.helps .. " asks)")
    local n = 0
    for _, l in ipairs(SAB.logAll) do if has(l, "help refused") then n = n + 1 end end
    expect(n == 3, "logged the first 3 only (" .. n .. ")")
    expect(has(SAB.HX.msg, "trying again in a minute"), "says so: " .. SAB.HX.msg)
end
S.help_paced = function() -- "One moment!" is the server's pace limit, not a no: it asks again
    local W, SAB = setup({ help = { pace = 3, players = { { name = "a", id = 11, plot = "1", x = 40, n = 6 } } } })
    SAB.CFG.Help = true
    start(SAB)
    sim(25)
    local ok = 0
    for _, h in ipairs(W.helps) do if h.ok then ok = ok + 1 end end
    expect(ok == 6, "all 6 helped in the end (" .. ok .. ", paced " .. tostring(W.paced) .. "x)")
    local n = 0
    for _, l in ipairs(SAB.logAll) do if has(l, "help refused") then n = n + 1 end end
    expect(n == 0, "no wax given up for it, nothing in the log (" .. n .. ")")
end
S.help_off_home = function() -- switching it off mid-round brings you back
    local W, SAB = setup({ help = { players = { { name = "a", id = 11, plot = "1", x = 60, n = 12 } } } })
    local p0 = homePos(W)
    SAB.CFG.Help = true
    start(SAB)
    sim(2.5)
    expect((homePos(W) - p0).Magnitude > 30, "away helping")
    click(SAB.U.helpT)
    sim(2)
    expect(SAB.CFG.Help == false and (homePos(W) - p0).Magnitude < 25, "HELP off: back home")
    local n = #W.helps
    sim(10)
    expect(#W.helps == n, "and no more helps")
end
S.help_guild = function() -- guildmates' help calls are answered from anywhere
    local W, SAB = setup({ help = {} })
    sim(1)
    W.guildCall({ p = "help", u = 2002, n = "Zay", at = SERVER_T0 + CLOCK })
    sim(4)
    expect(#W.callHelps == 0, "GUILD CALLS off: left alone")
    click(SAB.U.helpGT)
    W.guildCall({ p = "help", u = 2002, n = "Zay", at = SERVER_T0 + CLOCK })
    W.guildCall({ p = "join", u = 2003, n = "Jay", at = SERVER_T0 + CLOCK })
    W.guildCall({ p = "help", u = 471277440, mine = true, at = SERVER_T0 + CLOCK })
    sim(4)
    expect(#W.callHelps == 1 and W.callHelps[1].u == 2002, "answered Zay's help call only (not a join call, not your own)")
    expect(SAB.HX.calls == 1, "counted")
    local n = 0
    for _, l in ipairs(SAB.logAll) do if has(l, "HELPED guildmate Zay") then n = n + 1 end end
    expect(n == 1, "logged")
end
S.help_config = function() -- the switches are saved with the config
    local W, SAB = setup({ help = {} })
    click(SAB.U.helpT)
    click(SAB.U.helpGT)
    local txt = SAB.configText and SAB.configText() or nil
    if not txt then
        for _, f in pairs(W.files or {}) do txt = f end
    end
    expect(SAB.CFG.Help and SAB.CFG.HelpGuild, "both on")
    expect(txt == nil or (has(txt, "B|Help|1") and has(txt, "B|HelpGuild|1")), "saved as B|Help|1 and B|HelpGuild|1")
end

---------------------------------------------------------------- campfire + ghost
local function seated(W) return W.seatOf() ~= nil end
S.camp_sit = function() -- sits at the campfire when an event brings it; the log holds you, so walking jobs wait
    local W, SAB = setup({ camp = { others = 3 }, help = {}, autoOn = true, stopRule = function(n) return n == "ApplePieButter" end })
    W.queue = { "SugarButter", "ApplePieButter" }
    W.nextRollAt = CLOCK + 6
    SAB.CFG.Help = true
    start(SAB)
    sim(4)
    expect(seated(W) and W.sits == 1, "sat on a log seat")
    expect(W.player:GetAttribute("CampfireBoost") == 200, "+200% with 4 campers")
    local n = 0
    for _, l in ipairs(SAB.logAll) do if has(l, "SAT at the campfire") then n = n + 1 end end
    expect(n == 1, "logged once")
    sim(30)
    local ok = 0
    for _, h in ipairs(W.helps) do if h.ok then ok = ok + 1 end end
    expect(names(W.bought) == "" and ok == 0 and (W.snaps or 0) <= 1, "no walking jobs from the seat (" .. names(W.bought) .. ", " .. ok .. " helps, " .. tostring(W.snaps) .. " snaps)")
    expect(seated(W) and W.sits == 1, "and never left the seat")
    expect(has(SAB.CF.msg, "+200%") and has(SAB.S.reason, "+200%"), "status: " .. SAB.CF.msg)
    W.endEvent()
    sim(20)
    expect(names(W.bought) == "ApplePieButter", "the fire out: the Apple Pie bought (" .. names(W.bought) .. ")")
end
S.camp_full = function() -- all 6 logs taken: waits, then takes the one that frees up
    local W, SAB = setup({ camp = { taken = 6 } })
    start(SAB)
    sim(6)
    expect(not seated(W) and has(SAB.CF.msg, "full"), "waits: " .. SAB.CF.msg)
    W.seats[4]:SetAttribute("Occupant", nil)
    sim(12)
    expect(seated(W) and W.seatOf() == W.seats[4], "sat on the one that freed up")
end
S.camp_lost = function() -- stood up by something: sits again, but stops after losing it 4 times
    local W, SAB = setup({ camp = {} })
    start(SAB)
    sim(3)
    expect(seated(W), "sat")
    for i = 1, 3 do W.standUp() sim(4) end
    expect(seated(W) and W.sits == 4, "sat down again each time (" .. tostring(W.sits) .. ")")
    W.standUp()
    sim(20)
    expect(not seated(W) and has(SAB.CF.msg, "10 min"), "4th time: leaves it for 10 min: " .. SAB.CF.msg)
end
S.camp_end = function() -- the event ends: nothing to do
    local W, SAB = setup({ camp = {} })
    start(SAB)
    sim(3)
    W.endEvent()
    sim(3)
    expect(not seated(W) and has(SAB.CF.msg, "no campfire"), "status: " .. SAB.CF.msg)
end
S.camp_off = function()
    local W, SAB = setup({ camp = {} })
    start(SAB)
    sim(3)
    expect(seated(W), "sat (on by default)")
    click(SAB.U.campT)
    W.standUp()
    local n = W.sits
    sim(8)
    expect(not seated(W) and SAB.CFG.Campfire == false and W.sits == n, "CAMPFIRE off: does not sit again")
end
S.ghost_park = function() -- between jobs it waits under the floor; jobs still happen up top
    local W, SAB = setup({ autoOn = true, stopRule = function(n) return n == "ApplePieButter" end })
    W.queue = { "SugarButter", "ApplePieButter" }
    W.nextRollAt = CLOCK + 8
    SAB.CFG.Ghost = true
    start(SAB)
    sim(4)
    local y = homePos(W).Y
    expect(SAB.PF.hold ~= nil and y < GROUND_Y - 5, "parked under the floor (y " .. math.floor(y) .. ")")
    sim(25)
    expect(names(W.bought) == "ApplePieButter" and #W.waxed == 1, "came up to buy and wax the Apple Pie: [" .. names(W.bought) .. "]")
    expect(SAB.PF.hold ~= nil and homePos(W).Y < GROUND_Y - 5, "and went back under")
    click(SAB.U.ghostT)
    sim(2)
    expect(SAB.PF.hold == nil and homePos(W).Y > GROUND_Y, "GHOST off: back on the surface")
end
S.ghost_help = function() -- helps from under the other player's station, straight back under home
    local W, SAB = setup({ help = {} })
    SAB.CFG.Ghost, SAB.CFG.Help = true, true
    start(SAB)
    sim(12)
    local ok, under = 0, 0
    for _, h in ipairs(W.helps) do
        if h.ok then ok = ok + 1 end
        if h.from and math.abs(h.from.Y - 2) < 0.5 then under = under + 1 end
    end
    expect(ok == 3 and under == 3, "3 helps, all sent from inside their butter (" .. ok .. ", " .. under .. ")")
    sim(3)
    local p = homePos(W)
    expect(SAB.PF.hold ~= nil and p.Y < GROUND_Y - 5 and math.abs(p.X) < 30, "back under home (" .. math.floor(p.X) .. ", " .. math.floor(p.Y) .. ")")
end
S.ghost_steady = function() -- seen live: with HELP on and nothing to help, every check went 11 studs deeper
    local W, SAB = setup({ help = { players = { { name = "a", id = 11, plot = "1", x = 40, n = 1, left = { 50 } } } } })
    SAB.CFG.Ghost, SAB.CFG.Help = true, true
    start(SAB)
    sim(5)
    local y1 = homePos(W).Y
    sim(70)
    local y2 = homePos(W).Y
    expect(y1 < GROUND_Y - 5 and math.abs(y2 - y1) < 1, ("stays at one depth (%.1f then %.1f)"):format(y1, y2))
    click(SAB.U.ghostT)
    sim(2)
    expect(homePos(W).Y > GROUND_Y, "GHOST off: back up on the surface")
end
S.ghost_home_spot = function() -- always parks under its own pad, whatever it last stood on (seen live: a raised deck)
    local W, SAB = setup({})
    local hrp = W.player.Character.HumanoidRootPart
    hrp.CFrame = CFrame.new(60, 30, 60) -- up on something somewhere else
    SAB.CFG.Ghost = true
    start(SAB)
    sim(3)
    local p, pad = homePos(W), W.holder.Position
    expect(p.Y < GROUND_Y - 5 and (Vector3.new(p.X, 0, p.Z) - Vector3.new(pad.X, 0, pad.Z)).Magnitude < 10,
        ("under the ground beside your pad (%.0f, %.0f, %.0f)"):format(p.X, p.Y, p.Z))
end
S.ghost_helps_only = function() -- HELPS ONLY: hidden helps, then back where you were; never parked underground
    local W, SAB = setup({ help = {} })
    local p0 = homePos(W)
    SAB.CFG.Help = true
    click(SAB.U.tgGhost) -- the quick button under SAB: OFF -> HELP
    expect(SAB.CFG.GhostHelps and not SAB.CFG.Ghost and SAB.U.tgGhost.Text == "G: HELP", "quick button: " .. SAB.U.tgGhost.Text)
    start(SAB)
    sim(15)
    local ok, inside = 0, 0
    for _, h in ipairs(W.helps) do
        if h.ok then ok = ok + 1 end
        if h.from and math.abs(h.from.Y - 2) < 0.5 then inside = inside + 1 end
    end
    expect(ok == 3 and inside == 3, "3 helps, all from inside the butter (" .. ok .. ", " .. inside .. ")")
    local p = homePos(W)
    expect(SAB.PF.hold == nil and p.Y > GROUND_Y and (p - p0).Magnitude < 25, "then back up where you were, free to walk")
    sim(20)
    expect(SAB.PF.hold == nil and homePos(W).Y > GROUND_Y, "and never parked underground")
    click(SAB.U.tgGhost)
    expect(SAB.CFG.Ghost and SAB.U.ghostT.Text == "GHOST: FULL", "HELP -> FULL: " .. SAB.U.ghostT.Text)
    sim(4)
    expect(SAB.PF.hold ~= nil and homePos(W).Y < GROUND_Y - 5, "FULL parks underground")
    click(SAB.U.tgGhost)
    sim(2)
    expect(not SAB.CFG.Ghost and not SAB.CFG.GhostHelps and SAB.PF.hold == nil and homePos(W).Y > GROUND_Y, "FULL -> OFF: back up top")
end
S.perf_hide_bases = function() -- other bases not drawn, yours untouched, helping still works, off puts it all back
    local W, SAB = setup({ help = {} })
    local theirs, mine = W.helpSt[1].h, W.holder
    theirs.Transparency, mine.Transparency = 0.2, 0
    click(SAB.U.pfBases)
    sim(1)
    expect(SAB.CFG.HideBases and theirs.Transparency == 1 and mine.Transparency == 0, "their butter hidden, your pad not")
    local later = Instance.new("Part")
    later.Parent = W.helpSt[2].st
    later.Transparency = 0
    sim(0.5)
    expect(later.Transparency == 1, "something new on their base is hidden as it comes")
    SAB.CFG.Help = true
    start(SAB)
    sim(12)
    local ok = 0
    for _, h in ipairs(W.helps) do if h.ok then ok = ok + 1 end end
    expect(ok == 3, "still helped all 3 waxes (" .. ok .. ")")
    click(SAB.U.pfBases) -- OTHERS -> ALL
    sim(1)
    expect(SAB.CFG.HideMine and mine.Transparency == 1 and theirs.Transparency == 1, "ALL HIDDEN: yours too (" .. SAB.U.pfBases.Text .. ")")
    click(SAB.U.pfBases) -- ALL -> off
    sim(0.5)
    expect(theirs.Transparency == 0.2 and later.Transparency == 0 and mine.Transparency == 0 and not SAB.CFG.HideBases,
        "off: every value back as it was (" .. SAB.U.pfBases.Text .. ")")
end
S.ghost_seat = function() -- seated at the campfire: stays on the log (no parking under it)
    local W, SAB = setup({ camp = {} })
    SAB.CFG.Ghost = true
    start(SAB)
    sim(8)
    expect(seated(W) and SAB.PF.hold == nil, "seated, not pinned")
end

---------------------------------------------------------------- quests
local function q(id, kind, goal, progress, extra)
    local t = { id = id, kind = kind, goal = goal, progress = progress or 0, done = (progress or 0) >= goal, claimed = false, text = id, points = 50 }
    for k, v in pairs(extra or {}) do t[k] = v end
    return t
end
S.quest_claim = function() -- finished event quests and the bonus are claimed, once; the old event is left alone
    local W, SAB = setup({ quests = { bonusReady = true, quests = { q("collect25", "collect", 25, 25), q("stack6", "stack", 6, 6, { claimed = true }), q("help3", "help", 3, 1) } } })
    start(SAB)
    sim(15)
    expect(#W.claims == 1 and W.claims[1] == "collect25", "claimed the finished quest only (" .. table.concat(W.claims, ",") .. ")")
    expect(W.bonusClaims == 1, "and the day's bonus")
    expect(not W.oldTouched, "the ended Halloween event is not touched")
    sim(200)
    expect(#W.claims == 1 and W.bonusClaims == 1, "nothing claimed twice")
    W.questBump("help") W.questBump("help")
    sim(100)
    expect(#W.claims == 2 and W.claims[2] == "help3", "a quest finished later is claimed too")
    expect(has(SAB.QX.msg, "all quests done") or has(SAB.QX.msg, "open"), "status: " .. SAB.QX.msg)
end
S.quest_pull = function() -- a lever quest: Auto Roll paused, the farm pulls, buys an Apple Pie in between, Auto Roll back on
    local W, SAB = setup({ arFresh = true, arProto = "whole", quests = { tasks = { q("pull50", "pull", 10, 0) } } })
    sim(3)
    W.youSetAutoRoll(true)
    sim(3)
    W.queue = { "CookieButter", "SugarButter", "ApplePieButter", "CookieButter", "SugarButter", "CookieButter",
        "SugarButter", "CookieButter", "SugarButter", "CookieButter", "SugarButter", "CookieButter" }
    W.stopRule = function(n) return n == "ApplePieButter" end
    start(SAB)
    sim(5)
    expect(W.player:GetAttribute("AutoRollOn") == false, "Auto Roll paused for the lever quest")
    sim(80)
    expect(W.tasks[1].done, "the lever quest got done (" .. W.tasks[1].progress .. "/10, " .. W.leverPulls .. " pulls)")
    expect(names(W.bought) == "ApplePieButter", "the Apple Pie it rolled was bought, not rolled away: [" .. names(W.bought) .. "]")
    sim(30)
    expect(W.player:GetAttribute("AutoRollOn") == true and SAB.CFG.AutoRoll == true, "Auto Roll back on afterwards")
    local p0 = W.leverPulls
    sim(60)
    expect(W.leverPulls == p0, "and no more pulls")
end
S.quest_pull_nohold = function() -- a background PC window: holding the lever does nothing, the trigger works
    local W, SAB = setup({ holdBroken = true, quests = { tasks = { q("pull50", "pull", 10, 0) } } })
    start(SAB)
    sim(80)
    expect(W.tasks[1].done, "the lever quest got done without holding (" .. W.tasks[1].progress .. "/10, " .. W.leverPulls .. " pulls)")
end
S.quest_pull_ask = function() -- the game asks before rolling away a butter: never rolled away
    local W, SAB = setup({ quests = { ask = true, tasks = { q("pull50", "pull", 10, 0) } } })
    W.putOnPad("CookieButter")
    start(SAB)
    sim(30)
    expect(W.leverPulls == 1, "asked once, then stopped (" .. W.leverPulls .. ")")
    expect(W.rolled:FindFirstChild("CookieButter") ~= nil, "the butter is still on the pad")
    local n = 0
    for _, l in ipairs(SAB.logAll) do if has(l, "not pulling for 10 min") then n = n + 1 end end
    expect(n == 1, "and says why")
end
S.quest_collect = function() -- "collect your cash N times": collects every 15 s meanwhile
    local W, SAB = setup({ quests = { quests = { q("collect25", "collect", 25, 0) } } })
    SAB.CFG.Every = 60
    start(SAB)
    sim(5)
    local c0 = W.collects
    sim(62)
    expect(W.collects - c0 >= 3, "collected " .. (W.collects - c0) .. " times in a minute")
end
S.quest_off = function()
    local W, SAB = setup({ quests = { bonusReady = true, tasks = { q("pull50", "pull", 10, 0) }, quests = { q("collect25", "collect", 25, 25) } } })
    click(SAB.U.questT)
    start(SAB)
    sim(40)
    expect(SAB.CFG.Quests == false and W.leverPulls == 0 and #W.claims == 0, "QUESTS off: no lever, no claims")
end

---------------------------------------------------------------- v25: autoexec v2 (newest from GitHub)
local function stubOf()
    FS = {}
    local W, SAB = setup({})
    sim(1)
    click(SAB.U.autoB)
    sim(0.5)
    local stub = FS["autoexec/SAB_autoload.lua"]
    click(SAB.U.killB)
    sim(1)
    return stub
end
S.autoexec_github = function()
    local stub = stubOf()
    expect(stub and has(stub, "SAB autoloader v2"), "it wrote the v2 loader")
    local src = io.open(SCRIPT):read("a")
    HTTP_GET = function(url) GOT_URL = url return src end
    FS = {}
    local W2 = buildWorld({})
    load(stub)()
    sim(12)
    expect(has(GOT_URL, "raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"), "it fetched the newest copy from GitHub")
    expect(GENV.SAB ~= nil and findGui(W2) ~= nil, "and started the farm")
    expect(FS["SAB/SAB_Farm_cache.lua"] == src, "and kept a copy on the phone")
    -- GitHub down next time: the saved copy is used
    GENV.SAB_KILL() sim(1)
    HTTP_GET = nil
    local cache = FS["SAB/SAB_Farm_cache.lua"]
    FS = { ["SAB/SAB_Farm_cache.lua"] = cache }
    GENV.SAB = nil
    local W3 = buildWorld({})
    load(stub)()
    sim(20)
    expect(GENV.SAB ~= nil and findGui(W3) ~= nil, "with GitHub down it started from the saved copy")
end
S.autoexec_no_double = function()
    local stub = stubOf()
    local src = io.open(SCRIPT):read("a")
    HTTP_GET = function() return src end
    local W, SAB = setup({}) -- the farm is already running (queued on teleport)
    sim(1)
    HTTP_GETS = 0
    load(stub)()
    sim(12)
    expect(HTTP_GETS == 0 and GENV.SAB == SAB, "a running farm is left alone, nothing fetched")
end
S.autoexec_upgrade = function()
    FS = { ["autoexec/SAB_autoload.lua"] = "-- SAB autoloader: finds the saved SAB farm script and runs it on join.\nprint('old')" }
    local W, SAB = setup({})
    sim(2)
    expect(has(FS["autoexec/SAB_autoload.lua"], "SAB autoloader v2"), "an old loader is upgraded to the GitHub one")
    expect(has(SAB.U.log.Text, "autoexec updated"), "and the log says so")
    FS = {}
    local W2, SAB2 = setup({})
    sim(2)
    expect(FS["autoexec/SAB_autoload.lua"] == nil, "no loader is written if you never installed one")
end

---------------------------------------------------------------- v25: fusing, smart buying, team building
local MYPETS = function()
    local t = {}
    local function add(id, name, variant) t[#t + 1] = { id = id, name = name, variant = variant or "", gender = "M", ageSeconds = 0 } end
    add("73", "Capybara", "Big") add("75", "Capybara", "Big") add("19", "Pony", "Big")
    add("52", "Kitsune") add("106", "Kitsune") add("108", "Kitsune") add("111", "Kitsune")
    add("57", "Eagle") add("116", "Eagle") add("107", "Goldfish") add("113", "Goldfish")
    add("59", "BobaAxolotl") add("46", "BobaAxolotl") add("88", "Seal", "Big")
    add("94", "Unicorn") add("99", "Jellyfish", "Big") add("45", "Parrot") add("79", "Parrot")
    add("54", "PolarBear", "Big") add("37", "Snail") add("93", "Goat", "Big") add("112", "Elephant") add("110", "Elephant")
    return t
end
local function namesOf(W, ids)
    local o = {}
    for _, id in ipairs(ids) do for _, p in ipairs(W.pd.pets) do if p.id == id then o[#o + 1] = (p.variant ~= "" and "Big " or "") .. p.name end end end
    table.sort(o)
    return table.concat(o, ",")
end
local function teamNamed(W, n) for _, t in ipairs(W.pd.teams) do if t.name == n then return t end end end
local function fuseWorld(extra)
    local W, SAB = petWorld({ pets = MYPETS(), slots = 6, teams = extra and extra.teams or {}, equipped = extra and extra.equipped or {} })
    SAB.CFG.Teams, SAB.CFG.TeamNormal, SAB.CFG.TeamFull, SAB.CFG.TeamGlaze, SAB.CFG.TeamWax = true, "farm", "full", "glaze", "wax"
    return W, SAB
end
S.build_teams = function()
    local W, SAB = fuseWorld()
    for i = 1, 2 do table.insert(W.pd.pets, { id = "kg" .. i, name = "Kangaroo", variant = "", gender = "F", ageSeconds = 0 }) end
    W.player:SetAttribute("PetsData", JSON.enc(W.pd))
    SAB.CFG.AutoBuild = true
    sim(40)
    local farm, full, glaze, wax = teamNamed(W, "farm"), teamNamed(W, "full"), teamNamed(W, "glaze"), teamNamed(W, "wax")
    expect(farm and full and glaze and wax, "it made the four role teams")
    if not (farm and full and glaze and wax) then return end
    local f, fu, g, w = namesOf(W, farm.pets), namesOf(W, full.pets), namesOf(W, glaze.pets), namesOf(W, wax.pets)
    print("    farm:  " .. f) print("    full:  " .. fu) print("    glaze: " .. g) print("    wax:   " .. w)
    expect(has(f, "Big Capybara,Big Capybara") and has(f, "Eagle,Eagle") and has(f, "Goldfish") and (has(f, "Kitsune") or has(f, "Big Pony")),
        "farm = 2 Big Capybara, 2 Eagle, Goldfish and a +2 luck pet")
    expect(has(g, "Unicorn") and has(g, "Big Jellyfish") and has(g, "Parrot,Parrot") and has(g, "Big Capybara,Big Capybara"),
        "glaze = Unicorn, Big Jellyfish, 2 Parrots, 2 Big Capybara")
    expect(has(w, "Big Goat") and has(w, "Big Capybara,Big Capybara"), "wax = Big Goat (head starts) + money (+ fill)")
    expect(has(fu, "Big Capybara,Big Capybara") and has(fu, "BobaAxolotl") and has(fu, "Big PolarBear") and has(fu, "Snail") and has(fu, "Elephant"),
        "full = 2 Big Capybara + Boba + Big Polar Bear + Snail + Elephant (wax speed beats 2 Kangaroos' +10% there)")
    expect(#farm.pets == 6 and #wax.pets == 6, "every slot used")
    local calls = W.equipCalls
    sim(60)
    expect(W.equipCalls == calls, "no churn: nothing rebuilt again when nothing changed")
end
S.build_huge_over_big = function() -- a capped boost: 2 Huge Capybara score no better than Huge + Big, the Huge still goes in
    local W, SAB = fuseWorld()
    W.pd.pets = { { id = "h1", name = "Capybara", variant = "Huge", gender = "F", ageSeconds = 0 },
        { id = "h2", name = "Capybara", variant = "Huge", gender = "F", ageSeconds = 0 },
        { id = "b1", name = "Capybara", variant = "Big", gender = "F", ageSeconds = 0 } }
    W.pd.slots = 2
    W.pd.teams = { { name = "full", pets = { "h1", "b1" } } }
    W.player:SetAttribute("PetsData", JSON.enc(W.pd))
    local function fullChange()
        for _, ch in ipairs(SAB.FU.plan()) do if ch.team == "full" then return table.concat(ch.ids, ",") end end
    end
    local c = fullChange()
    expect(c and c:find("h2", 1, true) and c:find("h1", 1, true) and not c:find("b1", 1, true), "the full team is rebuilt with both Huges (" .. tostring(c) .. ")")
    SAB.CFG.HugeFirst = false
    expect(fullChange() == nil, "HugeFirst off: a tie keeps the Big worn (as before)")
    SAB.CFG.HugeFirst = true
end
S.fuse_plan = function() -- the plan: the best teams with every pet in every size
    local W, SAB = fuseWorld()
    W.player:SetAttribute("FusePass", true)
    sim(2)
    local plan = SAB.FU.dream()
    expect(plan ~= nil and SAB.FU.dreamTeams and #SAB.FU.dreamTeams == 4, "a plan for the four roles")
    for _, t in ipairs(SAB.FU.dreamTeams or {}) do print("    " .. t.team .. ": " .. table.concat(t.names, ", ")) end
    local hugeAny = false
    for _, g in pairs(plan or {}) do if g.Huge > 0 then hugeAny = true end end
    expect(hugeAny, "it plans Huges")
    local small = 0
    for _, g in pairs(plan or {}) do small = small + (g[""] or 0) + (g.Big or 0) end
    expect(small == 0, "every team is Huges only (DreamAllHuge, the user Nov 29): no regular or Big in the plan (" .. small .. ")")
    SAB.CFG.DreamAllHuge = false
    local plan2 = SAB.FU.dream()
    local small2 = 0
    for _, g in pairs(plan2 or {}) do small2 = small2 + (g[""] or 0) + (g.Big or 0) end
    expect(small2 > 0, "switched off: the thrifty plan (Bigs where a Huge adds nothing) as before (" .. small2 .. ")")
    SAB.CFG.DreamAllHuge = true
    expect(SAB.FU.need() == 3 and SAB.FU.unit("Huge") == 9, "Fuse Pass: 3 a fuse, a Huge is 9 copies")
    W.player:SetAttribute("FusePass", false)
    expect(SAB.FU.need() == 7 and SAB.FU.unit("Huge") == 49, "without it: 7, a Huge is 49")
    W.player:SetAttribute("FusePass5", true)
    expect(SAB.FU.need() == 5, "Fuse Pass 5: 5")
end
S.fuse_farm_speed = function() -- v36 (Dec 5): FarmSpeed 1 (the alts) puts a Huge Snail in the farm team
    local W, SAB = fuseWorld()
    W.player:SetAttribute("FusePass", true)
    W.player:SetAttribute("PetEquipBought", 0)
    sim(2)
    local function farm()
        SAB.FU.dreamSig = nil
        SAB.FU.dream()
        for _, t in ipairs(SAB.FU.dreamTeams or {}) do if t.team == "farm" or t.role == "farm" then return table.concat(t.names, ",") end end
        local all = {} for _, t in ipairs(SAB.FU.dreamTeams or {}) do all[#all + 1] = tostring(t.team) .. ":" .. table.concat(t.names, ",") end
        return table.concat(all, " | ")
    end
    local a = farm()
    SAB.CFG.FarmSpeed = 1
    local b = farm()
    SAB.CFG.FarmSpeed = 0.1
    expect(not a:find("Snail", 1, true), "luck first: no Snail in the farm team (" .. a .. ")")
    expect(b:find("Snail", 1, true) ~= nil, "FarmSpeed 1: a Snail in it (" .. b .. ")")
end
S.fuse_score_huge = function() -- a Huge raises its kind's limit (the game's HugeCaps)
    local W, SAB = fuseWorld()
    local FU = SAB.FU
    local twoBig = FU.score("full", { { name = "Capybara", variant = "Big" }, { name = "Capybara", variant = "Big" } })
    local withHuge = FU.score("full", { { name = "Capybara", variant = "Huge" }, { name = "Capybara", variant = "Big" } })
    -- 2 Big = 0.6 income, capped at 0.5; Huge 0.35 + Big 0.3 = 0.65, capped at the Huge limit 0.6
    expect(math.abs(withHuge - twoBig - (math.log(1.6) - math.log(1.5))) < 1e-6, ("Huge + Big = +60%% income, 2 Big = +50%% (%.4f vs %.4f)"):format(withHuge, twoBig))
end
S.fuse_auto = function() -- Big copies, no pass: 7 Kitsunes -> a Big Kitsune, the farm team gains it
    local W, SAB = fuseWorld()
    for i = 1, 3 do table.insert(W.pd.pets, { id = "k" .. i, name = "Kitsune", variant = "", gender = "F", ageSeconds = 0 }) end
    W.player:SetAttribute("PetsData", JSON.enc(W.pd))
    SAB.CFG.Pets = { Kitsune = { b = true, w = true } }
    SAB.CFG.AutoFuse, SAB.CFG.AutoBuild = true, true
    sim(90)
    local bigs, regs = 0, 0
    for _, p in ipairs(W.pd.pets) do if p.name == "Kitsune" then if p.variant == "Big" then bigs = bigs + 1 else regs = regs + 1 end end end
    expect(bigs == 1 and regs == 0, "7 Kitsunes became a Big Kitsune (" .. bigs .. " Big, " .. regs .. " left)")
    expect(has(table.concat(SAB.logAll, "\n"), "FUSED 7 Kitsune -> Big Kitsune"), "and the log says so")
    local farm = teamNamed(W, "farm")
    expect(farm and has(namesOf(W, farm.pets), "Big Kitsune"), "the farm team now has the Big Kitsune: " .. (farm and namesOf(W, farm.pets) or "none"))
end
S.fuse_spare_first = function()
    local W, SAB = fuseWorld({ teams = { { name = "farm", pets = { "52", "57", "116", "107", "73", "75" } } }, equipped = { "52", "57", "116", "107", "73", "75" } })
    for i = 1, 4 do table.insert(W.pd.pets, { id = "k" .. i, name = "Kitsune", variant = "", gender = "F", ageSeconds = 0 }) end
    W.player:SetAttribute("PetsData", JSON.enc(W.pd))
    SAB.CFG.Pets = { Kitsune = { b = true } }
    SAB.CFG.AutoFuse = true
    sim(40)
    local used = W.fuseCalls and W.fuseCalls[1] and W.fuseCalls[1].ids or {}
    expect(#used == 7 and not table.find(used, "52"), "fused the 7 spare Kitsunes, not the one you wear (" .. table.concat(used, ",") .. ")")
end
S.fuse_no_loss = function() -- Fuse Pass: 3 Big Goats, 2 of them make the wax team's head start: no Huge until it can't hurt
    local W, SAB = fuseWorld()
    W.player:SetAttribute("FusePass", true)
    for i = 1, 2 do table.insert(W.pd.pets, { id = "g" .. i, name = "Goat", variant = "Big", gender = "F", ageSeconds = 0 }) end
    W.player:SetAttribute("PetsData", JSON.enc(W.pd))
    SAB.CFG.Pets = { Goat = { b = true } }
    SAB.CFG.AutoFuse, SAB.CFG.AutoBuild = true, true
    sim(60)
    local function count(v) local n = 0 for _, p in ipairs(W.pd.pets) do if p.name == "Goat" and p.variant == v then n = n + 1 end end return n end
    expect(count("Huge") == 0 and count("Big") == 3, "3 Big Goats kept: a Huge alone (+26%) is less head start than 2 Bigs (+40%)")
    expect(has(SAB.FU.status("Goat", SAB.PX.data()) or "", "weaken the wax team"), "the row says why: [" .. tostring(SAB.FU.status("Goat", SAB.PX.data())) .. "]")
    for i = 3, 4 do table.insert(W.pd.pets, { id = "g" .. i, name = "Goat", variant = "Big", gender = "F", ageSeconds = 0 }) end
    W.player:SetAttribute("PetsData", JSON.enc(W.pd))
    sim(60)
    expect(count("Huge") == 1 and count("Big") == 2, "with 5 Bigs: a Huge Goat + 2 Bigs left (Huge + Big = +49%, past the old +40% limit)")
    local wax = teamNamed(W, "wax")
    expect(wax and has(namesOf(W, wax.pets), "Big Goat") and has(table.concat(SAB.logAll, "\n"), "FUSED 3 Big Goat -> Huge Goat"), "fused and the wax team rebuilt")
end
S.fuse_buy_stop = function() -- a pet in the plan is bought until the plan has its copies (+ one fuse's slack)
    local W, SAB = fuseWorld()
    W.player:SetAttribute("FusePass", true)
    sim(2)
    local name, need
    for _, n in ipairs({ "Kangaroo", "Goat", "Capybara", "Kitsune", "Jellyfish" }) do
        local g, nd = SAB.FU.goal(n)
        if g and nd > 0 then name, need = n, nd break end
    end
    expect(name ~= nil, "found a planned pet to test with: " .. tostring(name))
    if not name then return end
    SAB.CFG.Pets = { [name] = { b = true } }
    SAB.CFG.PetBuy, SAB.CFG.AutoFuse = true, false
    local _, have0 = SAB.FU.have(name, SAB.PX.data())
    for _ = 1, need + 6 - have0 do W.addSpawn(name) end
    sim(40)
    local _, have = SAB.FU.have(name, SAB.PX.data())
    expect(have == need + 3, ("%s: bought up to the plan's %d copies + 3 (%d)"):format(name, need, have))
    SAB.CFG.Pets = { Frog = { b = true } }
    W.addSpawn("Frog") W.addSpawn("Frog")
    sim(20)
    local frogs = 0 for _, p in ipairs(W.pd.pets) do if p.name == "Frog" then frogs = frogs + 1 end end
    expect(frogs == 2 and has(SAB.FU.status("Frog", SAB.PX.data()) or "", "bought as ticked"), "a pet in no best team: bought as you ticked it")
end
S.pet_wish_stack = function() -- a running wish is stacked to the game's 5
    local W, SAB = petWorld({})
    W.othersWish("Snail", 600)
    SAB.CFG.PetWish = true
    SAB.CFG.Pets = { Snail = { w = true }, Eagle = { w = true } }
    sim(40)
    local st = JSON.dec(W.pen:GetAttribute("WishStacks") or "{}") or {}
    expect(st.Snail == 5 and st.Eagle == 5, ("both at 5 stacks (Snail %s, Eagle %s)"):format(tostring(st.Snail), tostring(st.Eagle)))
    local n = #W.wishCalls
    sim(60)
    expect(#W.wishCalls == n, "and no more calls once maxed")
    expect(has(SAB.PX.wishMsg, "x5"), "the status shows the stacks: [" .. SAB.PX.wishMsg .. "]")
end
S.build_waits = function() -- a wax is about to finish: the rebuild waits until after it
    local W, SAB = fuseWorld()
    SAB.CFG.AutoBuild = true
    runWax(W, 2, 70)
    sim(30)
    expect(teamNamed(W, "farm") == nil, "no rebuild while a wax finishes within the lead + 90 s")
    expect(has(SAB.FU.buildMsg, "finishes soon"), "it says why: [" .. tostring(SAB.FU.buildMsg) .. "]")
    sim(80)
    expect(teamNamed(W, "farm") ~= nil, "built once it had finished")
end
S.cfg_fuse = function()
    local W, SAB = fuseWorld()
    click(SAB.U.tabPet)
    sim(1)
    expect(SAB.PX.rows.Kitsune.st.f == "AUTO", "FUSE starts on AUTO: " .. SAB.PX.rows.Kitsune.st.f)
    click(SAB.PX.rows.Kitsune.f)
    expect(SAB.CFG.Pets.Kitsune and SAB.CFG.Pets.Kitsune.f == -1 and SAB.PX.rows.Kitsune.st.f == "KEEP", "then KEEP (never fused)")
    click(SAB.PX.rows.Kitsune.f)
    expect(SAB.CFG.Pets.Kitsune == nil or SAB.CFG.Pets.Kitsune.f == nil, "and back to AUTO")
    click(SAB.PX.rows.Kitsune.f)
    click(SAB.PX.rows.Kangaroo.b)
    click(SAB.U.pfT)
    SAB.CFG.AutoBuild = true
    SAB.U.cfgName.Text = "fz"
    click(SAB.U.cfgSave)
    sim(1)
    SAB.CFG.Pets, SAB.CFG.AutoFuse, SAB.CFG.AutoBuild = {}, false, false
    click(SAB.U.cfgLoad)
    sim(1)
    expect(SAB.CFG.Pets.Kitsune and SAB.CFG.Pets.Kitsune.f == -1 and SAB.CFG.Pets.Kangaroo.b, "KEEP and BUY came back")
    expect(SAB.CFG.AutoFuse and SAB.CFG.AutoBuild, "and the switches")
    sim(30)
    expect(has(SAB.PX.rows.Kitsune.desc.Text, "KEEP"), "the row says it: [" .. SAB.PX.rows.Kitsune.desc.Text .. "]")
    local cap = SAB.PX.rows.Capybara.desc.Text
    expect(has(cap, "copies") or has(cap, "bought as ticked"), "a planned pet's row shows its plan: [" .. cap .. "]")
    click(SAB.U.tabSet)
    sim(2)
    expect(has(SAB.U.passInfo.Text, "Fuse pass: 7 per fuse"), "the passes card: [" .. SAB.U.passInfo.Text:gsub("\n", " | ") .. "]")
    W.player:SetAttribute("FusePass", true)
    sim(2)
    expect(has(SAB.U.passInfo.Text, "[x] Fuse Pass: 3 per fuse, 3 Bigs -> Huge"), "with the Fuse Pass: [" .. SAB.U.passInfo.Text:gsub("\n", " | ") .. "]")
end

-- ---- v26: AUTO INDEX, BEST BUTTER, BEST CRATE, admin shower, admin snap
local function discAllBut(...)
    local d, skip = {}, {}
    for _, n in ipairs({ ... }) do skip[n] = true end
    for _, t in ipairs(IXB) do for _, n in ipairs(t[2]) do if not skip[n] then d[n] = true end end end
    return d
end
local function names2(t) local o = {} for _, v in ipairs(t) do o[#o + 1] = type(v) == "table" and v[1] or v end return table.concat(o, ",") end
S.ix_index = function() -- a butter not in the Index is bought + waxed once, not again while it waxes
    local W, SAB = setup({ autoOn = true, index = { disc = discAllBut("CherryButter", "UbeButter") } })
    SAB.CFG.Targets = { applepie = true }
    W.queue = { "CherryButter", "CookieButter", "CherryButter", "CherryButter", "ApplePieButter" }
    W.nextRollAt = CLOCK + 4
    click(SAB.U.ixT)
    start(SAB)
    sim(3)
    local r1 = W.rulesSent[1] or ""
    expect(has(r1, "CherryButter") and has(r1, "UbeButter") and has(r1, "ApplePieButter") and not has(r1, "CookieButter"),
        "auto roll stops on the 2 missing butters + your tick: [" .. r1 .. "]")
    expect(has(SAB.IX.msg, "2 to get"), "status: [" .. SAB.IX.msg .. "]")
    sim(20)
    expect(names2(W.bought) == "CherryButter,ApplePieButter", "Cherry bought once, Apple Pie bought: [" .. names2(W.bought) .. "]")
    expect(names2(W.waxed) == "CherryButter,ApplePieButter", "both waxed: [" .. names2(W.waxed) .. "]")
    local rules = PLAYER:GetAttribute("AutoRollRules")
    expect(not has(rules, "CherryButter") and has(rules, "UbeButter"), "Cherry left the auto roll stops while it waxes: [" .. rules .. "]")
    expect(has(SAB.IX.msg, "1 to get, 1 waxing"), "status: [" .. SAB.IX.msg .. "]")
    expect(not SAB.IX.roll.pecanpie and not has(rules, "PecanPie"), "the Limited (not discovered) is never wanted")
    W.disc.CherryButter = true
    W.evDisc.OnClientEvent:Fire("CherryButter", nil)
    sim(30)
    expect(has(SAB.IX.msg, "1 to get, 0 waxing"), "finished: in the Index now [" .. SAB.IX.msg .. "]")
    W.queue = { "CherryButter" }
    W.nextRollAt = CLOCK + 1
    sim(8)
    expect(#W.bought == 2, "never bought again once in the Index (" .. #W.bought .. ")")
end
S.ix_limited = function() -- a Limited in the roll table is still left out
    local W, SAB = setup({ autoOn = true, index = { disc = discAllBut() } })
    W.ARM.tierOf.PecanPieButter = "Picnic"
    SAB.CFG.Targets = {}
    click(SAB.U.ixT)
    W.queue = { "PecanPieButter" }
    W.nextRollAt = CLOCK + 2
    start(SAB)
    sim(10)
    expect(#W.bought == 0 and has(SAB.IX.msg, "index: complete"), "not bought, index complete: [" .. SAB.IX.msg .. "]")
end
S.ix_best = function() -- BEST: the top butter by income replaces your ticks; an update's new best takes over
    local W, SAB = setup({ autoOn = true, index = { disc = discAllBut() } })
    SAB.CFG.Targets = { tiramisu = true }
    W.queue = { "TiramisuButter", "BreakfastButter", "ApplePieButter" }
    W.nextRollAt = CLOCK + 4
    click(SAB.U.bestT)
    start(SAB)
    sim(20)
    expect(SAB.U.bestT.Text == "BEST: TOP 1", "switch shows TOP 1: " .. SAB.U.bestT.Text)
    expect(names2(W.bought) == "ApplePieButter", "only the best was bought: [" .. names2(W.bought) .. "]")
    expect(has(SAB.U.tgt.Text, "ApplePie"), "buying line names it: [" .. SAB.U.tgt.Text .. "]")
    click(SAB.U.bestT) -- TOP 2
    sim(3)
    local r = PLAYER:GetAttribute("AutoRollRules")
    expect(has(r, "ApplePieButter") and has(r, "BreakfastButter") and not has(r, "TiramisuButter"), "TOP 2 stops: [" .. r .. "]")
    -- the update: a new rarity whose butter beats everything
    W.SI.BrunchButter = { name = "BrunchButter", rarity = "Brunch", income = 1e30, price = 1e31 }
    W.ARM.tierOf.BrunchButter = "Brunch"
    IXB[#IXB + 1] = { "Brunch", { "BrunchButter" } } -- the game's own encode knows the new tier
    SAB.IX.modAt = -1000
    sim(4)
    expect(SAB.IX.order[1] and SAB.IX.order[1].k == "brunch", "new best found by itself: " .. tostring(SAB.IX.order[1] and SAB.IX.order[1].k))
    r = PLAYER:GetAttribute("AutoRollRules")
    expect(has(r, "BrunchButter") and has(r, "ApplePieButter") and not has(r, "BreakfastButter"), "TOP 2 is now Brunch + Apple Pie: [" .. r .. "]")
    click(SAB.U.bestT) click(SAB.U.bestT) click(SAB.U.bestT) -- TOP 3 -> UPGRADES -> off
    sim(3)
    r = PLAYER:GetAttribute("AutoRollRules")
    expect((SAB.CFG.Best or 0) == 0 and has(r, "TiramisuButter") and not has(r, "BrunchButter"), "off: your own ticks back in auto roll: [" .. r .. "]")
end
S.ix_upgrades = function() -- UPGRADES: top one now; after the update every butter that beats a full stack's weakest
    local W, SAB = setup({ autoOn = true, index = { disc = discAllBut() } })
    local rem = GAME_SERVICES.ReplicatedStorage.Remotes
    local es = rem:FindFirstChild("EditStack") or mkp("RemoteFunction", "EditStack", rem)
    local entries = {}
    for i = 1, 100 do entries[i] = { name = "ApplePieButter", glaze = (i % 3 == 0) and "Golden" or nil } end
    es._invoke = function(a) if a == "State" then return { state = { entries = entries, capacity = 100 } } end end
    SAB.CFG.Targets = {}
    for _ = 1, 4 do click(SAB.U.bestT) end
    sim(6)
    expect(SAB.U.bestT.Text == "BEST: UPGRADES", "switch: " .. SAB.U.bestT.Text)
    local r = PLAYER:GetAttribute("AutoRollRules")
    expect(not has(r, "butters:"), "today: no butter beats the full stack, nothing to stop on [" .. r .. "]")
    W.queue = { "ApplePieButter", "TiramisuButter" }
    W.nextRollAt = CLOCK + 1
    start(SAB)
    sim(8)
    expect(#W.bought == 0 and has(SAB.IX.msg, "stations kept free"), "Apple Pie not bought, stations kept: [" .. SAB.IX.msg .. "] " .. #W.bought)
    local base = W.SI.ApplePieButter.income
    for i, n in ipairs({ "AButter", "BButter", "CButter" }) do W.SI[n] = { name = n, rarity = "Brunch", income = base * 3 * i, price = 1 } W.ARM.tierOf[n] = "Brunch" end
    W.SI.DButter = { name = "DButter", rarity = "Brunch", income = base / 2, price = 1 } W.ARM.tierOf.DButter = "Brunch"
    IXB[#IXB + 1] = { "Brunch", { "DButter", "AButter", "BButter", "CButter" } }
    SAB.IX.modAt = -1000
    sim(6)
    r = PLAYER:GetAttribute("AutoRollRules")
    expect(has(r, "AButter") and has(r, "BButter") and has(r, "CButter") and not has(r, "DButter") and not has(r, "ApplePieButter"),
        "the 3 that beat Apple Pie, not the weaker one: [" .. r .. "]")
    expect(has(SAB.IX.msg, "upgrades: 3"), "status: [" .. SAB.IX.msg .. "]")
    -- a taller stack (100 of 150): still only what beats the weakest, not just the top one
    es._invoke = function(a) if a == "State" then return { state = { entries = entries, capacity = 150 } } end end
    SAB.IX.stackAt = -100
    sim(70)
    r = PLAYER:GetAttribute("AutoRollRules")
    expect(has(r, "AButter") and has(r, "CButter") and not has(r, "DButter") and not has(r, "ApplePieButter"), "room in the stack: same 3 [" .. r .. "]")
end
S.zz_camp_crate = function()
    local W, SAB = setup({ index = { disc = discAllBut("CherryButter") } })
    SAB.CFG.CrateTicks = {}
    click(SAB.U.bcT) click(SAB.U.ixT) sim(6)
    expect(has(PLAYER:GetAttribute("AutoRollRules"), "crates:PicnicCrate"), "standing: crates stop it")
    SAB.CFG.Campfire = true
    local s0 = SAB.CF.seat SAB.CF.seat = function() return {} end
    sim(8)
    local r = PLAYER:GetAttribute("AutoRollRules")
    expect(not has(r, "crates:") and has(r, "Cherry"), "seated: only butters [" .. r .. "]")
    SAB.CF.seat = s0 sim(8)
    expect(has(PLAYER:GetAttribute("AutoRollRules"), "crates:PicnicCrate"), "up again: crates back")
end
S.ix_crate = function() -- BEST CRATE: the dearest crate is the wanted one
    local W, SAB = setup({ index = { disc = discAllBut() } })
    SAB.CFG.CrateTicks = {}
    expect(not SAB.CR.wanted("Picnic Crate"), "nothing ticked: not wanted")
    click(SAB.U.bcT)
    sim(3)
    expect(SAB.CR.wanted("Picnic Crate") and SAB.CR.wanted("PicnicCrate") and not SAB.CR.wanted("Sugar Rush Crate"), "Picnic (dearest) wanted, Sugar Rush not")
    local r = PLAYER:GetAttribute("AutoRollRules")
    expect(has(r, "crates:PicnicCrate"), "auto roll stops on it: [" .. r .. "]")
    expect(has(SAB.IX.msg, "crate: Picnic Crate"), "status: [" .. SAB.IX.msg .. "]")
end
S.ix_reject = function() -- the game refuses the choices: stop resending after a few tries
    local W, SAB = setup({ index = { disc = discAllBut("CherryButter"), rejectRules = true } })
    click(SAB.U.ixT)
    sim(40)
    local n = #W.rulesSent
    expect(n >= 3 and n <= 6, "a few tries (" .. n .. ")")
    sim(60)
    expect(#W.rulesSent == n, "then quiet for a while (" .. #W.rulesSent .. ")")
end
S.ix_config = function() -- the switches are saved in a config
    local W, SAB = setup({ index = { disc = discAllBut() } })
    click(SAB.U.ixT) click(SAB.U.bestT) click(SAB.U.bestT) click(SAB.U.bcT) click(SAB.U.shT)
    SAB.U.cfgName.Text = "ix" click(SAB.U.cfgSave)
    sim(1)
    SAB.CFG.AutoIndex, SAB.CFG.Best, SAB.CFG.BestCrate, SAB.CFG.Shower = false, 0, false, true
    click(SAB.U.cfgLoad)
    sim(1)
    expect(SAB.CFG.AutoIndex and SAB.CFG.Best == 2 and SAB.CFG.BestCrate and SAB.CFG.Shower == false, "all four came back")
    expect(SAB.U.bestT.Text == "BEST: TOP 2" and SAB.U.ixT.Text == "AUTO INDEX: ON", "and their buttons: " .. SAB.U.bestT.Text)
end
S.sh_grab = function() -- admin shower: wanted piece first, the rest after (sold), one in hand at a time
    local W, SAB = setup({ index = { disc = discAllBut() } })
    SAB.CFG.Targets = { applepie = true }
    start(SAB)
    sim(2)
    W.shower({ { "CookieButter", "Legendary", -20, 10 }, { "ApplePieButter", "Picnic", 20, 10 }, { "BobaButter", "Mythic", 5, 30, other = true } })
    sim(15)
    expect(names2(W.taken) == "ApplePieButter,CookieButter", "grabbed Apple Pie first, then Cookie: [" .. names2(W.taken) .. "]")
    expect(names2(W.waxed) == "ApplePieButter", "Apple Pie waxed: [" .. names2(W.waxed) .. "]")
    expect(names2(W.sold) == "CookieButter", "Cookie sold: [" .. names2(W.sold) .. "]")
    expect(SAB.SH.got == 2 and (W.handsFull or 0) == 0, "2 grabs, never with full hands")
    expect(next(SAB.SH.drops) == nil, "nothing left to chase")
end
S.sh_off = function()
    local W, SAB = setup({ index = { disc = discAllBut() } })
    click(SAB.U.shT)
    start(SAB)
    sim(2)
    W.shower({ { "ApplePieButter", "Picnic", 20, 10 } })
    sim(8)
    expect(#W.taken == 0, "switched off: nothing grabbed")
end
S.ix_snap = function() -- the admin snap finishes every wax at once: glaze team on for it, off after
    local W, SAB = teamWorld()
    sim(3)
    SAB.IX.admin("Effect", "WaxGlow", { SnapAt = SERVER_T0 + CLOCK + 40 })
    sim(5)
    expect(W.petTeamName() == "money", "money team 35 s before")
    sim(20)
    expect(W.petTeamName() == "glaze", "glaze team 15 s before the snap")
    sim(30)
    expect(W.petTeamName() == "money", "money team again after it")
end

-- ---------------------------------------------------------------- v45: the new window
local function texts(root) local o = {} for _, d in ipairs(root:GetDescendants()) do local t = rawget(d, "_p").Text if type(t) == "string" and t ~= "" then o[#o + 1] = t end end return table.concat(o, "\n") end
local TABS = { "tabAlt", "tabRun", "tabBut", "tabCrt", "tabPet", "tabTeam", "tabSrv", "tabAdm", "tabSet", "tabFarm" }
local function guiCount(W) local pg = W.player.PlayerGui return #pg.SABFarmGui:GetDescendants() + #pg.SABToggle:GetDescendants() end
S.v45_pages = function() -- every page opens without an error; only the open one exists; no connections pile up
    local W, SAB = petWorld({ teams = TEAMS, equipped = { "1", "2" }, teamAttrs = TATTR })
    local most, first = 0, nil
    for round = 1, 3 do
        for _, t in ipairs(TABS) do click(SAB.U[t]) sim(1.2) most = math.max(most, guiCount(W)) end
        local n = 0 for _, l in pairs(SAB.U.conns) do n = n + #l end
        first = first or { guiCount(W), n }
        if round == 3 then expect(guiCount(W) - first[1] <= 15 and n == first[2], "three rounds later: the same (+ up to 5 log lines) instances and connections (" .. first[1] .. ", " .. first[2] .. " -> " .. guiCount(W) .. ", " .. n .. ")") end
    end
    expect(most < 700, "never more than 700 instances here (" .. most .. ")")
    local open = 0 for _ in pairs(SAB.U.built) do open = open + 1 end
    expect(open == 1 and SAB.U.built.farm, "only the open page is built")
    expect(not has(table.concat(SAB.logAll, "\n"), "UI ERR") and SAB.S.uiErrs == 0, "no UI error")
    expect(not texts(W.player.PlayerGui.SABFarmGui):lower():find("phone", 1, true), "no word about a phone")
end
S.v45_inset = function() -- Roblox counts AbsolutePosition from under its top bar (58 px): places must not creep
    FS = {}
    local W, SAB = setup({ vpx = 1280, vpy = 811 })
    sim(1)
    local U = SAB.U
    for _, f in ipairs({ U.root, U.tgRoot }) do rawget(f, "_p").AbsolutePosition = Vector3.new(0, -58, 0) end
    U.root.Position, U.tgRoot.Position = UDim2.new(0, 100, 0, 200), UDim2.new(0, 30, 0, 300)
    U.cfgName.Text = "p"
    for _ = 1, 4 do click(U.cfgSave) sim(0.2) click(U.cfgLoad) sim(0.3) end
    expect(U.root.Position.X.Offset == 100 and U.root.Position.Y.Offset == 200, "the window stays after 4 saves (y " .. U.root.Position.Y.Offset .. ")")
    expect(U.tgRoot.Position.Y.Offset == 300, "the button too (y " .. U.tgRoot.Position.Y.Offset .. ")")
    FS["SAB/configs/old.txt"] = "V|1\nW|5|0\nG|10|0"
    U.cfgName.Text = "old" click(U.cfgLoad) sim(0.3)
    expect(U.root.Position.Y.Offset == 200, "the crept places in a v44 file are not used")
end
S.v45_hide_kill = function() -- X hides, the minus gives the bar, shutting down asks first
    local W, SAB = setup({})
    start(SAB) sim(1)
    local U = SAB.U
    click(U.xB) sim(0.2)
    expect(SAB.S.alive and SAB.S.running and not U.root.Visible and U.tgRoot.Visible ~= false, "X only hides: the farm goes on")
    expect(has(texts(W.player.PlayerGui.SABToggle), "Tap the butter button"), "and says how to get it back, once")
    sim(5) expect(not has(texts(W.player.PlayerGui.SABToggle), "Tap the butter button"), "for 4 s")
    click(U.tgBtn) sim(0.2) click(U.minB) sim(0.2)
    expect(U.mini.Visible and not U.root.Visible and not U.farm.Visible, "the minus: only the bar")
    click(U.miniB) sim(0.2) expect(not SAB.S.running, "Stop on the bar") click(U.miniB) sim(0.2) expect(SAB.S.running, "and Start")
    click(U.miniO) sim(0.2) expect(U.root.Visible and not U.mini.Visible and U.farm.Visible, "and back to the window")
    click(U.tabSet) sim(0.2)
    click(U.killAsk) sim(0.2)
    expect(SAB.S.alive and U.killB.Visible and not U.killAsk.Visible, "Shut down asks for a second tap")
    sim(5) expect(U.killAsk.Visible and not U.killB.Visible, "which runs out after 4 s")
    click(U.killAsk) sim(0.2) click(U.killB) sim(0.5)
    expect(not SAB.S.alive and findGui(W) == nil, "the second tap shuts down")
end
S.v45_outside = function() -- a setting something else changes shows by itself
    local W, SAB = setup({})
    local U, CFG = SAB.U, SAB.CFG
    click(U.tabSrv) sim(0.5)
    CFG.Help, CFG.Campfire = not CFG.Help, not CFG.Campfire sim(1.2)
    expect(U.helpT.Text == "HELP WAXES: " .. (CFG.Help and "ON" or "OFF") and U.campT.Text == "CAMPFIRE: " .. (CFG.Campfire and "ON" or "OFF"), "switches follow CFG")
    click(U.tabBut) sim(0.5)
    CFG.Targets.breakfast, CFG.Targets.applepie = true, nil sim(1.2)
    expect(U.LST.rows.breakfast.on == true and U.LST.rows.applepie.on == false, "ticks too")
    click(U.tabRun) CFG.Every = 77 sim(1.2)
    expect(U.secB.Text == "77", "and numbers")
    U.secB.Text = "abc" U.secB.FocusLost:Fire() sim(1)
    expect(CFG.Every == 77 and U.secB.Text == "77", "a word is not taken, the old number comes back")
    U.secB.Text = "90" U.secB.FocusLost:Fire() sim(0.2)
    expect(CFG.Every == 90, "leaving the field sets it")
end
S.v45_managed = function() -- the team module's settings: a lock, the reason, and a tap changes nothing
    local W, SAB = setup({})
    local U, CFG = SAB.U, SAB.CFG
    CFG.Rejoin = false
    GENV.SAB_TEAM = { alive = true, managedUI = function(u) u.managed("rejT", "Kept off, it would land in a public server.") u.managed("ghostT", "The team keeps you hidden.") u.managed(u.pfMem, "The team keeps this at 1600.") end }
    sim(1.2)
    click(U.tabSet) sim(0.3)
    click(U.rejT) sim(0.2)
    expect(CFG.Rejoin == false and U.rejT.Text == "AUTO REJOIN: OFF", "a tap changes nothing")
    expect(has(U.toastText or "", "public server") and has(texts(U.rejT), "public server"), "the row and the toast say why")
    expect(U.pfMem.TextEditable == false, "a locked field cannot be typed in")
    click(U.tgGhost) sim(0.2) expect(not CFG.Ghost and not CFG.GhostHelps and has(U.toastText, "hidden"), "the ghost label is locked with its setting")
    click(U.tabSrv) sim(0.3) click(U.tabSet) sim(0.3)
    expect(U.sw[U.rejT].locked ~= nil, "still locked when the page is opened again")
    GENV.SAB_TEAM.alive = false sim(1.2)
    expect(U.sw[U.rejT].locked == nil and U.pfMem.TextEditable == true, "the module stopped: open again")
    click(U.rejT) sim(0.2) expect(CFG.Rejoin == true, "and it works")
    GENV.SAB_TEAM = { alive = true } sim(1.2) expect(next(U.locks) == nil, "an older module without the call: no locks, no error")
    GENV.SAB_TEAM = nil
end
S.v45_autosave = function() -- a tap is kept in the setup this account loads at launch
    FS = {}
    local W, SAB = setup({})
    sim(1)
    click(SAB.U.sellT) sim(4)
    expect(next(FS) == nil or not has(table.concat((function() local o = {} for k in pairs(FS) do o[#o + 1] = k end return o end)(), ","), "configs/"), "without a setup at launch nothing is written")
    click(SAB.U.sellT)
    SAB.U.cfgName.Text = "mine" click(SAB.U.cfgSave) click(SAB.U.cfgAuto) sim(0.5)
    SAB.S.config = "night"
    click(SAB.U.sellT) sim(1)
    expect(has(FS["SAB/configs/mine.txt"], "B|SellJunk|1"), "not at once")
    sim(3)
    expect(has(FS["SAB/configs/mine.txt"], "B|SellJunk|0") and SAB.S.config == "night", "a moment later, the setup in use stays the one you picked")
    GENV.SAB_TEAM = { alive = true, hk = { saveAt = 1e9 } }
    click(SAB.U.sellT) sim(4)
    expect(GENV.SAB_TEAM.hk.saveAt == 0 and has(FS["SAB/configs/mine.txt"], "B|SellJunk|0"), "with the team module its own housekeeping writes it (without the Derby ticks)")
    GENV.SAB_TEAM = nil
end
S.v45_says_why = function() -- buttons that cannot act say so
    FS, QUEUED = {}, {}
    local W, SAB = setup({})
    addTeleport(W) sim(1)
    local U = SAB.U
    click(U.startB) sim(0.2)
    SAB.S.rejoining = true
    click(U.rejB) sim(0.5) expect(has(U.toastText, "lready rejoining"), "Rejoin: " .. U.toastText)
    click(U.plB) sim(0.5) expect(has(U.toastText, "nothing in your hands"), "Wax: " .. U.toastText)
    click(U.crateB) sim(0.5) expect(has(U.toastText, "no crate"), "Open: " .. U.toastText)
    W.give("ApplePieButter") sim(1) SAB.S.running = false
    click(U.sellB) sim(0.5) expect(has(U.toastText, "is ticked, so it is not sold") or SAB.S.placed > 0, "Sell: " .. U.toastText)
    SAB.S.busy, SAB.S.busyText = true, "collecting money..."
    click(U.buyB) sim(0.2) expect(has(U.toastText, "Busy right now: collecting cash"), "busy: " .. U.toastText)
    SAB.S.busy = false
    GENV.SAB_ALT_BOOT = 1
    click(U.autoB) sim(0.3)
    expect(FS["autoexec/SAB_autoload.lua"] == nil and has(U.toastText, "Already installed"), "started by altboot: the other loader is not offered")
    GENV.SAB_ALT_BOOT = nil
end
S.v45_sizes = function() -- three sizes, kept; the phone layout; never bigger than the screen
    FS = {}
    local W, SAB = setup({ vpx = 1280, vpy = 811 })
    sim(1)
    local U = SAB.U
    expect(U.root.Size.X.Offset == 760 and U.root.Size.Y.Offset == 540 and U.root.Position.X.Offset == 260, "760 x 540, centred")
    click(U.tabSet) sim(0.3)
    local segs = U.sw[U.lit.set.size].opts
    click(segs.Compact) sim(0.5)
    expect(U.root.Size.X.Offset == 640 and not U.tabsAll[1].l.Visible and U.set.Visible, "Compact: icons only, same page")
    click(U.sw[U.lit.set.size].opts.Large) sim(0.5)
    expect(U.root.Size.X.Offset == 760 and U.scaler.Scale == 1.2, "Large: 1.2 times")
    U.cfgName.Text = "big" click(U.cfgSave) sim(0.3)
    expect(has(FS["SAB/configs/big.txt"], "S|WinSize|Large"), "saved")
    click(U.sw[U.lit.set.size].opts.Normal) sim(0.5) U.cfgName.Text = "big" click(U.cfgLoad) sim(0.5)
    expect(U.scaler.Scale == 1.2 and SAB.S.winSize == "Large", "and loaded")
    W_CAM.ViewportSize = Vector3.new(742, 360, 0) W_CAM:GetPropertyChangedSignal("ViewportSize"):Fire() sim(1)
    expect(U.root.Size.X.Offset == 556 and U.root.Size.Y.Offset == 344 and U.scaler.Scale == 1 and U.L.phone, "a small screen: the phone layout")
end
S.v45_quiet = function() -- what a repaint writes when nothing changed
    local W, SAB = petWorld({ teams = TEAMS, equipped = { "1", "2" }, teamAttrs = TATTR })
    runWax(W, 4, 5000)
    click(SAB.U.startB) sim(1)
    local mt = getmetatable(SAB.U.root)
    local old, n, on = mt.__newindex, 0, false
    local gui = { SABFarmGui = 1, SABToggle = 1 }
    mt.__newindex = function(o, k, v) if on then local p = o while p do if gui[rawget(p, "_p").Name] then n = n + 1 break end p = rawget(p, "_parent") end end return old(o, k, v) end
    local worst, out = 0, {}
    for _, t in ipairs(TABS) do
        click(SAB.U[t]) sim(3)
        n, on = 0, true sim(5) on = false
        out[#out + 1] = t:sub(4) .. " " .. n worst = math.max(worst, n)
    end
    click(SAB.U.xB) sim(5) n, on = 0, true sim(6) on = false
    mt.__newindex = old
    expect(worst <= 25, "at most a few writes a second on an open page (in 5 s: " .. table.concat(out, ", ") .. ")")
    expect(n == 0, "none while hidden (" .. n .. ")")
end
S.v45_old_kit = function() -- a team module of v118 or older draws its cards with the old calls
    local W, SAB = setup({})
    local U = SAB.U
    local C = U.C
    U.altShown = nil
    click(U.tabAlt) sim(0.3)
    expect(has(texts(U.alt), "team module is not running"), "without the module: a note")
    U.altNote.Text = "" U.altNote.Parent.Parent.Visible = false
    local m = U.card(U.alt, "Mission control", "all accounts, now")
    m:SetAttribute("SABTeam", true)
    local l, d = U.line(m, C.good)
    local r = U.lbl(U.row(m, 12), "account", 9, C.faint, false)
    r.Font = U.FT.mono
    local g = U.grow(m, 10, C.warn)
    local b, hit = U.button(U.row(m, 26), "", C.panel2, 10, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0)), 0
    U.click(b, function() hit = hit + 1 end)
    U.put(l, "6 of 6") U.put(g, "x: y") click(b) sim(0.1)
    expect(l.Text == "6 of 6" and d ~= nil and g.Visible == true and hit == 1, "the old calls still work")
    l.Parent.Visible = false expect(l.Parent.ClassName == "Frame", "a line's label sits in its row")
    for _, k in ipairs({ "accent", "accent2", "bad", "dim", "faint", "good", "info", "ink", "panel2", "text", "warn" }) do if C[k] == nil then expect(false, "colour " .. k) end end
    expect(r.TextSize >= 15 and r.Parent.Size.Y.Offset >= 20, "its tiny text is brought up to size")
end
S.v45_accounts = function() -- the numbers of the new module on the Accounts page
    local W, SAB = setup({})
    local U = SAB.U
    local v = dofile(DIR .. "view_alt.lua")
    GENV.SAB_TEAM = { alive = true, paint = function() U.altPaint(v) end }
    U.altPaint(v) expect(U.lit.alt == nil, "nothing is drawn while another page is open")
    click(U.tabAlt) sim(0.5)
    local t = texts(U.alt)
    expect(has(t, "o_oFlame3") and has(t, "168 Oc") and has(t, "Get ready") and has(t, "Offline for 12 min"), "accounts, numbers, the laptop button")
    click(U.lit.alt.rows[5].b) sim(0.1) expect(has(U.toastText, "although a station is free"), "a tap on a problem says all of it")
    v.off.title, v.off.sub, v.off.ready = "Getting ready, 3 of 6", "Waiting for x", false
    U.altPaint(v) expect(has(texts(U.alt), "Getting ready, 3 of 6"), "repainted in place")
    click(U.tabFarm) sim(0.3) click(U.tabAlt) sim(0.3)
    expect(#U.alt:GetChildren() < 20 and has(texts(U.alt), "o_oFlame3"), "drawn again after leaving")
    GENV.SAB_TEAM = nil
end
S.v45_memreal = function() -- the real memory: shown, never acted on
    local W, SAB = setup({})
    sim(1) expect(SAB.PF.memReal == nil, "not readable here: nothing shown, no error")
    local ED = rawget(Enum, "DeveloperMemoryTag")
    rawset(Enum, "DeveloperMemoryTag", { GetEnumItems = function() return { 1, 2, 3 } end })
    game:GetService("Stats")._p.GetMemoryUsageMbForTag = function(_, t) return 1000 end
    W.memMb = 700
    local r0 = W.sameServer
    sim(35)
    expect(SAB.PF.memReal == 3000 and SAB.PF.mem == 700, "3.0 GB really, the limit still looks at 700 MB")
    click(SAB.U.tabSet) sim(1.2) expect(has(SAB.U.pfInfo.Text, "2.9 GB in use"), "shown: " .. SAB.U.pfInfo.Text)
    expect(W.sameServer == r0, "no rejoin from it")
    rawset(Enum, "DeveloperMemoryTag", ED)
end

S.v45_stop_unlocks = function() -- Stop frees the ghost, the frame rate and the game menus; Start locks them again
    local W, SAB = setup({})
    local U, S, CFG = SAB.U, SAB.S, SAB.CFG
    local T = { alive = true, userStop = function() return CFG.AutoStart == false and S.running == false end }
    T.managedUI = function(u)
        u.managed("rejT", "Kept off.")
        if not T.userStop() then u.managed("ghostT", "The team keeps you hidden.") u.managed("pfFps", "15.") end
    end
    GENV.SAB_TEAM = T
    start(SAB) SAB.PF.setGhost(2) sim(4)
    expect(U.locks.ghostT and U.locks.pfFps and SAB.PF.hold ~= nil, "farming: locked, under the ground")
    click(U.padB) sim(0.2) expect(has(U.toastText, "Tap Stop, switch the ghost off"), "the spot button says the way out: " .. U.toastText)
    click(U.startB) sim(0.3)
    expect(not S.running and not U.locks.ghostT and not U.locks.pfFps and U.locks.rejT, "Stop: free at once, the rest stays")
    click(U.tgGhost) sim(3)
    expect(not CFG.Ghost and SAB.PF.hold == nil, "the ghost label works: back up")
    click(U.startB) sim(0.3) expect(U.locks.ghostT ~= nil, "Start: locked again")
    GENV.SAB_TEAM = nil
end
S.v45_rows_freed = function() -- rows of closed pages are let go, also by a Lua without ephemerons (Luau)
    local W, SAB = petWorld({ teams = TEAMS, equipped = { "1", "2" }, teamAttrs = TATTR })
    local U = SAB.U
    local keep = {} for b, s in pairs(U.sw) do keep[b] = s end
    setmetatable(U.sw, {})
    for _ = 1, 5 do for _, t in ipairs(TABS) do click(U[t]) sim(0.2) end end
    local dead = 0 for b in pairs(U.sw) do if rawget(b, "_destroyed") or not b.Parent then dead = dead + 1 end end
    expect(dead == 0, "no row of a closed page is held (" .. dead .. ")")
    click(U.tabBut) sim(0.5)
    local c0 = #U.conns.but + #U.conns.butList
    for i = 1, 40 do U.LST.bar.box.Text = i % 2 == 0 and "a" or "ap" sim(0.4) end
    U.LST.bar.box.Text = "" sim(0.4)
    expect(#U.conns.but + #U.conns.butList <= c0, "40 searches leave no connections behind (" .. c0 .. " -> " .. #U.conns.but + #U.conns.butList .. ")")
end
S.v45_legend = function() -- the four kinds of stations at once fit under the meter, on every size
    local W, SAB = setup({ vpx = 1280, vpy = 811 })
    local U = SAB.U
    for _, v in ipairs({ { 1280, 811 }, { 800, 600 }, { 742, 360 } }) do
        W_CAM.ViewportSize = Vector3.new(v[1], v[2], 0) W_CAM:GetPropertyChangedSignal("ViewportSize"):Fire() sim(1)
        for _, m in ipairs({ { 10, 8, 4, 2 }, { 0, 20, 4, 0 }, { 24, 0, 0, 0 }, { 12, 12, 10, 14 } }) do
            local H = U.lit.home
            U.meter(H, U.L, m[1], m[2], m[3], m[4])
            local room, low, shown = (U.L.inner - U.L.gap) / 2 - U.L.spad, 0, 0
            for i, e in ipairs(H.keys) do
                if e.l.Visible then
                    shown = shown + 1
                    low = math.max(low, e.l.Position.Y.Offset + 16)
                    if e.l.Position.X.Offset + e.l.Size.X.Offset > room then expect(false, "legend too wide on " .. v[1] .. ": " .. e.l.Text) end
                end
                if (m[i] > 0) ~= e.l.Visible then expect(false, "only what there is: " .. i) end
            end
            local cells = H.cell[#H.cell]
            if not (H.next.Position.Y.Offset >= low and H.next.Position.Y.Offset + 16 < H.two.Size.Y.Offset and 45 + cells.Position.Y.Offset + cells.Size.Y.Offset <= H.keys[2].l.Position.Y.Offset + (m[2] == 0 and 999 or 0)) then expect(false, "lines overlap on " .. v[1]) end
        end
    end
    expect(true, "every size, every mix")
end
S.v45_save_stopped = function() -- after Stop a tap is still kept, and Stop itself is not written as "do not start"
    FS = {}
    local W, SAB = setup({})
    sim(1)
    local U = SAB.U
    local f = "SAB/configs/acct_x.txt"
    start(SAB) sim(0.5)
    SAB.saveConfig("acct_x") SAB.setAutoload("acct_x")
    click(U.startB) sim(0.3) click(U.sellT) sim(4)
    expect(not SAB.S.running and has(FS[f], "B|SellJunk|0") and has(FS[f], "B|AutoStart|1"), "without the team module: the tap is saved, start-at-launch is as before")
    expect(SAB.CFG.AutoStart == false, "and it stays stopped now")
    local called
    GENV.SAB_TEAM = { alive = true, hk = { saveAt = 1e9 }, userStop = function() return true end, uiSave = function(n) called = n SAB.saveConfig(n) end }
    click(U.sellT) sim(4)
    expect(called == "acct_x" and has(FS[f], "B|SellJunk|1") and has(FS[f], "B|AutoStart|1") and GENV.SAB_TEAM.hk.saveAt == 1e9, "with it: saved too, through the module")
    GENV.SAB_TEAM = nil
    click(U.startT) sim(4) click(U.startT) sim(4)
    expect(has(FS[f], "B|AutoStart|" .. (SAB.CFG.AutoStart and "1" or "0")), "a tap on the switch itself is for good")
end
S.v45_job_pause = function() -- a job of the team module pauses the farm: that is not a Stop
    local W, SAB = setup({})
    local U, S, CFG = SAB.U, SAB.S, SAB.CFG
    start(SAB) sim(0.5)
    GENV.SAB_TEAM = { alive = true, mode = "x", modeWords = function() return "Bringing butters to FlamedYou2. 17 of 18 Derby stations waxing" end, userStop = function() return CFG.AutoStart == false and S.running == false end }
    S.running = false sim(1.2)
    local t = texts(U.farm)
    expect(has(t, "Bringing butters to FlamedYou2") and not has(t, "Stopped") and U.startB.Text == "Stop", "Home says what is being done, with Stop")
    click(U.startB) sim(0.3) expect(CFG.AutoStart == false and U.startB.Text == "Start", "Stop during the job")
    S.running = true sim(2.5) expect(S.running == false, "holds when the job ends")
    click(U.startB) sim(2.5) expect(S.running and CFG.AutoStart, "until Start")
    GENV.SAB_TEAM = nil
end
S.v45_menu = function() -- lists sit under their field and close by themselves
    local W, SAB = setup({ vpx = 1280, vpy = 811 })
    local U = SAB.U
    FS["SAB/configs/a.txt"], FS["SAB/configs/b.txt"] = "V|1", "V|1"
    for _, z in ipairs({ "Normal", "Compact", "Large" }) do
        SAB.S.winSize = z U.restyle() click(U.tabSet) sim(0.3)
        local k = U.L.scale
        local function put(o, x, y, w, h) local p = rawget(o, "_p") p.AbsolutePosition, p.AbsoluteSize = Vector3.new(x, y, 0), Vector3.new(w, h, 0) end
        put(U.body, 100, 50, U.L.w * k, U.L.h * k) -- (what Roblox would measure)
        put(U.cfgName, 100 + 300 * k, 50 + 200 * k, 190 * k, 36 * k)
        click(U.cfgPick) sim(0.1)
        local f for _, c in ipairs(U.menuF:GetChildren()) do if c.ClassName == "Frame" then f = c end end
        expect(math.abs(f.Position.X.Offset - 300) < 0.01 and math.abs(f.Position.Y.Offset - 240) < 0.01 and math.abs(f.Size.X.Offset - 190) < 0.01, z .. ": 4 px under the field, as wide (" .. f.Position.X.Offset .. ", " .. f.Position.Y.Offset .. ")")
        U.set.CanvasPosition = Vector2.new(0, 30) sim(0.1) expect(U.menuF == nil, "scrolling closes it")
        click(U.cfgPick) sim(0.1) click(U.tabRun) sim(0.1) expect(U.menuF == nil, "another page too") click(U.tabSet) sim(0.2)
        click(U.cfgPick) sim(0.1) click(U.menuF) sim(0.1) expect(U.menuF == nil, "a tap beside it")
        click(U.cfgPick) sim(0.1)
        W.uis.InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1, Position = Vector3.new(300, 300, 0) }) sim(0.1) expect(U.menuF ~= nil, "a press inside is the window's own")
        W.uis.InputBegan:Fire({ UserInputType = Enum.UserInputType.MouseButton1, Position = Vector3.new(20, 20, 0) }) sim(0.1) expect(U.menuF == nil and #U.conns.menu == 0, "a press in the game")
    end
end
S.v45_small = function() -- the rest of the Dec 27 review
    local W, SAB = petWorld({ teams = TEAMS, equipped = { "1", "2" }, teamAttrs = TATTR })
    local U, CFG = SAB.U, SAB.CFG
    GENV.SAB_TEAM = { alive = true, managedUI = function(u) u.managed("pfMem", "kept") end } sim(1.2)
    click(U.tabSet) sim(0.3) local m = CFG.MemLimit
    U.pfMem.Text = "5" U.pfMem.FocusLost:Fire() sim(1) expect(CFG.MemLimit == m and U.pfMem.Text == tostring(m), "a locked field takes nothing")
    expect(has(texts(U.set), "Pause helping when memory passes"), "the memory line says what the number does here")
    click(U.tabPet) sim(1.2)
    local r = SAB.PX.rows.Koala
    click(r.b) click(r.w) sim(0.1) expect(CFG.Pets.Koala == nil and has(U.toastText, "team sets this"), "Adopt and Wish belong to the team")
    click(r.f) sim(0.1) click(r.w) sim(0.1) expect(CFG.Pets.Koala.f == -1 and CFG.Pets.Koala.w, "but for a pet on Keep")
    click(U.tabTeam) sim(0.5) expect(has(texts(U.team), "Goes on 4 s before a wax finishes"), "the glaze lead that really counts")
    U.toast("PINKYSAYSG: holding Strawberry Shortcake for 6 min although a station is free; memory 1500 MB; not answering for a while", "warn")
    local n = 0 for _, d in ipairs(U.toastF:GetDescendants()) do if rawget(d, "_p").TextWrapped then n = n + 1 end end
    expect(n == 1 and U.toastF.Size.Y.Offset >= 56 and U.toastF.Size.X.Offset <= U.L.w - U.L.side - 32, "a long message wraps")
    W_CAM.ViewportSize = Vector3.new(742, 360, 0) W_CAM:GetPropertyChangedSignal("ViewportSize"):Fire() sim(1)
    expect(U.title.Position.X.Offset == U.L.side, "phone: the drag strip starts beside the tabs")
    GENV.SAB_TEAM = nil
end

local fn = S[name]
if not fn then print("unknown scenario " .. tostring(name)) os.exit(2) end
print("== " .. name)
local ok, err = pcall(fn)
if not ok then fails = fails + 1 print("  FAIL scenario crashed: " .. tostring(err)) end
expect(#THREAD_ERRORS == 0, "no unhandled thread errors (" .. #THREAD_ERRORS .. ")")
for _, e in ipairs(THREAD_ERRORS) do print("    " .. e) end
print(("== %s: %d passed, %d failed"):format(name, passes, fails))
os.exit(fails == 0 and 0 or 1)
