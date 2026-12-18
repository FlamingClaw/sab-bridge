--id:1797560100000
--to:trashgame6o9
local R=game:GetService("ReplicatedStorage").Remotes
local ns={"DiceAction","WrappingAction","PresentAction","ChristmasAction","HalloweenAction","ThanksgivingAction","AdventAction"}
for _,n in ipairs(ns) do local r=R:FindFirstChild(n)
local ok,res=pcall(r.InvokeServer,r,"State",nil)
print(B.me,n,ok,B.ser(res,3,25)) end
print(B.me,"done")