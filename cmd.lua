--id:1798114885397
--to:all
local LP=game.Players.LocalPlayer local G=getgenv() local T=G.SAB_TEAM local SAB=G.SAB
local function s(f) local ok,v=pcall(f) return ok and tostring(v) or "?"..tostring(v) end
print(B.me,"fill",s(function() return T.fill.best.."/"..T.fill.cap end),"inc",string.format("%.3g",LP:GetAttribute("IncomePerSecond") or 0),"steady",string.format("%.3g",LP:GetAttribute("SteadyIncomePerSecond") or 0),"waxing",LP:GetAttribute("WaxingCount"),"stations",LP:GetAttribute("WaxStations"),"cash",s(function() return string.format("%.3g",SAB.money and SAB.money() or LP.leaderstats:GetChildren()[1].Value) end),"flakes",LP:GetAttribute("Snowflakes"),LP:GetAttribute("SnowflakesTotal"),"passRank",LP:GetAttribute("ChristmasPassRank"),"snow",T.snow.msg)
