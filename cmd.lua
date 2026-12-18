--id:1797559500000
--to:trashgame6o9
local R=game:GetService("ReplicatedStorage").Remotes
local ok,r=pcall(R.PetRequest.InvokeServer,R.PetRequest,"wish","\255")
print(B.me,"wish",ok,B.ser(r,4,20))
local w={UpdateSquishyStack=1,AddSquishyToStack=1,ThrowSquishy=1,EditStack=1,FinishSquishy=1}
local old
old=hookmetamethod(game,"__namecall",function(self,...) local m=getnamecallmethod() if m=="FireServer" and typeof(self)=="Instance" and w[self.Name] then local a=table.pack(...) local t={} for i=1,a.n do t[i]=B.ser(a[i],4,30) end print(B.me,"HOOK",self.Name,table.concat(t," , ")) end return old(self,...) end)
print(B.me,"drag a butter now")
task.wait(45)
print(B.me,"done")