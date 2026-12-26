--id:1798279529946
--to:o_oFlame3
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local RS=game:GetService("ReplicatedStorage")
local fire=workspace:FindFirstChild("NightSeats")~=nil local _,real=T.freeStations() local h=LP.Character:FindFirstChildOfClass("Humanoid")
print(os.date("%H:%M:%S"),"fire",tostring(fire),"seat",tostring(h.Sit),"pad",tostring(T.padName()),"wanted",tostring(T.rollWanted()),"free",real,"glazeSoon",tostring(S.TM.glazeSoon and S.TM.glazeSoon()),"held",tostring(LP:GetAttribute("SquishyEquipped")),"boost",tostring(LP:GetAttribute("CampfireBoost")))
if fire and h.Sit and T.rollWanted() and real>0 then S.CF.sitAt=nil pcall(function() RS.Remotes.LeaveSeat:FireServer() end) h.Sit=false h.Jump=true print("stood up") end
local lk local t0=os.clock() while os.clock()-t0<45 do local k=("seat=%s pad=%s held=%s wax=%s busy=%s boost=%s lost=%s"):format(tostring(h.Sit),tostring(T.padName()),tostring(LP:GetAttribute("SquishyEquipped")),tostring(LP:GetAttribute("WaxingCount")),tostring(S.S.busy and S.S.busyText),tostring(LP:GetAttribute("CampfireBoost")),tostring(S.CF.lost)) if k~=lk then print(("%.1f"):format(os.clock()-t0),k) lk=k end task.wait(0.2) end
