--id:1797558700000
--to:trashgame6o9
local E=game:GetService("ReplicatedStorage").Remotes.EditStack
local function rd() local o,r=pcall(E.InvokeServer,E,"State",nil) return o and r and r.state end
local s=rd()
print(B.me,"start",s and #s.entries)
table.insert(s.entries,{name="ZZTEST",glaze="",limited=false,perSecond=1,refund=1})
pcall(E.InvokeServer,E,"Set",s)
local a=rd()
print(B.me,"afterSet",a and #a.entries,"last",a and a.entries[#a.entries].name)