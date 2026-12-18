--id:1797554500000
--to:trashgame6o9
local G, LP = getgenv(), game:GetService("Players").LocalPlayer
local R = game:GetService("ReplicatedStorage").Remotes
local names = {}
for _, p in ipairs(game:GetService("Players"):GetPlayers()) do names[#names + 1] = p.Name .. "(" .. p.UserId .. ")" end
print(B.me, "in server:", #names, table.concat(names, " "))
local ok, st = pcall(R.EditStack.InvokeServer, R.EditStack, "State", nil)
local s = (ok and st and st.state) or {}
print(B.me, "cap", tostring(s.capacity), "| pantrySize", tostring(s.pantry and s.pantry.size))
print(B.me, "entry1", B.ser(s.entries and s.entries[1], 4, 30))
print(B.me, "pantry", B.ser(s.pantry, 4, 20))
print(B.me, "stored1", B.ser(s.stored and s.stored[1], 4, 30))
local attrs = {}
for k, v in pairs(LP:GetAttributes()) do attrs[#attrs + 1] = k .. "=" .. tostring(v) end
table.sort(attrs)
print(B.me, "myattrs", table.concat(attrs, " "))
local old
old = hookmetamethod(game, "__namecall", function(self, ...)
  local m = getnamecallmethod()
  if (m == "FireServer" or m == "InvokeServer") and typeof(self) == "Instance" then
    local nm = self.Name
    if nm == "GiveSquishy" or nm == "SaveSetting" or nm == "PromptGift" or nm == "GiftTariff" or nm == "GiftReceived" then
      local a = table.pack(...)
      local t = {}
      for i = 1, a.n do t[i] = B.ser(a[i], 3, 10) end
      print(B.me, "HOOK", m, nm, "|", table.concat(t, " , "))
    end
  end
  return old(self, ...)
end)
print(B.me, "hooks armed - gift one butter manually now")
task.wait(70)
print(B.me, "hooks done")
