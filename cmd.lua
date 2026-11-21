--id:1795255175808
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/main/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 160345 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 160345 then print("GitHub still serves the old build", #src) return end
loadstring(src)()
task.wait(12)
local SAB = getgenv().SAB
local IX = SAB.IX
local SI = require(game.ReplicatedStorage.Modules.SquishyInfo)
local lim = {}
for n, e in pairs(SI) do if e.rarity == "Limited" then lim[#lim + 1] = n .. (IX.disc and IX.disc[n:lower():gsub("butter$", "")] and "(have)" or "(missing)") .. (IX.roll[n:lower():gsub("butter$", "")] and " IN-LIST!" or "") end end
print("Limiteds:", table.concat(lim, " "))
print(SAB.U.ixT.Text, SAB.U.bestT.Text, SAB.U.bcT.Text, SAB.U.shT.Text, "| config", SAB.S.config, "| running", SAB.S.running)
print("status:", IX.msg)
