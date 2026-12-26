--id:1798320790614
--to:all
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local a={} for k,v in pairs(LP:GetAttributes()) do if k:find("^Pet") and v~=0 and v~="" and v~=false and #tostring(v)<60 then a[#a+1]=k.."="..tostring(v) end end table.sort(a)
print(B.me,table.concat(a," "):sub(1,900))
local FU=S.FU local t={} pcall(function() for n,l in pairs(FU.teams or FU.cur or {}) do local o={} for _,p in ipairs(type(l)=="table" and (l.list or l.pets or l) or {}) do if type(p)=="table" then o[#o+1]=tostring(p.variant or "").." "..tostring(p.name) else o[#o+1]=tostring(p) end end t[#t+1]=tostring(n)..":"..table.concat(o,"+") end end) print("  teams",table.concat(t," | "):sub(1,600))
print("  boosts",LP:GetAttribute("SavedBoosts"),"dice",tostring(LP:GetAttribute("Dice") or LP:GetAttribute("SavedDice")))
print("  help",S.HX.msg,"n",S.HX.n,"fails",S.HX.fails,"waits",S.HX.waits,"skip",S.HX.skipN,"| dw",T.dw.msg)
local v=require(game.ReplicatedStorage.Modules.SquishyInfo).FireNoodlesButter print("  FN",v and game:GetService("HttpService"):JSONEncode({v.waxDuration,v.rarity,v.price,v.income}))
for i=math.max(1,#T.log-0),#T.log do end
local n=0 for _,l in ipairs(T.log) do local x=tostring(l) if x:find("could not give") or x:find("rror") or x:find("stuck") then n=n+1 if n<=5 then print("   L",x:sub(1,170)) end end end
