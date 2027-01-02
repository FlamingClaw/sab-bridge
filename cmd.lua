--id:1798926511390
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local R=getgenv().SP_ROLLS local S,T=getgenv().SAB,getgenv().SAB_TEAM local function g(k) return R.cnt[k] or 0 end local now=workspace:GetServerTimeNow()
local o={} for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do local n=st:GetAttribute("HasSquishy") and T.waxName(st) if n and (n:find("Banana")) then o[#o+1]=math.floor((st:GetAttribute("PourEnd") or 0)-now) end end
local o2={} for _,l in ipairs(S.logAll or {}) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) if l:find("WAXED Banana") then o2[#o2+1]=l:sub(1,8) end end
print(B.me,os.date("%H:%M:%S"),"rolls",R.n,"sec",math.floor((R.done or os.clock())-R.t0),"BAN",g("BananaSplitButter"),"PAN",g("PancakeStackButter"),"GRI",g("GrilledCheeseButter"),"LEFT",table.concat(o," "),"AT",table.concat(o2," "),"n",T.dw.n,"live",T.dw.live,"free",table.concat({T.freeStations()},"/"))
