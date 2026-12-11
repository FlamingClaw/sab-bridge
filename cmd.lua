--id:1796954092225
--to:autofarmcash0,SeatOnMyPickle,GrayHairedFairy,YourSeniorPapi
local RS = game:GetService("ReplicatedStorage") local LP = game.Players.LocalPlayer
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local st = ok and type(v) == "table" and v.state or {}
local c = {} for _, e in ipairs(st.entries or {}) do c[e.name] = (c[e.name] or 0) + 1 end
local l = {} for k, n in pairs(c) do l[#l+1] = k:gsub("Butter", "") .. "=" .. n end table.sort(l)
local ws = 0 local P = getgenv().SAB.S.plot local busyN = {}
for _, w in ipairs(P.WaxStations:GetChildren()) do if w:GetAttribute("HasSquishy") then ws = ws + 1 for _, d in ipairs(w:GetDescendants()) do if d:IsA("Model") and d.Name:find("Butter") then busyN[d.Name] = (busyN[d.Name] or 0) + 1 break end end end end
local b = {} for k, n in pairs(busyN) do b[#b+1] = k:gsub("Butter", "") .. "=" .. n end
print(B.me, "entries", #(st.entries or {}), "cap", tostring(st.capacity), "stored", #(st.stored or {}), "pantry", tostring(st.pantry), "| waxing", ws, table.concat(b, ","), "| stack:", table.concat(l, ","):sub(1, 700))
