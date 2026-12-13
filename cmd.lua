--id:1797134896746
--to:all
local LP = game:GetService("Players").LocalPlayer
local T = getgenv().SAB_TEAM
local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
local sp = h and h.SeatPart
local CF = getgenv().SAB and getgenv().SAB.CF
print(B.me, "isl", LP:GetAttribute("Island"), "home", T and T.homeIsland and T.homeIsland(), "want", T and T.campIsland and pcall(T.campIsland) and T.campIsland(), "seat", sp and sp.Name or "-", "boost", LP:GetAttribute("CampfireBoost"), "first", T and tostring(T.campFirst), "cf", CF and CF.msg)
