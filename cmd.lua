--id:1797278873789
--to:o_oFlame3
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
local t0 = os.clock()
local nx = SAB.TM.list and SAB.TM.list[1]
local first = nx and math.floor(nx.ends - SAB.PX.srv()) or -1
while os.clock() - t0 < 600 and T.gs.glazed + T.gs.plain < 2 do task.wait(2) end
local logs = {}
for _, l in ipairs(SAB.logAll) do if l:find("GLAZE") or l:find("wax done") or l:find("team: glaze") then logs[#logs+1] = l:sub(1, 150) end end
print(B.me, "next finish was in", first, "s | waited", math.floor(os.clock() - t0), "| glazed", T.gs.glazed, "plain", T.gs.plain, "\n" .. table.concat(logs, "\n"))
