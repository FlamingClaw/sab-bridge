--id:1798115829375
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local SAB,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local d=SAB.PX.data() local by={} for _,p in ipairs(d.pets or {}) do by[tostring(p.id)]=p end
local w={} for _,id in ipairs(d.equipped or {}) do local p=by[tostring(id)] w[#w+1]=p and ((p.variant or "").." "..p.name) or "?" end
local tm={} for _,t in ipairs(d.teams or {}) do local l={} for _,id in ipairs(t.pets or {}) do local p=by[tostring(id)] l[#l+1]=p and (((p.variant or ""):sub(1,1))..p.name) or "?" end tm[#tm+1]=t.name.."["..table.concat(l,"+").."]" end
local s0=SAB.TM.switches
local ps=game:GetService("Stats") task.wait(20)
local a={} for k,v in pairs(LP:GetAttributes()) do if k:find("Social") then a[#a+1]=k.."="..tostring(v) end end
print(B.me,"wears",table.concat(w,", "),"| sw20s",SAB.TM.switches-s0,"| cur",SAB.TM.cur,"| lastBuild",math.floor((tick()-(SAB.FU.lastBuild or 0))),"| pets",#d.pets,"|",table.concat(a," "),"|",table.concat(tm," "),"| lua",math.floor(gcinfo()/1024).."MB","tot",math.floor(ps:GetTotalMemoryUsageMb()),"recv",math.floor(ps.DataReceiveKbps),"inst",ps.InstanceCount)
