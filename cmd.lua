--id:1795642908888
--to:all
local SAB = getgenv().SAB
SAB.CFG.Rejoin = false
SAB.S.rejoining = true   -- private server: both rejoin paths (disconnect + memory) stand down
local okF = pcall(function() return listfiles("autoexec") end)
print(B.me, "rejoins blocked", SAB.S.rejoining, "| autoexec folder visible from workspace:", okF)
