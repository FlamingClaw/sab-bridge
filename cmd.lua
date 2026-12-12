--id:1797114209305
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage") local HS = game:GetService("HttpService") local LP = game.Players.LocalPlayer
local function j(v) local ok, s = pcall(HS.JSONEncode, HS, v) return ok and s or tostring(v) end
local out = {}
local ok, v = pcall(function() return RS.Remotes.EditStack:InvokeServer("State", nil) end)
local st = ok and type(v) == "table" and v.state or {}
local inStack, inStore = {}, {}
for i, e in ipairs(st.entries or {}) do if tostring(e.name):lower():find("nut") or tostring(e.name):find("Christmas") then inStack[#inStack+1] = i .. ":" .. tostring(e.name) .. "/" .. tostring(e.glaze) end end
for i, e in ipairs(st.stored or {}) do local n = type(e) == "table" and e.name or e if tostring(n):lower():find("nut") then inStore[#inStore+1] = i .. ":" .. tostring(n) end end
out[#out+1] = "held=" .. tostring(LP:GetAttribute("SquishyEquipped")) .. " stack " .. #(st.entries or {}) .. "/" .. tostring(st.capacity) .. " nut in stack: " .. table.concat(inStack, ",") .. " | stored " .. #(st.stored or {}) .. " nut: " .. table.concat(inStore, ",")
-- wax stations
local SAB = getgenv().SAB
for _, w in ipairs(SAB.S.plot.WaxStations:GetChildren()) do for _, d in ipairs(w:GetDescendants()) do if d:IsA("Model") and d.Name:lower():find("nut") then out[#out+1] = "waxing at station " .. w.Name .. ": " .. d.Name end end end
-- pad
out[#out+1] = "pad " .. tostring(getgenv().SAB_TEAM.padName())
-- remotes about mail / gifts / limiteds
for _, n in ipairs({"MailboxAction","GiftOfflineAction","ChristmasLimitedsAction","LimitedsAction","GiftAction"}) do
  local r = RS.Remotes:FindFirstChild(n)
  if r and r:IsA("RemoteFunction") then local ok2, a, b = pcall(function() return r:InvokeServer("state") end) out[#out+1] = n .. ": " .. tostring(ok2) .. " " .. j(a):sub(1, 400) .. " " .. j(b):sub(1, 400) end
end
local rem = {} for _, r in ipairs(RS.Remotes:GetChildren()) do local l = r.Name:lower() if l:find("mail") or l:find("gift") or l:find("limited") or l:find("inbox") then rem[#rem+1] = r.Name .. "(" .. r.ClassName .. ")" end end
out[#out+1] = "remotes: " .. table.concat(rem, ",")
local a = {} for k, v2 in pairs(LP:GetAttributes()) do local l = k:lower() if l:find("nut") or l:find("mail") or l:find("gift") or l:find("limited") or l:find("inbox") then a[#a+1] = k .. "=" .. tostring(v2) end end
out[#out+1] = "attrs: " .. table.concat(a, ",")
local L = {} for _, l in ipairs(getgenv().SAB_TEAM.log) do local s = tostring(l) if s:lower():find("nut") or s:find("LIMITED") or s:find("gift") then L[#L+1] = s:sub(1, 120) end end
out[#out+1] = "team log: " .. table.concat(L, " / ")
local C = {} for _, l in ipairs(SAB.logAll or {}) do local s = tostring(l) if s:lower():find("nut") then C[#C+1] = s:sub(1, 120) end end
out[#out+1] = "churn log: " .. table.concat(C, " / ")
print(B.me, "\n" .. table.concat(out, "\n"))
