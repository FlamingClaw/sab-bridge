--id:1795889785367
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local plot = SAB.S.plot
local m = plot:FindFirstChild("RolledSquishy")
local c = m and m:GetChildren()[1]
local pn = c and c.Name
local k = pn and pn:lower():gsub("butter$", "")
local free = 0 for _, s in ipairs(plot.WaxStations:GetChildren()) do if not s:GetAttribute("HasSquishy") then free = free + 1 end end
print(B.me, "pad", tostring(pn), "| IX.want", tostring(k and SAB.IX.want(k)), "| need", tostring(k and SAB.IX.need[k]), "| Target", tostring(k and SAB.CFG.Targets[k]), "| free", free, "| self.at", T.self.at - os.clock(), "pulls", T.self.pulls, "| reason", SAB.S.reason, "| held", tostring(game.Players.LocalPlayer:GetAttribute("SquishyEquipped")))
