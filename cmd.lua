--id:1797278052327
--to:o_oFlame3
local SAB = getgenv().SAB local TM = SAB.TM
local ev, last = {}, ""
local t0 = os.clock()
local L = SAB.logAll or SAB.LOG or {}
local n0 = 0
while os.clock() - t0 < 600 do
  local g = TM.glazeFor
  local nx = TM.list and TM.list[1]
  local s = ("cur=%s want=%s gfor=%s"):format(tostring(TM.cur), tostring(TM.want), g and (g.st.Name .. "@" .. math.floor(g.ends - SAB.PX.srv())) or "-")
  if s ~= last then ev[#ev+1] = math.floor(os.clock() - t0) .. "s " .. s .. (nx and (" next=" .. nx.st.Name .. "@" .. math.floor(nx.ends - SAB.PX.srv()) .. (nx.sure and "" or "?")) or "") last = s end
  task.wait(1)
end
local logs = {}
for i = n0 + 1, #L do local l = tostring(L[i]) if l:find("glaze") or l:find("GLAZE") or l:find("wax done") or l:find("team:") then logs[#logs+1] = l:sub(1, 140) end end
print(B.me, "glazed", TM.glazed, "finished", TM.finished, "switches", TM.switches, "\nEVENTS\n" .. table.concat(ev, "\n"):sub(1, 3500), "\nLOG\n" .. table.concat(logs, "\n"):sub(1, 2500))
