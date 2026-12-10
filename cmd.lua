--id:1796900287409
--to:o_oFlame3
local s = readfile("SAB/dec_guild_GuildServerUpgrade.txt")
local parts = {}
for i = 1, #s, 3000 do parts[#parts + 1] = s:sub(i, i + 2999) end
for i, p in ipairs(parts) do print("CHUNK" .. string.format("%04d", i) .. "|" .. p:gsub("\n", "\\n"):gsub("\t", "\\t")) end
