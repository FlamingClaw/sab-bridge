--id:1798115086649
--to:trashgame6o9,PINKYSAYSG
local S = getgenv().SAB
local TM, d = S.TM, S.PX.data()
print(B.me, os.date("%H:%M:%S"), "cur", TM.current(d), "want", TM.want, "switches", TM.switches, "msg", TM.msg, "nextTry", TM.nextTry)
for i, t in ipairs(d.teams) do local b = {} for _, id in ipairs(t.pets) do b[#b+1] = tostring(id) end table.sort(b) print("team", i, t.name, table.concat(b, "+")) end
local e = {} for _, id in ipairs(d.equipped) do e[#e+1] = tostring(id) end table.sort(e) print("eq", table.concat(e, "+"))
local n0 = TM.switches task.wait(25) print("switches after 25s", TM.switches - n0, "cur", TM.current(S.PX.data()))
