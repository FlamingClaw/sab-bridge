--id:1795713316501
--to:FlamedYou2
local LP = game:GetService("Players").LocalPlayer
local n = 0
for _, root in ipairs({ LP.PlayerScripts, LP.PlayerGui, game:GetService("ReplicatedStorage") }) do
  for _, s in ipairs(root:GetDescendants()) do
    if (s:IsA("LocalScript") or s:IsA("ModuleScript")) and (s.Name:find("Clan") or s.Name:find("Guild")) then
      local ok, c = pcall(decompile, s)
      if ok and c then n = n + 1 B.post("src_" .. s.Name .. "_" .. n, s:GetFullName() .. "\n" .. tostring(c)) end
    end
  end
end
local R = game:GetService("ReplicatedStorage").Remotes.ClanRequest
local ok, v = pcall(R.InvokeServer, R, "state")
local top = {} for k in pairs(v or {}) do top[#top+1] = k end
print("top keys", table.concat(top, ","))
local d = v.data
local H = game:GetService("HttpService")
local function enc(x) local o, r = pcall(H.JSONEncode, H, x) return o and r or tostring(x) end
for _, k in ipairs({ "goal", "weekly", "week", "bank", "bar", "help", "points", "stats", "req", "clan", "shop", "votes", "board", "hall", "lastWeek", "helpedOnce", "note" }) do
  print(k, enc(d[k]):sub(1, 900))
end
print("scripts posted", n)
