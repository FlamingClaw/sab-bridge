--id:1797103693056
--to:all
local SAB = getgenv().SAB local LP = game.Players.LocalPlayer local RS = game:GetService("ReplicatedStorage")
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local st = ok and type(v) == "table" and v.state or {}
local cc = {} for _, e in ipairs(st.entries or {}) do local n = tostring(e.name) if n:find("Mooncake") or n:find("FruitPop") or n:find("Guava") or n:find("PannaCotta") or n:find("Kiwi") then cc[n] = (cc[n] or 0) + 1 end end
local P = SAB.S.plot local w = {}
for _, s in ipairs(P.WaxStations:GetChildren()) do for _, d in ipairs(s:GetDescendants()) do if d:IsA("Model") and (d.Name:find("Mooncake") or d.Name:find("FruitPop") or d.Name:find("Guava") or d.Name:find("PannaCotta") or d.Name:find("Kiwi")) then w[d.Name] = (w[d.Name] or 0) + 1 break end end end
local a, b = {}, {} for k, n in pairs(cc) do a[#a+1] = k:gsub("Butter", "") .. "=" .. n end for k, n in pairs(w) do b[#b+1] = k:gsub("Butter", "") .. "=" .. n end
print(B.me, "grabbed", SAB.SH.got, ("inc %.3g"):format(LP:GetAttribute("IncomePerSecond") or 0), "| CatCafe stack:", table.concat(a, ","), "| waxing:", table.concat(b, ","))
