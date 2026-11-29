--id:1795959682756
--to:all
local SAB = getgenv().SAB
local p = SAB.S.plot
local st = p:FindFirstChild("SquishyStack")
local e = st and st:GetChildren()
local cls, n = {}, 0
local sample = e and e[#e]
if sample then for _, d in ipairs(sample:GetDescendants()) do n = n + 1 cls[d.ClassName .. ":" .. d.Name] = (cls[d.ClassName .. ":" .. d.Name] or 0) + 1 end end
local cl = {} for k, v in pairs(cls) do cl[#cl + 1] = { k = k, v = v } end
table.sort(cl, function(a, b) return a.v > b.v end)
local out = {} for i = 1, math.min(10, #cl) do out[#out + 1] = cl[i].k .. "x" .. cl[i].v end
local attrs = {} for k, v in pairs(sample and sample:GetAttributes() or {}) do attrs[#attrs + 1] = k .. "=" .. tostring(v) end
print(B.me, "stack", st and #st:GetChildren(), "all", st and #st:GetDescendants(), "| entry", sample and sample.Name, n, "|", table.concat(out, ","):sub(1, 600), "| attrs", table.concat(attrs, ","):sub(1, 300),
  "| PF calm", tostring(SAB.PF.calmOn), tostring(SAB.CFG.Calm), "| culler", tostring(SAB.PF.cullFrozen))
