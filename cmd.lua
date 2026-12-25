--id:1798232069781
--to:FlamedYou2
getgenv().SAB_TEAM_DERBYWAX=6
pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/FlamingClaw/sab-farm/71ddc3ee9fd8cd7ff3fd0a9cd657d6ee60659686/team.lua"))() end)
local T = getgenv().SAB_TEAM
task.wait(8)
print(B.me, "team v" .. T.version, T.mode, "| pet auto", tostring(T.pet.auto))
local O=getgenv().DWO O.t0=os.time() O.p0=T.dp.pulls O.n=0 O.glz=0 O.held={} for _,e in pairs(O.ids) do e.old=true end
