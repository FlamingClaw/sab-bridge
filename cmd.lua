--id:1798926406648
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local now=workspace:GetServerTimeNow() local R=getgenv().SP_ROLLS or {cnt={},t0=os.clock(),n=0,hit={}}
local function g(k) return R.cnt[k] or 0 end
local leg=0 for _,k in ipairs({"GummyButter","DubaiButter","TanghuluButter","BlossomButter","CookieButter","SpicyButter"}) do leg=leg+g(k) end
local el=(R.done or os.clock())-R.t0
print(B.me,os.date("%H:%M:%S"),"rolls",R.n,"sec",math.floor(el),"/min",("%.1f"):format(R.n/el*60),"BAN",g("BananaSplitButter"),"PAN",g("PancakeStackButter"),"SMA",g("SmashCheeseburgerButter"),"GRI",g("GrilledCheeseButter"),"CHE",g("CherryPieButter"),"LEG",leg,"FIRE",g("FireNoodlesButter"),"Srolls",S.S.rolls)
local o={} for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do local n=st:GetAttribute("HasSquishy") and T.waxName(st) if n and (n:find("Banana") or n:find("Pancake") or n:find("Grill")) then o[#o+1]=n:sub(1,4)..math.floor((st:GetAttribute("PourEnd") or 0)-now) end end
local o2={} for _,l in ipairs(S.logAll or {}) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) if l:find("WAXED Banana") or l:find("gave Banana") then o2[#o2+1]=l:sub(1,8) end end
local W={} for _,a in ipairs({"PetWaxSpeed","PetLongWax","PetSocialWax","PetGlazeBonus","PetExtraRolls"}) do W[#W+1]=a.."="..tostring(LP:GetAttribute(a)) end
print("  BEST",table.concat(o," "),"waxed at",table.concat(o2," "),"| Dn",T.dw.n,"live",T.dw.live,"free",table.concat({T.freeStations()},"/"),"stk",T.fill.inStack,"mine",tostring(T.clan.derbyMine),table.concat(W," "))
if T.role=="main" then local r=game.ReplicatedStorage.Remotes.ClanRequest local ok,d=pcall(function() return r:InvokeServer("gw","top") end) local rows=ok and type(d)=="table" and ((d.data and d.data.rows) or d.rows) if rows then for i=1,3 do local x=rows[i] if x then print("  TOP",i,x.nm,x.s) end end end
 local GP=game.ReplicatedStorage.Modules.PetInfo print("  share",tostring(readfile("SAB/team_derbyshare.txt"))) end
