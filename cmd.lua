--id:1797149244924
--to:all
local LP = game.Players.LocalPlayer
local T = getgenv().SAB_TEAM
local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
local sp = h and h.SeatPart
local function occ(ns) local n = 0 for _, s in ipairs(ns and ns:GetChildren() or {}) do local o = s:GetAttribute("Occupant") if o and o ~= 0 then n = n + 1 end end return n end
local I = workspace:FindFirstChild("Islands")
local i2 = I and I:FindFirstChild("2") and I["2"]:FindFirstChild("NightSeats")
print(B.me, "home", T.homeIsland(), "want", T.campIsland(), "cur", T.curIsland(), "seat", sp and sp.Name or "-", "occ1", occ(workspace:FindFirstChild("NightSeats")), "occ2", occ(i2), "went", tostring(T.camp.went), "attr", LP:GetAttribute("Island"))
