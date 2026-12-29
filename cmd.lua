--id:1798521166475
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S,T=getgenv().SAB,getgenv().SAB_TEAM
local d=S.PX.data() or {} local own,eq={},{}
local set={} for _,id in ipairs(d.equipped or {}) do set[tostring(id)]=true end
for _,p in ipairs(d.pets or {}) do local n=(p.size and p.size~="" and p.size.." " or "")..tostring(p.name) own[n]=(own[n] or 0)+1 if p.equipped or set[tostring(p.id)] then eq[#eq+1]=n end end
print(B.me,"slots",S.FU.slots(),"worn",table.concat(eq,", "))
local L={} for n,c in pairs(own) do if n:find("Elephant") or n:find("Polar") or n:find("Swan") or n:find("Snail") then L[#L+1]=n.." x"..c end end table.sort(L) print("   own",table.concat(L,", "))
local a={} for k,v in pairs(game.Players.LocalPlayer:GetAttributes()) do k=tostring(k) if k:find("Pet") or k:find("Social") or k:find("Shared") or k:find("Wax") then a[#a+1]=k.."="..tostring(v):sub(1,40) end end table.sort(a) print("   ",table.concat(a," "))
