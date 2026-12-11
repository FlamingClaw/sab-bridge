--id:1796947830589
--to:all
local T = getgenv().SAB_TEAM
local ok, s = pcall(function() return game.ReplicatedStorage.Remotes.ClanRequest:InvokeServer("state") end)
local d = ok and type(s) == "table" and (s.data or s) or {}
local t = d.tasks or {}
local L = {}
for _, x in ipairs(t.list or {}) do L[#L+1] = ("%s[%s]%d/%d%s"):format(tostring(x.id), tostring(x.kind), tonumber(x.progress) or 0, tonumber(x.goal) or 0, x.done and "✓" or "") end
local G = {} for i = 1, #T.log do local s = tostring(T.log[i]) if s:find("GUILD") or s:find("guild quest") or s:find("error") then G[#G+1] = s:sub(10, 90) end end
local n = #G local G2 = {} for i = math.max(1, n - 2), n do G2[#G2+1] = G[i] end
print(B.me, "done", tostring(t.done), "reset", tostring(t.resetsAt), "lv", tostring(d.clan and d.clan.level), "|", table.concat(L, " "), "|", table.concat(G2, " / "))
