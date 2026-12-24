--id:1798114617726
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local S, T = getgenv().SAB, getgenv().SAB_TEAM
print(B.me, "server", math.floor(workspace:GetServerTimeNow()), os.date("%H:%M:%S"))
local lg = S.S and (S.S.log or S.S.logs) or S.log or S.LOG
if type(lg) == "table" then print("CHURN log n", #lg) for _, l in ipairs(lg) do l = tostring(l) if l:find("TEAM") or l:find("PET") or l:find("FUSE") or l:find("CONFIG") or l:lower():find("load") then print("C", l:sub(1, 230)) end end else local k = {} for a in pairs(S) do k[#k+1] = tostring(a) end print("SAB keys", table.concat(k, ",")) end
print("T.log n", #T.log) for i = 1, math.min(#T.log, 14) do print("T", T.log[i]:sub(1, 200)) end
for _, l in ipairs(T.log) do if l:find("CLAN") or l:find("GUILD") or l:find("guild") then print("G", l:sub(1,180)) end end
print("clan.at", T.clan.at, "clock", os.clock(), "inClan", T.clan.inClan, "want", T.derbyTeamOn(), "TM", S.TM.current(S.PX.data()))
print("FarmSpeed", S.CFG.FarmSpeed)
local d = S.PX.data() for i, t in ipairs(d.teams) do local b = {} for _, id in ipairs(t.pets) do for _, p in ipairs(d.pets) do if tostring(p.id) == tostring(id) then b[#b+1] = p.name end end end print("team", i, t.name, table.concat(b, "+")) end
