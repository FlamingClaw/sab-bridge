--id:1796491181366
--to:o_oFlame3
local SC = game:GetService("ScriptContext")
local seen, out = {}, {}
local c = SC.Error:Connect(function(msg, trace, scr)
  local k = tostring(trace):sub(1, 400)
  if not seen[k] and #out < 8 then seen[k] = true out[#out + 1] = tostring(msg):sub(1, 80) .. " | script=" .. tostring(scr and scr:GetFullName()) .. "\n" .. tostring(trace):sub(1, 700) end
end)
task.wait(8)
c:Disconnect()
print(B.me, #out, "\n" .. table.concat(out, "\n=====\n"))
