--id:1798925693340
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local RS=game:GetService("ReplicatedStorage")
local main=T.role=="main"
print(B.me,T.role,os.date("%H:%M:%S"),"ver",T.version,"BEST",T.BEST,"place",game.PlaceVersion)
if main then
 local R=require(RS.Modules.SquishyRNG) local s={} for _,k in ipairs(R.Keys) do local v=R.Values[k] s[#s+1]=k..":"..v.weight.."/"..tostring(v.focusWeight).."/"..#v.squishies end print("RNG",table.concat(s," "))
 local SI=require(RS.Modules.SquishyInfo) local L={} for k,v in pairs(SI) do if type(v)=="table" and v.rarity=="Diner" then L[#L+1]=("%s inc %.3g price %.3g wax %s"):format(k,v.income,v.price,tostring(v.waxDuration)) end end print("DINER",table.concat(L,"; "))
 local A=require(RS.Modules.AdminShowConfig) local g={} for k,v in pairs(A.Glazes) do g[#g+1]=k.." x"..v.Mult.." "..tostring(v.Chance) end print("GLZ",table.concat(g," ; "))
 print("SHARE",tostring(readfile("SAB/team_derbyshare.txt")))
end
local a={} for k,v in pairs(LP:GetAttributes()) do local l=tostring(k):lower() if l:find("luck") or l:find("roll") or l:find("wax") or l:find("income") or l:find("glaze") or l:find("cash") or l:find("money") or l:find("mult") or l:find("speed") or l:find("perk") or l:find("stack") then a[#a+1]=k.."="..tostring(v):sub(1,24) end end table.sort(a)
local s=table.concat(a," ") for i=1,#s,270 do print("  AT",s:sub(i,i+269)) end
local D=T.dw print("  DW n",D.n,"base",D.base,"live",D.live,"tier",D.tier,"helped",D.helped,"on",D.on,"share",D.share,"msg",tostring(D.msg):sub(1,90))
print("  FX idle",T.fx.idle,"extra",T.fx.extra,"short",T.fx.short,"free",table.concat({T.freeStations()},"/"),"fill",T.fill.inStack,T.fill.cap,"glazed",tostring(T.fill.glazed),"full",tostring(T.full),"upS",math.floor(os.clock()-T.loadedAt),"pulls",T.unstick.pulls)
local P=S.S.plot local ws=P and P:FindFirstChild("WaxStations") local o={}
local function lp(st) local b={} for k,v in pairs(st:GetAttributes()) do b[#b+1]=k.."="..tostring(v):sub(1,14) end return table.concat(b,",") end
local one
for _,st in ipairs(ws and ws:GetChildren() or {}) do if st:GetAttribute("HasSquishy") then local n=T.waxName(st) o[n or "?"]=(o[n or "?"] or 0)+1 if n and n:find("Banana") then one=one or lp(st) end else o.EMPTY=(o.EMPTY or 0)+1 end end
local q={} for k,v in pairs(o) do q[#q+1]=k.."x"..v end table.sort(q) print("  ST",table.concat(q," ")) print("  STAT",tostring(one):sub(1,260))
