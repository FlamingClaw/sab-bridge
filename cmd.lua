--id:1795290600757
local B = ...
local SAB = getgenv().SAB
local C = SAB.CFG
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
-- butters: one of each Dotonbori (Index), as many Sushi as roll
local g = 0 while C.Best ~= 1 and g < 6 do tap(SAB.U.bestT) g = g + 1 end
if not C.AutoIndex then tap(SAB.U.ixT) end
if not C.BestCrate then tap(SAB.U.bcT) end
if not C.Shower then tap(SAB.U.shT) end
C.Targets = { sushi = true }
C.CrateTicks = {}
-- pets: the new Ostrich (roll speed, cap 0.4 = 2 Bigs) and Star Whale if one ever shows up
C.Pets.Ostrich = { b = true, w = true, f = 2 }
C.Pets.StarWhale = { b = true }
task.wait(8)
print(SAB.U.ixT.Text, "|", SAB.U.bestT.Text, "|", SAB.U.bcT.Text, "|", SAB.U.shT.Text)
print("status:", SAB.IX.msg, "| buying:", SAB.U.tgt.Text)
print("rules:", game.Players.LocalPlayer:GetAttribute("AutoRollRules"))
local name = "dotonbori sushi"
SAB.U.cfgName.Text = name tap(SAB.U.cfgSave) task.wait(1)
writefile("SAB/autoload.txt", name)
SAB.S.autoload = name
SAB.U.cfgAuto.Text = "LOAD IT ON LAUNCH: " .. name
print("config:", SAB.U.cfgMsg.Text, "| autoload file:", readfile("SAB/autoload.txt"))
local raw = readfile("SAB/configs/" .. name .. ".txt")
print("saved:", raw:match("N|Best|%d"), raw:match("B|AutoIndex|%d"), raw:match("B|BestCrate|%d"), raw:find("Ostrich") and "Ostrich ok" or "no Ostrich", raw:find("sushi") and "sushi ok" or "no sushi")
