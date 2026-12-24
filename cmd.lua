--id:1798117451835
--to:o_oFlame3,PINKYSAYSG,Lightning_God121
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB
local LP=game:GetService("Players").LocalPlayer local RS=game:GetService("ReplicatedStorage")
local now=workspace:GetServerTimeNow()
print(B.me,"v"..T.version,"t",math.floor(now),"weather",RS:GetAttribute("WeatherCycle"),"saved",LP:GetAttribute("SavedBoosts"),"gp",LP:GetAttribute("GoldenPulls"),"fastEnds",LP:GetAttribute("WrapFastWaxEnds"),"ready",LP:GetAttribute("WrapReady"),"paused",LP:GetAttribute("AutoRollPaused"),"free",LP:GetAttribute("WaxStations"),LP:GetAttribute("WaxingCount"),"held",LP:GetAttribute("SquishyEquipped"),"crateW",SAB.CRATE and SAB.CRATE.waiting,"camp",T.campFirst,"mode",tostring(T.mode):sub(1,100))
local plot=SAB.S.plot local GP=require(RS.Modules.GamepassPerks) local o={}
for _,s in ipairs(plot.WaxStations:GetChildren()) do local e=s:GetAttribute("PourEnd") if type(e)=="number" and e>now then local a=s:GetAttributes() local r={} for k,v in pairs(a) do if k:find("Pour") or k=="Butter" or k=="Helpers" or k:find("Wax") then r[#r+1]=k.."="..tostring(v):sub(1,40) end end o[#o+1]=s.Name..":left"..math.floor(e-now).." "..table.concat(r,",") end end
for i=1,math.min(#o,5) do print("  ",o[i]) end
print("  dur",GP.getWaxDuration(LP,"FrostedAnimalCookieButter"),"mult",GP.getWrapWaxMult(LP),"boost",GP.getWaxBoostMult(LP))
local n=0 for _,l in ipairs(SAB.logAll or {}) do local t=type(l)=="table" and tostring(l.t or l[1]) or tostring(l) if t:find("Golden") or t:find("GOLD") or t:find("CRATE") or t:find("crate") or t:find("points") then n=n+1 if n<=14 then print("  L",t:sub(1,150)) end end end
