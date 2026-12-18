--id:1797558600000
--to:trashgame6o9
local R=game:GetService("ReplicatedStorage").Remotes
local E=R.EditStack
local function rd() local ok,r=pcall(E.InvokeServer,E,"State",nil) return ok and r and r.state end
local s0=rd()
print(B.me,"state ok",s0~=nil,"entries",s0 and 