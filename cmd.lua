--id:1797560300000
--to:trashgame6o9
local RS=game:GetService("ReplicatedStorage")
local c=RS:FindFirstChild("CmdrClient")
print(B.me,"cmdr",c~=nil)
if c then
local cs=c:FindFirstChild("Commands")
local t={}
if cs then for _,x in ipairs(cs:GetChildren()) do t[