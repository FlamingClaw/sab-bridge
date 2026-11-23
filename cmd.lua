--id:1795408543454
local B = ...
local RS = game:GetService("ReplicatedStorage")
local plr = game.Players.LocalPlayer
local out = {}
for _, r in ipairs(RS:GetDescendants()) do
    if (r:IsA("RemoteEvent") or r:IsA("RemoteFunction") or r:IsA("ModuleScript")) and r.Name:lower():find("pantr") then out[#out + 1] = "remote/module: " .. r:GetFullName() .. " " .. r.ClassName end
end
for k, v in pairs(plr:GetAttributes()) do if tostring(k):lower():find("pantr") then out[#out + 1] = "attr " .. k .. "=" .. tostring(v):sub(1, 300) end end
local plot = getgenv().SAB.S.plot
for _, d in ipairs(plot:GetDescendants()) do if d.Name:lower():find("pantr") then out[#out + 1] = "plot: " .. d:GetFullName() .. " " .. d.ClassName end end
local hits = {}
for _, root in ipairs({ plr.PlayerScripts, RS }) do
    for _, s in ipairs(root:GetDescendants()) do
        if s:IsA("ModuleScript") or s:IsA("LocalScript") then
            local ok, b = pcall(getscriptbytecode, s)
            if ok and type(b) == "string" and b:find("Pantry", 1, true) then
                hits[#hits + 1] = s:GetFullName()
                local ok2, src = pcall(decompile, s)
                if ok2 and #hits <= 6 then B.post("pan_" .. s.Name, src) end
            end
        end
    end
end
out[#out + 1] = "scripts: " .. table.concat(hits, ", ")
B.post("pantry", table.concat(out, "\n"))
print(table.concat(out, "\n"))
