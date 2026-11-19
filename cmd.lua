--id:1795067042293
local B = ...
local LP = game.Players.LocalPlayer
local SAB = getgenv().SAB
local ls = LP:FindFirstChild("leaderstats")
for _, v in ipairs(ls and ls:GetChildren() or {}) do print("leaderstat", v.Name, v.Value) end
local at = {}
for k, v in pairs(LP:GetAttributes()) do
  local kl = tostring(k):lower()
  if kl:find("money") or kl:find("earn") or kl:find("income") or kl:find("cash") or kl:find("total") or kl:find("mult") or kl:find("rebirth") or kl:find("tier") or kl:find("boost") then at[#at+1] = k .. "=" .. tostring(v) end
end
table.sort(at) print(table.concat(at, "\n"))
print("PX.money", SAB and SAB.PX.money())
local ok, v = pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State", nil) end)
if ok and v and v.state then
  local st = v.state
  local g = {}
  for _, e in ipairs(st.entries or {}) do local k = tostring(e.glaze) g[k] = (g[k] or 0) + 1 end
  local gs = {} for k, n in pairs(g) do gs[#gs+1] = k .. "=" .. n end
  print("stack", #(st.entries or {}), "glazes", table.concat(gs, " "), "perSecond", st.incomePerSecond or st.perSecond, "entry1", st.entries[1] and st.entries[1].perSecond)
end
print("team", SAB and SAB.TM.current(), "PetIncomeMult", LP:GetAttribute("PetIncomeMult"))
