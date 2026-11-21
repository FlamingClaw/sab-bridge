--id:1795255414106
local B = ...
local r = game.ReplicatedStorage.Remotes.EditStack
local ok, v = pcall(function() return r:InvokeServer("State", nil) end)
print(ok, type(v))
if ok and type(v) == "table" then
  local st = v.state
  local ks = {} for k, x in pairs(st) do ks[#ks + 1] = k .. ":" .. type(x) end print("state keys", table.concat(ks, " "))
  local e = st.entries or {}
  print("entries", #e, "first:", B.ser(e[1], 3))
  local cnt = {} for _, x in ipairs(e) do local n = tostring(x.name or x.butter or x.squishy or "?") .. (x.glaze and x.glaze ~= "" and ("+" .. x.glaze) or "") cnt[n] = (cnt[n] or 0) + 1 end
  for n, c in pairs(cnt) do print(" ", n, c) end
end
