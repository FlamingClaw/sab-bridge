--id:1798325887510
--to:o_oFlame3
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer print(B.me,"wrapped",tostring(LP:GetAttribute("GiftsWrapped")),"ready",tostring(LP:GetAttribute("WrapReady")),"claimed",tostring(LP:GetAttribute("WrapClaimed")),"inshop",tostring(LP:GetAttribute("InWorkshop")),"run",tostring(getgenv().SAB.S.running),T.mode,"live",T.dw.live) for i=1,4 do print("  ",tostring(T.log[i])) end for i=0,3 do print("   L",tostring(T.log[#T.log-i])) end
