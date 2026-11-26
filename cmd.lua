--id:1795723781628
--to:FlamedYou2
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local SI = require(RS.Modules.SquishyInfo)
local C, IX = SAB.CFG, SAB.IX
-- stack
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local st = ok and v and v.state or {}
local cnt, byName, lo, hi = 0, {}, nil, nil
for _, e in ipairs(st.entries or {}) do
  cnt = cnt + 1
  local k = tostring(e.name) .. ((e.glaze and e.glaze ~= "") and ("(" .. e.glaze .. ")") or "")
  byName[k] = (byName[k] or 0) + 1
end
local list = {} for k, c in pairs(byName) do local r = SI[k:gsub("%(.*", "")] list[#list+1] = { k = k, c = c, r = r and r.rarity or "?", inc = r and r.income or 0 } end
table.sort(list, function(a, b) return (tonumber(a.inc) or 0) > (tonumber(b.inc) or 0) end)
local parts = {} for _, x in ipairs(list) do parts[#parts+1] = x.c .. "x " .. x.k .. " [" .. x.r .. "]" end
local stKeys = {} for k in pairs(st) do stKeys[#stKeys+1] = k end
print("STACK", cnt .. "/" .. tostring(st.capacity), "keys:", table.concat(stKeys, ","))
print("  ", table.concat(parts, ", "))
-- stations
local plot = SAB.S.plot
local ws = plot and plot:FindFirstChild("WaxStations")
local wax = {}
for _, s in ipairs(ws and ws:GetChildren() or {}) do
  if s:GetAttribute("HasSquishy") then
    local n = s:GetAttribute("PourName") or s:GetAttribute("SquishyName") or s:GetAttribute("Squishy") or "?"
    wax[tostring(n)] = (wax[tostring(n)] or 0) + 1
  end
end
local wl = {} for n, c in pairs(wax) do wl[#wl+1] = c .. "x " .. n .. " [" .. tostring(SI[n] and SI[n].rarity) .. "]" end table.sort(wl)
print("WAXING", table.concat(wl, ", "))
-- a station's attributes, to know the name key
for _, s in ipairs(ws and ws:GetChildren() or {}) do if s:GetAttribute("HasSquishy") then local a = {} for k, val in pairs(s:GetAttributes()) do a[#a+1] = k .. "=" .. tostring(val):sub(1, 20) end print("station attrs", table.concat(a, " ")) break end end
-- money
local mv = LP:FindFirstChild("MoneyValue")
print("CASH", mv and mv.Value, "| income attrs:", tostring(LP:GetAttribute("Income")), tostring(LP:GetAttribute("MoneyPerSecond")), tostring(LP:GetAttribute("BoardValueMoney")))
local at = {} for k, val in pairs(LP:GetAttributes()) do if type(val) ~= "string" or #val < 40 then at[#at+1] = k .. "=" .. tostring(val) end end table.sort(at)
print("ATTRS", table.concat(at, " "):sub(1, 1500))
-- config / index
local tg = {} for k in pairs(C.Targets) do tg[#tg+1] = k end table.sort(tg)
print("CFG AutoIndex", C.AutoIndex, "Best", C.Best, "BestCrate", C.BestCrate, "NoWax", C.NoWax, "Targets:", table.concat(tg, ","))
print("IX msg", IX.msg, "| need", IX.nNeed, "| stackMin", IX.stackMin, "| stackFull", tostring(IX.stackFull))
local nd = {} for k in pairs(IX.need or {}) do nd[#nd+1] = k end table.sort(nd)
print("IX need:", table.concat(nd, ","))
print("TEAM mode", T.mode, "| upmax", tostring(T.up.max), "| up msg", T.up.msg, "| status", SAB.S.reason)
local n = #T.log for i = math.max(1, n - 10), n do print("  log", T.log[i]) end
