--id:1798243328614
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,S,LP=G.SAB_TEAM,G.SAB,game.Players.LocalPlayer
if not T then print(B.me,"no team yet") return end
print(B.me,os.date("%H:%M:%S"),"v"..T.version,"srv",T.serverKind(),"run",tostring(S.S.running),"up",math.floor(workspace.DistributedGameTime/60).."m","wax",LP:GetAttribute("WaxingCount"),"/",LP:GetAttribute("WaxStations"),"stack",T.fill.best.."/"..T.fill.cap,"held",tostring(LP:GetAttribute("SquishyEquipped")),"pulls",T.dp.pulls,"fps",tostring(S.PF.fps),"mem",math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),"$/s",("%.3g"):format(LP:GetAttribute("IncomePerSecond") or 0),"off",tostring(T.off.on),"|",tostring(T.mode):sub(1,90))
for _,l in ipairs(T.log) do if l:lower():find("error") then print("   ERR",l:sub(1,150)) end end
