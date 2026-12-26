--id:1798276626480
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB local LP=game.Players.LocalPlayer
if not T then print(B.me,"no team") return end
local function s(x) return tostring(x) end
print(B.me,os.date("%H:%M:%S"),"v"..T.version,"PV",game.PlaceVersion,"place",game.PlaceId,"job",game.JobId:sub(1,8),"srv",T.serverKind(),"boot",G.SAB_ALT_BOOT and os.date("%H:%M:%S",G.SAB_ALT_BOOT) or "nil","ref",s(G.SAB_ALT_REF):sub(1,7),"up",math.floor(workspace.DistributedGameTime).."s","teamLoaded",math.floor(os.clock()-(T.loadedAt or 0)).."s ago")
local pl={} for _,p in ipairs(game.Players:GetPlayers()) do pl[#pl+1]=p.Name end
print("  players",#pl,table.concat(pl,","))
print("  BEST",s(T.BESTNAME),s(T.BESTRAR),"gated",s(T.gated),"tierRank",s(T.tierRank),"tierNew",s(T.tierNew),"tierSoon",s(T.tierSoon()))
local NR=G.SAB_NOROBUX or {} print("  robux n",s(NR.n),"last",s(NR.last),"watch",s(NR.on),"err",s(NR.err))
pcall(function() if setthreadidentity then setthreadidentity(8) end end)
pcall(function() local g=game:GetService("CoreGui"):FindFirstChild("PurchasePromptApp") local n=g and #g:GetDescendants() or -1 print("  purchaseApp",g and s(g.Enabled) or "none","desc",n) end)
pcall(function() local g=game:GetService("CoreGui"):FindFirstChild("RobloxPromptGui") local o=g and g:FindFirstChild("promptOverlay") local e=o and o:FindFirstChild("ErrorPrompt") print("  errorPrompt",s(e and e.Visible)) end)
local L={} for k,v in pairs(LP:GetAttributes()) do local v2=s(v) if #v2>90 then v2=v2:sub(1,90).."~" end
 if k:find("Present") or k:find("Wrap") or k:find("Dice") or k:find("Snow") or k:find("Advent") or k:find("Pass") or k:find("Boost") or k:find("Daily") or k:find("Gift") or k:find("Golden") or k:find("Ready") or k:find("Claim") or k:find("Elf") or k:find("Saved") or k:find("Card") or k=="SquishyEquipped" or k:find("Starter") or k:find("Lucky") then L[#L+1]=k.."="..v2 end end table.sort(L)
print("  ATTR",table.concat(L," ; "))
local P=T.pass or {} print("  pass live",s(P.live),"rank",s(P.rank),"pts",s(P.points),"open",s(P.open),"| adv",s(T.adv and T.adv.msg),"| snow",s(T.snow and T.snow.msg),"bought",s(T.snow and T.snow.bought),"| x11",s(T.x11 and T.x11.msg),"rolls",s(T.x11 and T.x11.rolls),"fails",s(T.x11 and T.x11.dieFails),"| pres",s(T.pres and T.pres.n),"| boosts used",s(T.bst and T.bst.used),"| lim",s(T.lim.msg),"| popups",s(T.pops and T.pops.n),"panels",s(T.pn and T.pn.n),"| wc",s(T.wc.n),"card",s(T.clan.card and T.clan.card.week))
-- visible big panels
local pg=LP.PlayerGui local GS=game:GetService("GuiService")
for _,g in ipairs(pg:GetChildren()) do if g:IsA("ScreenGui") and g.Enabled and g.Name~="MainGui" then
 local n=0 for _,c in ipairs(g:GetChildren()) do if c:IsA("GuiObject") and c.Visible and c.AbsoluteSize.X>60 then n=n+1 end end
 if n>0 then print("   GUI",g.Name,n) end end end
local mg=pg:FindFirstChild("MainGui") if mg then print("  MainGui enabled",s(mg.Enabled))
 for _,c in ipairs(mg:GetChildren()) do if c:IsA("GuiObject") and c.Visible and c.AbsoluteSize.X>150 and c.AbsoluteSize.Y>100 then
  local t={} for _,d in ipairs(c:GetDescendants()) do if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible and #d.Text>1 and #t<8 then t[#t+1]=d.Text:sub(1,28) end end
  print("   MAIN",c.Name,math.floor(c.AbsoluteSize.X).."x"..math.floor(c.AbsoluteSize.Y),table.concat(t," / "):gsub("\n"," ")) end end end
