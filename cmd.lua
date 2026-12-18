--id:1797554700000
--to:trashgame6o9
local G, LP = getgenv(), game:GetService("Players").LocalPlayer
local R = game:GetService("ReplicatedStorage").Remotes
local P = game:GetService("Players")
local function t1() local d = LP:GetAttribute("PetsData") local t = type(d) == "table" and d.teams return t and t[1] and t[1].name end
print(B.me, "team1 before:", tostring(t1()))
local ok1 = pcall(R.PetRequest.InvokeServer, R.PetRequest, "teamRename", {index = 1, name = workspace})
print(B.me, "rename Instance:", ok1, "->", tostring(t1()))
local ok2 = pcall(R.PetRequest.InvokeServer, R.PetRequest, "teamRename", {index = 1, name = "\255"})
print(B.me, "rename 255:", ok2, "->", tostring(t1()), "| len", tostring(t1() and #tostring(t1()) or -1))
print(B.me, "settings before:", type(LP:GetAttribute("SavedSettings")) == "table" and B.ser(LP:GetAttribute("SavedSettings"), 2, 30) or "nil")
pcall(R.SaveSetting.FireServer, R.SaveSetting, {SABTable = true})
task.wait(0.4)
print(B.me, "after table:", B.ser(LP:GetAttribute("SavedSettings"), 2, 30))
pcall(R.SaveSetting.FireServer, R.SaveSetting, "SABKV", 2)
task.wait(0.4)
print(B.me, "after kv:", B.ser(LP:GetAttribute("SavedSettings"), 2, 30))
local tgt = P:FindFirstChild("FlamedYou2")
local mh = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
local th = tgt and tgt.Character and tgt.Character:FindFirstChild("HumanoidRootPart")
print(B.me, "dist:", tostring(mh and th and (mh.Position - th.Position).Magnitude or "n/a"))
local old
old = hookmetamethod(game, "__namecall", function(self, ...)
  local m = getnamecallmethod()
  if m == "FireServer" and typeof(self) == "Instance" and self.Name == "SaveSetting" then
    local a = table.pack(...)
    local t = {}
    for i = 1, a.n do t[i] = B.ser(a[i], 3, 10) end
    print(B.me, "HOOK SaveSetting |", table.concat(t, " , "))
  end
  return old(self, ...)
end)
print(B.me, "hook armed - toggle Music in the game settings now")
task.wait(45)
print(B.me, "done")
