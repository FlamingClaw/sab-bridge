--id:1794961012385
local B = ...
local R = game.ReplicatedStorage.Remotes
local MS = game.ReplicatedStorage.PetMeadowSpawns
local HS = game:GetService("HttpService")
local function wishes() return HS:JSONDecode(MS:GetAttribute("Wishes") or "{}") end
print("wishes now:", B.ser(wishes(), 2), "server", workspace:GetServerTimeNow())
local taken
for k in pairs(wishes()) do taken = k break end
local function w(p) local ok, r = pcall(function() return R.PetRequest:InvokeServer("wish", p) end) print("wish", p, "->", ok, B.ser(r, 3)) end
if taken then w(taken) end
w("Hamster")
task.wait(1)
w("Chicken")
task.wait(1)
print("wishes after:", B.ser(wishes(), 2))
