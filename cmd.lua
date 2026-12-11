--id:1796953925055
--to:o_oFlame3
local T = getgenv().SAB_TEAM local LP = game.Players.LocalPlayer local SAB = getgenv().SAB
local P = SAB.S.plot
local hrp = LP.Character.HumanoidRootPart
local piv = P:GetPivot().Position
local ws = P:FindFirstChild("WaxStations")
local n, busy = 0, 0
for _, w in ipairs(ws and ws:GetChildren() or {}) do n = n + 1 if w:GetAttribute("HasSquishy") then busy = busy + 1 end end
print(B.me, "dist", math.floor((hrp.Position - piv).Magnitude), "hrp", tostring(hrp.Position), "piv", tostring(piv), "stations kids", n, "busy", busy, "home.n", T.home.n, "home.at", math.floor(T.home.at - os.clock()), "camp", tostring(T.campFirst), "tr", tostring(T.tr.active), "attr", tostring(LP:GetAttribute("WaxStations")))
