--id:1795410482885
local B = ...
local SAB = getgenv().SAB
local plr = game.Players.LocalPlayer
local out = {}
local function p(s) out[#out + 1] = s end
p(("place version %s | job %s | uptime %.0f s"):format(tostring(game.PlaceVersion), game.JobId:sub(1, 8), workspace.DistributedGameTime))
p(("farm alive %s running %s uiErrs %s | reason: %s"):format(tostring(SAB and SAB.S.alive), tostring(SAB and SAB.S.running), tostring(SAB and SAB.S.uiErrs), tostring(SAB and SAB.S.reason)))
-- every name the script refers to: is it anywhere in the game (instance or attribute)?
local NAMES = {"ALL","ANY","AUTO","About","Activity","Admin","AdminAbuseClient","AdminShow","AdminShowSync","ApplePieButter","Assets","Attachment","AutoBuild","AutoFuse","AutoIndex","AutoRoll","AutoRollAction","AutoRollOn","AutoRollRules","AutoRollStop","AutoStart","Automatic","BIG","BLOCKED","BOUGHT","BUY","BakeryCrate","BasePart","Bases","Beam","BerryCrate","Best","BestCrate","Big","BillboardGui","BoardValueMoney","Body","BreakfastButter","Bulb","Butters","BuyPrompt","BuyPromptAttachment","CHURN","CLEAR","Calm","Campfire","CampfireBoost","CantaloupeButter","Cash","Celestial","CelestialCrate","CheesecakeButter","CherryButter","CinnamonRollButter","ClanBoard","ClanEvent","ClanRequest","ClientEffects","Coins","Collect","Common","Confetti","Config","CoreGui","Countdown","Crate","CrateAction","CrateInfo","CrateStand","CrateUpdate","Crates","CreamPuffButter","Decal","Delta","Discard","Divine","DivineCrate","Dream","DreamCrate","EditStack","EditStackAttachment","Effect","Epic","Every","ExpiresAt","FREE","FairyLights","Farm","FastWax","FinishAllCredits","Fire","FireServer","Fireworks","FpsCap","Frame","Full","FusePass","FusePass4","FusePass5","GetSquishiesDiscovered","Ghost","GhostHelps","GiftReceived","GiftThanks","Glaze","GlazeLead","GoalPoint","GourmetCrate","GraphicsLow","GuiButton","GuiObject","GuiService","GuildUpGlaze","HasSquishy","Heartbeat","Help","HelpGuild","Helpers","Helping","HideBases","HideHud","HideMine","Holder","Home","HttpService","Huge","Humanoid","HumanoidRootPart","Idle","IndexRefresh","IndexRowComplete","Instance","InvokeServer","KEEP","KILL","LOAD","Ladder","Leaderboards","Legendary","Lever","Light","Lighting","Limited","Lite","Live","LocalToppingsHandler","LogSeat","Loop","MONEY","MainGui","MemLimit","Model","Modules","Money","MoneyValue","Mythic","NameBox","NameText","Naming","NewSquishyDiscovered","NightCampfire","NightSeats","NoRender","Normal","OFF","Occupant","Open","Opening","Packages","ParticleEmitter","Performance","Pet","PetBillboard","PetBuy","PetEquipBought","PetInfo","PetInventory100","PetInventory50","PetLongWax","PetMeadowSpawns","PetNameGui","PetRequest","PetSocialWax","PetWaxSpeed","PetWish","PetWishCredits","Pets","PetsData","Picnic","PicnicCrate","PlacePrompt","Plate","PlayerGui","PlayerScripts","Players","PlotNumber","Plots","PostEffect","PourEnd","PourFull","PourId","PourLong","PourOwner","PriceText","ProximityPrompt","Quests","REFRESH","RUNNING","Rare","RarityText","Rejoin","RemoteEvent","RemoteFunction","Remotes","RenderStepped","ReplicatedStorage","RobloxPromptGui","RollConfirmAsk","RolledSquishy","RolledSquishyPlaceHolder","Root","RoyalCrate","Rules","RunService","SAB","SABError","SABFarmGui","SABToggle","SAVE","SET","SOLD","START","STOP","STOPPED","Say","ScreenGui","Scripts","ScrollingFrame","Seat","SellJunk","SellSquishy","SendNotification","Server","Settings","Shower","ShowerClear","ShowerTaken","SkinProps","Smoke","SnackCrate","SnapGlaze","Sparkles","Spot","Squishies","SquishyEquipped","SquishyHandler","SquishyInfo","SquishyPlaceHolder","SquishyRollAnimation","SquishyStack","StackBandScale","StarterGui","Starting","State","Stats","Stepped","Strategy","StrawberryCrepeButter","StrawberryShortcakeButter","SugarRushCrate","SuperFastWax","SurfaceGui","Switch","Systems","TeamFull","TeamGlaze","TeamNormal","TeamWax","Teams","TeleportService","Text","TextBox","TextButton","TextLabel","Texture","TimerGui","TimerLabel","TiramisuButter","TitleLabel","Tool","ToppingCullHandler","Trail","UICorner","UIGradient","UIListLayout","UIPadding","UISizeConstraint","UIStroke","Until","UserInputService","VIP","Variant","ViewportSize","VirtualInputManager","VirtualUser","WAXED","WISH","Wax","WaxGlow","WaxHelpOff","WaxStations","Wheel","When","Wire","WishStacks","Wishes","Workspace"}
local have = {}
for _, root in ipairs({ game:GetService("ReplicatedStorage"), workspace, plr.PlayerScripts, plr.PlayerGui, plr, game:GetService("Lighting") }) do
    for _, d in ipairs(root:GetDescendants()) do have[d.Name] = true end
    for k in pairs(root:GetAttributes()) do have[k] = true end
end
for k in pairs(plr:GetAttributes()) do have[k] = true end
for _, pl in ipairs(workspace.Plots:GetChildren()) do for k in pairs(pl:GetAttributes()) do have[k] = true end end
local miss = {}
for _, n in ipairs(NAMES) do if not have[n] then miss[#miss + 1] = n end end
p("not found anywhere (" .. #miss .. "): " .. table.concat(miss, " "))
-- the update log's newest entry
local ok, UL = pcall(function() return require(game:GetService("ReplicatedStorage").Modules.UpdateLog) end)
if ok and type(UL) == "table" then
    local e = UL[1] or (UL.entries and UL.entries[1])
    if type(e) == "table" then
        p("update: " .. tostring(e.title) .. " " .. tostring(e.date))
        for _, k in ipairs({ "newContent", "improvements", "fixes" }) do if type(e[k]) == "table" then for _, l in ipairs(e[k]) do p("  - " .. tostring(l)) end end end
    end
end
B.post("health", table.concat(out, "\n"))
print(table.concat(out, "\n"))
