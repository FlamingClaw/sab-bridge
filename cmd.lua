--id:1796953648220
--to:PINKYSAYSG
local LP = game.Players.LocalPlayer local T = getgenv().SAB_TEAM local SAB = getgenv().SAB
local S = SAB.S
local f = {} for k, v in pairs(S) do if type(v) ~= "table" and type(v) ~= "function" then f[#f+1] = k .. "=" .. tostring(v):sub(1, 40) end end table.sort(f)
local samples = {}
for i = 1, 10 do
  local ok1, a = pcall(T.derbyDue) local ok2, b = pcall(SAB.QX.pullDue)
  local tk = tick()
  samples[#samples+1] = ("due=%s pullDue=%s help=%s collect=%s ar=%s"):format(tostring(a), tostring(b), tostring(SAB.CFG.Help and tk >= (SAB.HX.nextAt or 0)), tostring(SAB.CFG.Collect and tk - (S.lastCollect or 0) >= (tonumber(SAB.CFG.Every) or 60)), tostring(LP:GetAttribute("AutoRollOn")))
  task.wait(1.5)
end
print(B.me, "S:", table.concat(f, ","):sub(1, 900), "\n" .. table.concat(samples, "\n"), "\nHX.nextAt-tick", math.floor((SAB.HX.nextAt or 0) - tick()), "pulls", T.dp.pulls)
