--id:1795072157133
local B = ...
local ok, st = pcall(function() return game.ReplicatedStorage.Remotes.GetStats:InvokeServer() end)
for _, g in ipairs(st.groups) do
  print("== " .. g.title .. " total " .. tostring(g.total) .. " (" .. tostring(g.sub) .. ")")
  for _, s in ipairs(g.sources or {}) do
    local t = {} for k, v in pairs(s) do t[#t+1] = k .. "=" .. tostring(v) end
    print("   " .. table.concat(t, " | "))
  end
end
print("team now", getgenv().SAB.TM.current())
