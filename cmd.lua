--id:1795365217869
local B = ...
local out = {}
local RunS = game:GetService("RunService")
for _, nm in ipairs({ "Heartbeat", "RenderStepped" }) do
    local by = {}
    for _, c in ipairs(getconnections(RunS[nm])) do
        local f = c.Function
        local src, line, fname = "?", 0, "?"
        if f then pcall(function() src, line, fname = debug.info(f, "sln") end) end
        local sc = "?"
        pcall(function() local s = getfenv(f).script sc = s and (s:GetFullName() .. "|" .. tostring(s.Parent)) or "nil" end)
        local k = ("%s  src=%s:%s fn=%s"):format(sc, tostring(src):sub(1, 80), tostring(line), tostring(fname))
        by[k] = (by[k] or 0) + 1
    end
    out[#out + 1] = "== " .. nm
    for k, n in pairs(by) do out[#out + 1] = ("%3d %s"):format(n, k) end
end
out[#out + 1] = "SABMON " .. tostring(getgenv().SABMON) .. " bridge " .. tostring(getgenv().SAB_BRIDGE or getgenv().BRIDGE)
local keys = {} for k in pairs(getgenv()) do keys[#keys + 1] = tostring(k) end table.sort(keys)
out[#out + 1] = "genv: " .. table.concat(keys, " ")
B.post("hb", table.concat(out, "\n"))
print("ok")
