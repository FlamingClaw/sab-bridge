--id:1795713506273
--to:FlamedYou2
local LP = game:GetService("Players").LocalPlayer
local CH = LP.PlayerScripts:FindFirstChild("ClanHandler", true)
local n = 0
for _, s in ipairs(CH:GetChildren()) do
  if s:IsA("ModuleScript") and ({Make=1,Join=1,Info=1,Looking=1,Activity=1,HallWorld=1,HelpNote=1,WeekCard=1,Panel=1,Guild=1})[s.Name] then
    local ok, c = pcall(decompile, s)
    if ok and c then n = n + 1 B.post("n_" .. s.Name, tostring(c)) end
  end
end
local kids = {} for _, s in ipairs(CH:GetChildren()) do kids[#kids+1] = s.Name end
print("children:", table.concat(kids, ","), "posted", n)
local R = game:GetService("ReplicatedStorage").Remotes.ClanRequest
local ok, v = pcall(R.InvokeServer, R, "state")
for _, x in ipairs(v.data.tasks.list) do print(x.id, x.kind, x.text, x.desc, x.rarity, x.progress, x.goal) end
local H = game:GetService("HttpService")
local t = {} for k, val in pairs(v.data.tasks) do if k ~= "list" then t[#t+1] = k .. "=" .. tostring(val) end end print(table.concat(t, " "))
print("attrs", H:JSONEncode(LP:GetAttributes()):sub(1, 1500))
