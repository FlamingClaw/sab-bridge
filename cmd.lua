--id:1796928264825
--to:o_oFlame3
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game.Players.LocalPlayer
local p = SAB.S.plot
local kids = {}
for _, c in ipairs(p:GetChildren()) do local n = c.Name if n:lower():find("crate") or n:lower():find("roll") or n:lower():find("claim") then local sub = {} for _, d in ipairs(c:GetChildren()) do sub[#sub+1] = d.Name end kids[#kids+1] = n .. "[" .. table.concat(sub, ","):sub(1, 120) .. "]" end end
local prompts = {}
for _, d in ipairs(p:GetDescendants()) do if d:IsA("ProximityPrompt") and d.Enabled then prompts[#prompts+1] = d.Parent.Name .. "/" .. d.Name .. ":" .. d.ActionText .. "/" .. d.ObjectText end end
local a = {} for k, v in pairs(LP:GetAttributes()) do local l = k:lower() if l:find("crate") or l:find("roll") or l:find("claim") or l:find("squishy") then a[#a+1] = k .. "=" .. tostring(v):sub(1, 40) end end
table.sort(a)
local n = #T.log local L = {} for i = math.max(1, n - 4), n do L[#L+1] = tostring(T.log[i]):sub(1, 90) end
print(B.me, "reason", tostring(SAB.S.reason):sub(1, 90), "| busy", tostring(SAB.S.busyText), "| held", tostring(LP:GetAttribute("SquishyEquipped")), "| attrs", table.concat(a, " "), "| plot", table.concat(kids, " "), "| prompts", table.concat(prompts, " ; "):sub(1, 600), "| log", table.concat(L, " / "))
