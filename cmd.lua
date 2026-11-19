--id:1795072816099
local B = ...
local LP = game.Players.LocalPlayer
local R = game.ReplicatedStorage.Remotes
for _, r in ipairs(R:GetChildren()) do
  if r.Name:match("Action$") and r:IsA("RemoteFunction") then
    local ok, st = pcall(function() return r:InvokeServer("state") end)
    print("== " .. r.Name, ok)
    if ok and type(st) == "table" then
      local keys = {} for k, v in pairs(st) do if k ~= "quests" then keys[#keys+1] = k .. "=" .. (type(v) == "table" and "{..}" or tostring(v)) end end
      print("  " .. table.concat(keys, " "))
      for i, q in ipairs(st.quests or {}) do local t = {} for k, v in pairs(q) do t[#t+1] = k .. "=" .. tostring(v) end print("  quest " .. i .. ": " .. table.concat(t, " | ")) end
    end
  end
end
local ok, cs = pcall(function() return require(LP.PlayerScripts.LocalScript.ClanHandler.Data).state end)
local tk = ok and cs and cs.tasks
if tk then
  local keys = {} for k, v in pairs(tk) do if k ~= "list" then keys[#keys+1] = k .. "=" .. tostring(v) end end
  print("== guild tasks: " .. table.concat(keys, " "))
  for i, q in ipairs(tk.list or {}) do local t = {} for k, v in pairs(q) do t[#t+1] = k .. "=" .. tostring(v) end print("  task " .. i .. ": " .. table.concat(t, " | ")) end
end
local cc = require(game.ReplicatedStorage.Modules.ClanConfig)
print("ClanConfig keys:") for k, v in pairs(cc) do if type(v) == "table" then print("  ", k) end end
print(B.ser(cc.tasks or cc.quests, 4):sub(1, 5000))
