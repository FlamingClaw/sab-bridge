--id:1797555100000
--to:trashgame6o9
local G, LP = getgenv(), game:GetService("Players").LocalPlayer
local R = game:GetService("ReplicatedStorage").Remotes
local watch = {PetRequest = true, EditStack = true, AddSquishyToStack = true, UpdateSquishyStack = true, ThrowSquishy = true, SaveSetting = true, BuyStackSlots = true}
local old
old = hookmetamethod(game, "__namecall", function(self, ...)
  local m = getnamecallmethod()
  if (m == "FireServer" or m == "InvokeServer") and typeof(self) == "Instance" and watch[self.Name] then
    local a = table.pack(...)
    local t = {}
    for i = 1, a.n do t[i] = B.ser(a[i], 4, 40) end
    print(B.me, "HOOK", m, self.Name, "|", table.concat(t, " , "))
  end
  return old(self, ...)
end)
print(B.me, "armed - do BOTH: (1) rename a team in the UI, (2) drag a butter to another slot")
task.wait(60)
print(B.me, "done")
