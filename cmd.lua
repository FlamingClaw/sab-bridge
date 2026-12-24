--id:1798114434376
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game:GetService("Players").LocalPlayer
local PX, FU, TM, C, QX = S.PX, S.FU, S.TM, S.CFG, S.QX
local d = PX.data()
print(B.me, "server", math.floor(workspace:GetServerTimeNow()))
local tk = type(tick) == "function" and tick or os.clock
print("FU.lastBuild ago", FU.lastBuild and (tk() - FU.lastBuild), "clock", os.clock() - (FU.lastBuild or 0), "dirtyAt", FU.dirtyAt, "editing", TM.editing, "quiet", FU.quiet(), "inClan", T.clan.inClan, "dpOff", T.dp.off, "hook", QX._dpT == T, "orig", FU._origScore ~= nil and FU._origScore ~= FU.score, "gameTime", math.floor(workspace.DistributedGameTime))
local pl = FU.plan() local o = {} for _, c in ipairs(pl) do o[#o+1] = c.team .. "/" .. c.role .. ("+%.3f"):format(c.gain) end print("PLAN", table.concat(o, " "))
print("cur", TM.current(d), "want", TM.want, "placing", TM.placing, "held", LP:GetAttribute("SquishyEquipped"), "allBusy", TM.allBusy())
for _, k in ipairs({"GuildPetGifts","PetSocialWax","PetIncomeMult","PetExtraRolls","PetRollSpeed","PetLongWax","PetGlazeBonus","PetGlazeUp","MoneyMult","WaxStations","PlotNumber","SocialPetDetail","GlazeCharges","GuildPerkGlaze","IncomePerSecond","Income"}) do print("@", k, (tostring(LP:GetAttribute(k)):gsub("\n", " // "))) end
local a = {} for k, v in pairs(LP:GetAttributes()) do local s = tostring(v) if type(v) ~= "string" or #s < 30 then a[#a+1] = k .. "=" .. s:gsub("\n","/") end end table.sort(a) if T.role == "main" then print("ATTR", table.concat(a, " ")) end
local st = 0 pcall(function() st = require(game:GetService("ReplicatedStorage").Modules.StackIncome).getStackBase(require(LP.PlayerScripts.LocalScript.SquishyHandler).SquishyStack) end) print("stackBase", st)
local w = TM.waxes and TM.waxes() or TM.list or {} local t = PX.srv() local e = {} for i, x in ipairs(w) do if i <= 6 then e[#e+1] = math.floor((x.ends or 0) - t) end end print("waxes", #w, "ends in", table.concat(e, ","))
print("status", S.S.reason, "mode", T.mode, "pullN", T.dp.pulls)
for _, f in ipairs({"owed.txt","econ.txt","pets_off.txt"}) do local ok, b = pcall(readfile, "SAB/team/" .. f) if T.role == "main" then print("FILE", f, ok and b:sub(1, 1500) or "none") end end
if T.role == "main" then
  for _, p in ipairs(game:GetService("Players"):GetPlayers()) do local ok, b = pcall(readfile, "SAB/team/trade_" .. p.Name .. ".txt") print("TRADEFILE", p.Name, p.DisplayName, ok and #b or "none", "with", p:GetAttribute("TradingWith")) local h = p.Character and p.Character:FindFirstChild("HumanoidRootPart") print("  pos", h and tostring(h.Position) or "nil") end
  local r, tot, wh = T.mainRoomOf(d) print("mainRoom", r, tot, wh, "MAIN_CAP", T.MAIN_CAP)
  local g = T.mainGoal() local gg = {} for n, x in pairs(g) do gg[#gg+1] = n .. ":" .. x[""] .. "/" .. x.Big .. "/" .. x.Huge end print("GOAL", table.concat(gg, " "))
end
