--id:1798522223787
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local S,T=getgenv().SAB,getgenv().SAB_TEAM local LP=game.Players.LocalPlayer
local d=S.PX.data() or {} local by={} for _,p in ipairs(d.pets or {}) do by[tostring(p.id)]=p end
local C=S.CFG
print("##",B.me,"role",T.role,"full",T.full,"share",T.dw.share,"on",T.dw.on,"n",T.dw.n,"socialWant",T.socialWant(),"slots",S.FU.slots(),"stations",LP:GetAttribute("WaxStations"),"snail",T.lm.on,T.lm.n)
print(" cfg N="..C.TeamNormal.." F="..C.TeamFull.." G="..C.TeamGlaze.." W="..C.TeamWax.." lead",C.GlazeLead,"HugeFirst",C.HugeFirst,"AutoBuild",C.AutoBuild,"Teams",C.Teams,"FarmSpeed",C.FarmSpeed)
for i,t in ipairs(d.teams or {}) do local n={} for _,id in ipairs(t.pets or {}) do local p=by[tostring(id)] n[#n+1]=p and ((p.variant or "").." "..p.name) or "?" end print("  team",i,t.name,table.concat(n,", ")) end
print(" cur",S.TM.cur,"want",S.TM.want,"msg",S.TM.msg,"build",S.FU.buildMsg,"switches",S.TM.switches,"glazed",S.TM.glazed,"finished",S.TM.finished)
print(" gifts",(tostring(LP:GetAttribute("GuildPetGifts")):gsub("\n"," ; ")))
local q={} for k,v in pairs(T.shr.now) do q[#q+1]=k.."="..v end print(" counted",table.concat(q," "),"sig",T.shr.sig)
local a={} for k,v in pairs(LP:GetAttributes()) do if tostring(k):find("^Pet") then a[#a+1]=k.."="..tostring(v):sub(1,30) end end table.sort(a) print(" attr",table.concat(a," "))
