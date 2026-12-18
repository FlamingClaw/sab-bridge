--id:1797559400000
--to:trashgame6o9
local E=game:GetService("ReplicatedStorage").Remotes.EditStack
local function rd() local o,r=pcall(E.InvokeServer,E,"State",nil) return o and r and r.state end
local acts={"Edit","Save","Write","Apply","Update","Commit","Push","Set"}
for _,a in ipairs(acts) do
local s=rd()
table.insert(s.entries,{name="Z"..a,glaze="",limited=false,perSecond=1,refund=1})
pcall(E.InvokeServer,E,a,s)
local x=rd()
print(B.me,a,x and #x.entries) end
local s=rd()
table.insert(s.entries,{name="Zbare",glaze="",limited=false,perSecond=1,refund=1})
pcall(E.InvokeServer,E,s)
local y=rd()
print(B.me,"bare",y and #y.entries)