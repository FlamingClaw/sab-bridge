--id:1795368690703
local SAB = getgenv().SAB
for i = 1, #SAB.logAll do local l = SAB.logAll[i] if l:find("HELP") or l:find("COLLECT") or l:find("health") or l:find("REJOIN") or l:find("crate", 1, true) or l:find("Crate") then print(l) end end
local me = SAB.S.plot
for _, pl in ipairs(workspace.Plots:GetChildren()) do
    local ok, piv = pcall(function() return pl:GetPivot().Position end)
    print("plot", pl.Name, "owner", tostring(pl:GetAttribute("Owner") or pl:GetAttribute("OwnerName") or pl:GetAttribute("UserId")), ok and ("%.0f,%.0f"):format(piv.X, piv.Z) or "?", pl == me and "MINE" or "", "dist", ok and me and ("%.0f"):format((piv - me:GetPivot().Position).Magnitude) or "?")
end
print("stream min/target", workspace.StreamingMinRadius, workspace.StreamingTargetRadius, tostring(workspace.StreamOutBehavior))
