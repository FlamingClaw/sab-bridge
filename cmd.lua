--id:1798521315422
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local S,T=getgenv().SAB,getgenv().SAB_TEAM local LP=game.Players.LocalPlayer
if T.role=="main" then local n={} for _,p in ipairs(game.Players:GetPlayers()) do n[#n+1]=p.Name end print("in server",table.concat(n,", ")) local r=T.reopenRead("trashgame6o9") print(tostring(isfile("SAB/team/trashgame6o9.txt") and readfile("SAB/team/trashgame6o9.txt"):match("t=(%d+)")),os.time()) end
local o={} for i=1,10 do local d=S.PX.data() or {} local set={} for _,id in ipairs(d.equipped or {}) do set[tostring(id)]=true end local e,pb=0,0 for _,p in ipairs(d.pets or {}) do if p.equipped or set[tostring(p.id)] then if p.name=="Elephant" then e=e+1 end if p.name=="PolarBear" then pb=pb+1 end end end
 o[#o+1]=os.date("%S").."s E"..e.." P"..pb.." shared "..string.format("%.2f",LP:GetAttribute("PetSocialWax") or 0) task.wait(4) end print(B.me,table.concat(o," | "))
print("  gifts",(tostring(LP:GetAttribute("GuildPetGifts")):gsub("\n"," ; ")))
