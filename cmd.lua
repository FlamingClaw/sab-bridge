--id:1798563365413
--to:o_oFlame3
local m=game.ReplicatedStorage.Modules:FindFirstChild("StaffWarningConfig") print("cfg",m and m.ClassName) if m then local ok,v=pcall(require,m) if ok and type(v)=="table" then for k,x in pairs(v) do print("  ",k,type(x),tostring(x):sub(1,120)) end end end
