--id:1797159703928
--to:Lightning_God121
local P = game.Players:FindFirstChild("o_oFlame3")
local ok, body = pcall(readfile, "SAB/team/o_oFlame3.txt")
local t = ok and tonumber(body:match("^t=(%d+)")) or 0
local hrp = P and P.Character and P.Character:FindFirstChild("HumanoidRootPart")
local okb, bb = pcall(readfile, "SAB_bridge_hello_o_oFlame3.txt")
print(B.me, "main in server", P ~= nil, "status age s", os.time() - t, "boost", P and P:GetAttribute("CampfireBoost"), "inc", P and P:GetAttribute("IncomePerSecond"), "pos", hrp and tostring(hrp.Position), "isl", P and P:GetAttribute("Island"), "AR", P and tostring(P:GetAttribute("AutoRollOn")))
print(B.me, (ok and body or "no file"):gsub("\n", " "):sub(1, 400))
