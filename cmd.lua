--id:1798926070698
--to:all
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer local T=getgenv().SAB_TEAM or {}
local a={} for k,v in pairs(LP:GetAttributes()) do if tostring(k):find("Ready") or tostring(k):find("Pass") or tostring(k):find("Golden") or tostring(k):find("Present") or tostring(k):find("Mystery") or tostring(k):find("Pantry") or tostring(k):find("Dice") or tostring(k):find("Floor") or tostring(k):find("WaxStations") or tostring(k):find("Stack") or tostring(k):find("Snow") or tostring(k):find("Advent") or tostring(k):find("Daily") or tostring(k):find("Roll") or tostring(k):find("Group") then a[#a+1]=k.."="..tostring(v) end end table.sort(a)
local P=require(RS.Modules.PlotInfo)
local ny=require(RS.Modules.NewYearPassConfig)
local NX="?" pcall(function() NX=workspace:GetAttribute("NextStartsAt") or RS:GetAttribute("NextStartsAt") or "nil" for _,x in ipairs(game:GetDescendants()) do if x.Name=="AdminAbuseClient" then NX=tostring(x:GetAttribute("NextStartsAt")).." "..x:GetFullName() break end end end)
local unk={} local SI=require(RS.Modules.SquishyInfo) for n,v in pairs(SI) do if v.rarity=="Diner" or v.rarity=="Snack Run" then unk[#unk+1]=n..":"..tostring(v.waxDuration) end end
local gok="?" pcall(function() gok=tostring(LP:IsInGroup(431258109)) end)
print(B.me,"team",tostring(T.VER or T.version or T.ver),"T",os.time(),"stations",P.waxStationCount,"/",P.totalWaxStationCount,"floor5",tostring(P.isFloor5Live()),"NYlive",tostring(ny.isLive(os.time())),"started",tostring(ny.started and ny.started(os.time())),"nextShow",tostring(NX),"inGroup",gok)
print("ATTR",table.concat(a," ; "))
