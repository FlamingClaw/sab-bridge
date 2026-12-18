--id:1797559900000
--to:trashgame6o9
local R=game:GetService("ReplicatedStorage").Remotes
local ns={"DiceAction","FairyAction","WrappingAction","PresentAction","ChristmasAction","HalloweenAction","ThanksgivingAction","AdventAction","ElfJobsAction","SocialFunction","UpdateSquishyStack","AddSquishyToStack"}
for _,n in ipairs(ns) do
local r=R:FindFirstChild(n)
if r then local ok,res=pcall(function() if r:IsA("RemoteFunction") then return r:InvokeServer("State",workspace) else r:FireServer("State",workspace) return "fired" end end)
print(B.me,n,ok,tostring(res):sub(1,70)) end end
print(B.me,"done")