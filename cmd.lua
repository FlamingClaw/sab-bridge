--id:1794965129206
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 114923 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 114923 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(8)
local SAB = getgenv().SAB
local C = SAB.CFG
print("running", SAB.S.running, "| button", SAB.U.tgRoot.Size.X.Offset, "px | teams", C.Teams, C.TeamNormal, "| adopt", C.PetBuy, "wish", C.PetWish, "| lite", C.Lite)
print("wish:", SAB.PX.wishMsg)
print("teams:", SAB.TM.msg)
