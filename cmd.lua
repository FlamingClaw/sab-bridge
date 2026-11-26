--id:1795688670196
--to:o_oFlame3
local RS = game:GetService("ReplicatedStorage")
local ok, v = pcall(require, RS.Modules.GuildGoal)
print("GuildGoal:", ok and B.ser(v, 4, 100):sub(1, 3500) or v)
local ok2, t = pcall(require, RS.CmdrClient.Types.guildquest)
local okd, src = pcall(decompile, RS.CmdrClient.Types.guildquest)
print("guildquest type src:", okd and tostring(src):sub(1, 1200) or "?")
for _, r in ipairs(RS.Remotes:GetChildren()) do local n = r.Name:lower() if n:find("clan") or n:find("team") or n:find("goal") or n:find("party") or n:find("crew") then print("remote", r.ClassName, r.Name) end end
