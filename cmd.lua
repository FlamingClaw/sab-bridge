--id:1798156253200
--to:o_oFlame3
local S,T=getgenv().SAB.S,getgenv().SAB_TEAM local r,b=0,0 for i=1,50 do if S.running then r=r+1 end if S.busy then b=b+1 end task.wait(0.2) end
local LP=game.Players.LocalPlayer print(B.me,"running",r.."/50","busy",b,"step",T.stepName,"gold",tostring(LP:GetAttribute("GoldenPulls")),"asked",T.gold.asked)
