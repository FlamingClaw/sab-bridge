--id:1795410536238
local SAB = getgenv().SAB
local CFG = SAB.CFG
local busy = 0
for _, st in ipairs(SAB.S.plot.WaxStations:GetChildren()) do if st:GetAttribute("HasSquishy") then busy = busy + 1 end end
print("stations busy", busy, "of", #SAB.S.plot.WaxStations:GetChildren())
local ok, state = pcall(function() return game:GetService("ReplicatedStorage").Remotes.EditStack:InvokeServer("State") end)
local by = {}
for _, e in ipairs(ok and state.entries or {}) do local n = e.name or e.Name or e.squishy or "?" by[n] = (by[n] or 0) + 1 end
local L = {} for k, v in pairs(by) do L[#L + 1] = k .. "=" .. v end table.sort(L)
print("stack", ok and #(state.entries or {}) or "?", "/", ok and state.capacity, ":", table.concat(L, " "))
print("Best", CFG.Best, "AutoIndex", CFG.AutoIndex, "BestCrate", CFG.BestCrate)
local t = {} for k in pairs(CFG.Targets) do t[#t + 1] = k end table.sort(t)
print("ticked:", table.concat(t, " "))
print("PX.wishWhy:") for k, v in pairs(SAB.PX.wishWhy or {}) do print("  ", k, v) end
for _, n in ipairs({ "Kangaroo", "Goat", "BobaAxolotl", "Capybara" }) do print(n, SAB.FU.wantMore(n, "", SAB.PX.data()), SAB.FU.status(n, SAB.PX.data())) end
