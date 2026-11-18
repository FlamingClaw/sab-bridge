--id:1794960728514
local B = ...
local R = game.ReplicatedStorage.Remotes
local ok, st = pcall(function() return R.EditStack:InvokeServer("State", nil) end)
print("ok", ok)
if type(st) == "table" then
  local s = st.state or st
  print("keys:", B.ser((function() local k={} for a in pairs(st) do k[#k+1]=a end return k end)()))
  local e = s.entries or {}
  print("capacity", s.capacity, "entries", #e, "stored", s.stored and #s.stored)
  print("first 3 entries:", B.ser({e[1], e[2], e[3]}, 4))
  print("last entry:", B.ser(e[#e], 4))
  print("stored:", B.ser(s.stored, 4, 30))
  local other = {} for k,v in pairs(s) do if k ~= "entries" and k ~= "stored" then other[k]=v end end
  print("other fields:", B.ser(other, 4, 40))
else print(st) end
