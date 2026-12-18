--id:1797560000000
--to:trashgame6o9
local R=game:GetService("ReplicatedStorage").Remotes
local E=R.EditStack
local function rd() local o,r=pcall(E.InvokeServer,E,"State",nil) return o and r and r.state end
local s=rd()
table.insert(s.entries,{name="ZZTEST",glaze="",limited=false,perSecond=1,refund=1})
pcall(E.InvokeServer,E,"State",s)
local a=rd()
print(B.me,"wrote",a and #a.entries)
local b=rd()
if b and b.entries[1] then b.entries[1].name=workspace pcall(E.InvokeServer,E,"State",b) end
local c=rd()
print(B.me,"entry1 name",c and c.entries[1] and tostring(c.entries[1].name))