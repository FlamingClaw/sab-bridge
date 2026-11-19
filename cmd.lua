--id:1795072771126
local B = ...
local LP = game.Players.LocalPlayer
local hits = {}
local function scan(root)
  for _, x in ipairs(root:GetDescendants()) do
    local n = x.Name:lower()
    if (x:IsA("ModuleScript") or x:IsA("RemoteEvent") or x:IsA("RemoteFunction") or x:IsA("LocalScript")) and (n:find("quest") or n:find("pass") or n:find("season") or n:find("task") or n:find("mission") or n:find("lever") or n:find("pull") or n:find("bp")) then
      hits[#hits+1] = x:GetFullName() .. " [" .. x.ClassName .. "]"
    end
  end
end
scan(game.ReplicatedStorage) scan(LP.PlayerScripts)
print(table.concat(hits, "\n"))
local at = {} for k, v in pairs(LP:GetAttributes()) do local kl = k:lower() if kl:find("quest") or kl:find("pass") or kl:find("season") or kl:find("task") or kl:find("pull") or kl:find("lever") then at[#at+1] = k .. "=" .. tostring(v):sub(1, 300) end end
print("attrs:\n" .. table.concat(at, "\n"))
local g = {}
for _, x in ipairs(LP.PlayerGui:GetDescendants()) do local n = x.Name:lower() if (x:IsA("Frame") or x:IsA("ScreenGui")) and (n:find("quest") or n:find("season") or n:find("pass")) and #g < 30 then g[#g+1] = x:GetFullName() end end
print("gui:\n" .. table.concat(g, "\n"))
