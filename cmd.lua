--id:1798286558142
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local e,r=T.freeStations() local c,r0=0,0 local cn=game:GetService("ReplicatedStorage").Remotes.SquishyRollAnimation.OnClientEvent:Connect(function() c=c+1 end) local t=os.clock() local stop,pads=0,{} while os.clock()-t<60 do task.wait(0.25) end cn:Disconnect()
local e2,r2=T.freeStations() print(B.me,os.date("%H:%M:%S"),"v"..T.version,"max",tostring(T.dm.on),os.date("%H:%M",T.dm.till),"live",T.dw.live,"free",r2,"placed",T.dw.placed,"helps",T.dw.helped,"rolls/min",c,"held",tostring(LP:GetAttribute("SquishyEquipped")),"pad",tostring(T.padName()),"team",tostring(S.TM.cur),"seat",tostring(LP.Character.Humanoid.Sit),"wax",LP:GetAttribute("WaxingCount"),tostring(T.dw.err),"|",T.mode:sub(1,90))
for i=math.max(1,#T.log-5),#T.log do print("    ",tostring(T.log[i]):sub(1,140)) end
