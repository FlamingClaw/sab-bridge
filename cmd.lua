--id:1794960888893
local B = ...
local R = game.ReplicatedStorage.Remotes
local function eq(i) local ok, r = pcall(function() return R.PetRequest:InvokeServer("teamEquip", i) end) return ok and type(r)=="table" and r.ok, r end
local ok = eq(4) print("glaze", ok)
local t0 = os.clock()
for i = 1, 60 do
  task.wait(0.5)
  local ok2, r = eq(1)
  if ok2 then print(string.format("money again after %.1fs", os.clock() - t0)) break end
  if i == 1 then print("first refusal:", B.ser(r, 2)) end
end
