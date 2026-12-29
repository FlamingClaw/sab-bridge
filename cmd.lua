--id:1798563350756
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,S=getgenv().SAB_TEAM,getgenv().SAB
local mem=0 pcall(function() mem=game:GetService("Stats"):GetTotalMemoryUsageMb() end)
local e=0 for _,l in ipairs(T.log) do if tostring(l):lower():find("error") then e=e+1 end end
print(B.me,"v"..tostring(T.version),"run",tostring(S.S.running),"srv",T.serverKind(),"job",game.JobId:sub(1,8),"mem",math.floor(mem),"miss",T.fz.miss,"errs",e,"mode",tostring(T.mode):sub(1,60),"robuxblocked",tostring(S.NR and S.NR.blocked))
