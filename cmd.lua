--id:1798115048948
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S, T = getgenv().SAB, getgenv().SAB_TEAM
local LP = game:GetService("Players").LocalPlayer
local d = S.PX.data()
local function a(k) return (tostring(LP:GetAttribute(k)):gsub("\n", " // ")) end
print(B.me, os.date("%H:%M:%S"), "cur", S.TM.current(d), "build", S.FU.buildMsg, "roll", a("PetRollSpeed"), "incMult", a("PetIncomeMult"), "steady", a("SteadyIncomePerSecond"), "gifts", a("GuildPetGifts"), "waxes", #(S.TM.waxes and S.TM.waxes() or {}), "stations", a("WaxStations"), "switches", S.TM.switches, "last15m", T.log[#T.log]:sub(1,100))
