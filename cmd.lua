--id:1798244103801
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,S,LP=G.SAB_TEAM,G.SAB,game.Players.LocalPlayer local Cn=T.clan
local l={} for k,v in pairs(Cn.left or {}) do l[#l+1]=k.."="..tostring(v) end
local eff,real=0,0 if T.freeStations then eff,real=T.freeStations() end
local r0=LP:GetAttribute("Rolls") or LP:GetAttribute("TotalRolls") task.wait(20) local r1=LP:GetAttribute("Rolls") or LP:GetAttribute("TotalRolls")
print(B.me,os.date("%H:%M:%S"),"v"..T.version,"quests left:",table.concat(l," "),"rareRar",tostring(Cn.rareRar),"| slots stored",T.qs.stored,"want",T.qs.want,"rank",T.qs.rank,"| stack",T.fill.inStack or "?",T.fill.best,"free",eff,real,"wax",LP:GetAttribute("WaxingCount"),"held",tostring(LP:GetAttribute("SquishyEquipped")),"| rolls/20s",tostring(r1 and r0 and r1-r0),"| run",tostring(S.S.running),"|",tostring(T.mode):sub(1,80))
