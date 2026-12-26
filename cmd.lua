--id:1798279398170
--to:o_oFlame3
-- main during this campfire, read only, up to 04:09
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local lk local t0=os.time()
while os.time()-t0<100 do local h=LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") local k=("fire=%s seat=%s pad=%s held=%s wax=%s busy=%s"):format(tostring(workspace:FindFirstChild("NightSeats")~=nil),tostring(h and h.Sit),tostring(T.padName()),tostring(LP:GetAttribute("SquishyEquipped")),tostring(LP:GetAttribute("WaxingCount")),tostring(S.S.busy and S.S.busyText)) if k~=lk then print(os.date("%H:%M:%S"),k) lk=k end task.wait(0.5) end
