--id:1794966544062
local B = ...
local SAB = getgenv().SAB
local LP = game.Players.LocalPlayer
local ok, v = pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State", nil) end)
local st = v.state
print("entry sample:", B.ser(st.entries[1], 2))
local by = {}
for _, e in ipairs(st.entries) do
  local k = tostring(e.name or e.squishy or e.id) .. "|" .. tostring(e.glaze)
  by[k] = (by[k] or 0) + 1
end
for k, n in pairs(by) do print("  ", k, n) end
local other = {}
for k, x in pairs(st) do if k ~= "entries" then other[#other+1] = k .. "=" .. (type(x) == "table" and ("{" .. #x .. "}") or tostring(x)) end end
print("state keys:", table.concat(other, " "))
local list, d = SAB.TM.teams()
for _, t in ipairs(list) do
  local pets = {}
  for _, id in ipairs(t.pets or {}) do for _, p in ipairs(d.pets) do if tostring(p.id) == tostring(id) then pets[#pets+1] = p end end end
  local s, soc = SAB.FU.stats(pets)
  local a = {}
  for k, x in pairs(s) do a[#a+1] = k .. "=" .. string.format("%.3g", x) end
  for k, x in pairs(soc) do a[#a+1] = k .. "=" .. string.format("%.3g", x) end
  local nm = {}
  for _, p in ipairs(pets) do nm[#nm+1] = (p.variant ~= "" and p.variant .. " " or "") .. p.name end
  print("team", t.name, "|", table.concat(nm, ", "), "|", table.concat(a, " "))
end
print("stations:", LP:GetAttribute("WaxStations"), "income attr:", LP:GetAttribute("PetIncome"), LP:GetAttribute("PetGlaze"), LP:GetAttribute("PetGlazeUp"))
local at = {} for k, x in pairs(LP:GetAttributes()) do if tostring(k):find("Pet") then at[#at+1] = k .. "=" .. tostring(x) end end
print("player pet attrs:", table.concat(at, " "))
