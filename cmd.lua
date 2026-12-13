--id:1797124960419
--to:o_oFlame3,PINKYSAYSG
local SAB = getgenv().SAB
local function cnt(r) local n = 0 for _, d in ipairs(r:GetDescendants()) do if d:IsA("BasePart") then n = n + 1 end end return n end
local o = {}
for _, c in ipairs(workspace:GetChildren()) do local n = cnt(c) if n > 300 then o[#o+1] = c.Name .. "=" .. n end end
local P = SAB.S.plot local pk = {}
for _, c in ipairs(P:GetChildren()) do local n = cnt(c) if n > 150 then pk[#pk+1] = c.Name .. "=" .. n end end
local pl = {} for _, p in ipairs(workspace.Plots:GetChildren()) do pl[#pl+1] = p.Name .. "=" .. cnt(p) end
print(B.me, "ws:", table.concat(o, ","), "| my plot", P.Name, cnt(P), ":", table.concat(pk, ","), "| plots:", table.concat(pl, ","))
