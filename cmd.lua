--id:1797558610000
--to:trashgame6o9
local R=game:GetService("ReplicatedStorage").Remotes
local E=R.EditStack
local function rd() local ok,r=pcall(E.InvokeServer,E,"State",nil) return ok and r and r.state end
local s0=rd()
print(B.me,"ok",s0~=nil,"n",s0 and #s0.entries or -1)
local function t(l,...) local ok,r=pcall(E.InvokeServer,E,...) print(B.me,l,ok,type(r),tostring(r):sub(1,60)) end
t("noargs")
t("StateOnly","State")
t("Edit",s0)
t("Set",s0)
t("bare",s0)
local s1=rd()
print(B.me,"after",s1 and #s1.entries or -1,s1 and #s1.stored or -1)