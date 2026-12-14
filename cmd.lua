--id:1797238005629
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T, SAB = getgenv().SAB_TEAM, getgenv().SAB
local C, S = SAB.CFG, SAB.S
pcall(T.fpsTick) pcall(T.ghostTick) pcall(T.noRejoin) pcall(T.hudTick)
T.hk.saveAt = 0 pcall(T.housekeep)
local cc = {} for k, v in pairs(type(C.CrateTicks) == "table" and C.CrateTicks or {}) do if v then cc[#cc+1] = k end end
print(B.me, "v" .. T.version, "srv", T.serverKind(), "fps", C.FpsCap, "ghost", tostring(C.Ghost), "rollNow", tostring(T.rollingNow()), "rejoin", tostring(C.Rejoin), "S.rejoining", tostring(S.rejoining),
  "hud", tostring(C.HideHud), "camp", tostring(C.Campfire), "shower", tostring(C.Shower), "mem", C.MemLimit, "gxp", tostring(C.GuildXpBuy), "help", tostring(C.Help), "hg", tostring(C.HelpGuild),
  "running", tostring(S.running), "crates", table.concat(cc, ","))
