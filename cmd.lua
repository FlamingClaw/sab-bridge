--id:1795368287335
local B = ...
local SAB = getgenv().SAB
local st = game:GetService("Stats")
local out = {}
out[#out + 1] = ("total %.0f MB"):format(st:GetTotalMemoryUsageMb())
local tags = {}
for _, t in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do
    local ok, mb = pcall(function() return st:GetMemoryUsageMbForTag(t) end)
    if ok and mb and mb > 1 then tags[#tags + 1] = { t.Name, mb } end
end
table.sort(tags, function(a, b) return a[2] > b[2] end)
for _, t in ipairs(tags) do out[#out + 1] = ("  %-28s %7.1f MB"):format(t[1], t[2]) end
out[#out + 1] = ("instances %d"):format(st.InstanceCount)
-- what is still drawn in other bases
local plots = workspace.Plots
local vis, byPath, hl = 0, {}, 0
for _, pl in ipairs(plots:GetChildren()) do
    if pl ~= SAB.S.plot then
        for _, d in ipairs(pl:GetDescendants()) do
            if d:IsA("BasePart") and d.Transparency < 1 then
                vis = vis + 1
                local path, p = {}, d
                while p and p ~= pl do table.insert(path, 1, p.Name) p = p.Parent end
                local k = pl.Name .. "/" .. table.concat(path, "/", 1, math.min(#path - 1, 2))
                byPath[k] = (byPath[k] or 0) + 1
            elseif d:IsA("Highlight") or d:IsA("SelectionBox") then hl = hl + 1 end
        end
    end
end
out[#out + 1] = ("other bases: %d parts still drawn, %d highlights | hideQ %d/%d | HideBases %s"):format(vis, hl, SAB.PF.hideI, #SAB.PF.hideQ, tostring(SAB.CFG.HideBases))
local A = {} for k, n in pairs(byPath) do A[#A + 1] = ("%6d %s"):format(n, k) end table.sort(A, function(a, b) return a > b end)
for i = 1, math.min(20, #A) do out[#out + 1] = A[i] end
-- our own tables
local function cnt(t) local n = 0 for _ in pairs(t or {}) do n = n + 1 end return n end
out[#out + 1] = ("ours: logAll %d evAll %d unseen %d lit %d bb %d fx %d watch %d calmed %d quiet %d"):format(#SAB.logAll, #(SAB.evAll or {}), cnt(SAB.PF.unseen), cnt(SAB.PF.lit), cnt(SAB.PF.bb), cnt(SAB.PF.fx), cnt(SAB.PF.watch), #SAB.PF.calmed, cnt(SAB.PF.quiet))
local pg = game.Players.LocalPlayer.PlayerGui
local vpParts = 0
for _, d in ipairs(pg:GetDescendants()) do if d:IsA("ViewportFrame") then for _, x in ipairs(d:GetDescendants()) do if x:IsA("BasePart") then vpParts = vpParts + 1 end end end end
out[#out + 1] = "parts inside game UI viewports: " .. vpParts
out[#out + 1] = ("lua heap %.0f MB"):format(collectgarbage("count") / 1024)
B.post("mem", table.concat(out, "\n"))
print(table.concat(out, "\n"))
