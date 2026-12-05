--id:1796497690509
--to:all
local function f(n) if n == 0 then local x = game:FindFirstChild("Workspace") return true end local ok, e = pcall(f, n - 1) if not ok then error(e, 0) end return e end
local lo = 0
for _, n in ipairs({ 1, 2, 5, 10, 20, 40, 80, 120, 160 }) do if pcall(f, n) then lo = n else break end end
local G = getgenv()
local loads = 0
pcall(function() for _, g in ipairs(game.Players.LocalPlayer.PlayerGui:GetChildren()) do if g.Name == "SABFarmGui" then loads = loads + 1 end end end)
local mt = getrawmetatable(game)
local nc = rawget(mt, "__namecall")
print(B.me, "depth ok", lo, "| SABFarmGui x" .. loads, "| tc.old", tostring(G.SAB and G.SAB.PF and G.SAB.PF.tc and G.SAB.PF.tc.old ~= nil), "| nc cclosure", tostring(iscclosure and iscclosure(nc)), "| in game", math.floor(workspace.DistributedGameTime / 60), "min")
