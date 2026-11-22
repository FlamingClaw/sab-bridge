--id:1795366122758
local out = {}
local tops = {}
for _, c in ipairs(workspace:GetChildren()) do
    local n = 0 for _ in ipairs(c:GetDescendants()) do n = n + 1 end
    tops[#tops + 1] = { c.Name .. " (" .. c.ClassName .. ")", n }
end
table.sort(tops, function(a, b) return a[2] > b[2] end)
for i = 1, math.min(15, #tops) do out[#out + 1] = ("%6d %s"):format(tops[i][2], tops[i][1]) end
local rs = game:GetService("ReplicatedStorage")
local attrs = {} for k, v in pairs(workspace:GetAttributes()) do attrs[#attrs + 1] = k .. "=" .. tostring(v) end
out[#out + 1] = "workspace attrs: " .. table.concat(attrs, " "):sub(1, 400)
local ra = {} for k, v in pairs(rs:GetAttributes()) do ra[#ra + 1] = k .. "=" .. tostring(v) end
out[#out + 1] = "RS attrs: " .. table.concat(ra, " "):sub(1, 600)
-- unanchored parts: where
local mv = {}
for _, d in ipairs(workspace:GetDescendants()) do
    if d:IsA("BasePart") and not d.Anchored then
        local p, path = d, {}
        while p and p.Parent and p.Parent ~= workspace do table.insert(path, 1, p.Parent.Name) p = p.Parent end
        local k = table.concat(path, "/", 1, math.min(#path, 2))
        mv[k] = (mv[k] or 0) + 1
    end
end
local M = {} for k, n in pairs(mv) do M[#M + 1] = ("%5d %s"):format(n, k) end table.sort(M, function(a, b) return a > b end)
out[#out + 1] = "== unanchored parts" for i = 1, math.min(12, #M) do out[#out + 1] = M[i] end
print(table.concat(out, "\n"))
