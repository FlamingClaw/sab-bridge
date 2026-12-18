--id:1797560600000
--to:trashgame6o9
local c=game:GetService("ReplicatedStorage"):FindFirstChild("CmdrClient")
print(B.me,"cmdr",c~=nil)
if c then
local cs=c:FindFirstChild("Commands")
local t={}
if cs then for _,x in ipairs(cs:GetChildren()) do table.insert(t,x.Name) end end
print(B.me,"cmds",table.concat(t,",")) end