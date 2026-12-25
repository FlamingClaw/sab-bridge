--id:1798157262455
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local T,SAB,LP=G.SAB_TEAM,G.SAB,game.Players.LocalPlayer
if B.me=="o_oFlame3" then -- a Limited in hand first: up to 30 s for the farm to put it away
  local t0=os.clock() while os.clock()-t0<30 do local h=LP:GetAttribute("SquishyEquipped") if not h or h=="" then break end task.wait(0.5) end
end
T.userStop=function() return SAB.S.running==false end -- memory only: START in the window (or a rejoin) goes on
SAB.S.running=false
task.wait(3)
if SAB.S.running then SAB.S.running=false task.wait(1) end
print(B.me,os.date("%H:%M:%S"),"PAUSED running",tostring(SAB.S.running),"autostart",tostring(SAB.CFG.AutoStart),"held",tostring(LP:GetAttribute("SquishyEquipped")),"adv",T.adv.msg,"fire",tostring(workspace:FindFirstChild("NightSeats")~=nil),"mode",tostring(T.mode):sub(1,60))
