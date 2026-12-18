--id:1797560320000
--to:trashgame6o9
local RS=game:GetService("ReplicatedStorage")
local c=RS:FindFirstChild("CmdrClient")
print(B.me,"cmdr",c~=nil)
if c then
local cs=c:FindFirstChild("Commands")
local t={}
if cs then for _,x in ipairs(cs:GetChildren()) do table.insert(t,x.Name) end end
print(B.me,"cmds",table.concat(t,","))
local ok,r=pcall(c.CmdrFunction.InvokeServer,c.CmdrFunction,"help")
print(B.me,"help",ok,B.ser(r,3,20)) end