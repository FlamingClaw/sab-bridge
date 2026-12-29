--id:1798522393084
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
-- read only: what each pet gives, why the teams are scored as they are
local S,T=getgenv().SAB,getgenv().SAB_TEAM local LP=game.Players.LocalPlayer local FU=S.FU
local co=coroutine.running()
local d=S.PX.data() or {}
print("##",B.me,"display",LP.DisplayName,"stations",LP:GetAttribute("WaxStations"),"stack",T.full,"findsShort",T.findsShort())
if T.role=="main" then
 for _,n in ipairs({"Elephant","PolarBear","Swan","Goldfish","Triceratops","Goat","Eagle","Snail","Capybara","Kangaroo","StarWhale","Unicorn","Parrot","Kitsune","BobaAxolotl","NebulaSeahorse"}) do local k,v,e=FU.value(n,"Huge") print("  ",n,k,v,e) end
 local function j(t) local o={} for k,v in pairs(t) do o[#o+1]=k.."="..tostring(v) end table.sort(o) return table.concat(o," ") end
 print(" caps",j(FU.caps())) print(" hcaps",j(FU.hcaps()))
 for _,p in ipairs(game.Players:GetPlayers()) do print("  player",p.Name,p.DisplayName) end
end
local have={} for _,p in ipairs(FU.owned(d)) do if p.variant=="Huge" then have[p.name]=(have[p.name] or 0)+1 end end
local function sc(role,l) local t={} for _,n in ipairs(l) do t[#t+1]={name=n,variant="Huge"} end
 local Q=T.shr local key=coroutine.running() local a=FU.score(role,t) Q.co[key]=true local ok,b=pcall(FU.score,role,t) Q.co[key]=nil return string.format("alone %.4f  with gifts %.4f",a,ok and b or -1) end
if T.role=="alt" then
 for _,third in ipairs({"Elephant","Eagle","Swan","Goldfish","Snail","Capybara"}) do if have[third] then print("  farm StarWhale+PolarBear+"..third,sc("farm",{"StarWhale","PolarBear",third})) end end
 print("  farm StarWhale+Elephant+Eagle",sc("farm",{"StarWhale","Elephant","Eagle"}))
else
 for _,x in ipairs({"Elephant","Capybara","Eagle","Kangaroo","Kitsune","Snail","Parrot","PolarBear","Swan"}) do if have[x] then print("  farm PB,Capy,Eagle,Whale,Snail +"..x,have[x],sc("farm",{"PolarBear","Capybara","Eagle","StarWhale","Snail",x})) end end
end
local o={} for k,v in pairs(T.shr.seen) do o[#o+1]=k.."="..v.v.." age "..math.floor(os.clock()-v.at) end print("  seen",table.concat(o," ; "))
