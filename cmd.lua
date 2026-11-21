--id:1795293926788
local SAB = getgenv().SAB
local w = {} for _, x in ipairs(SAB.TM.waxes()) do w[x.name] = (w[x.name] or 0) + 1 end
local ws = {} for n, c in pairs(w) do ws[#ws + 1] = n .. " x" .. c end
print("waxing:", table.concat(ws, ", "), "| holding", tostring((function() local ok, n = pcall(function() return game.Players.LocalPlayer:GetAttribute("SquishyEquipped") end) return n end)()))
print("status:", SAB.S.reason, "| ix:", SAB.IX.msg)
print(table.concat(SAB.logAll, "\n", math.max(1, #SAB.logAll - 6)))
print("fps", math.floor(SAB.PF.fps), "mem", math.floor(SAB.PF.mem), "| running", SAB.S.running, "| config", SAB.S.config, "autoload", SAB.S.autoload)
