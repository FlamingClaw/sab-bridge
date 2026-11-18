--id:1794967817017
local B = ...
local SAB = getgenv().SAB
local TM, PX, CFG = SAB.TM, SAB.PX, SAB.CFG
local t0 = os.clock()
local first = TM.list and TM.list[1]
if not first then print("no waxes") return end
local st, id = first.st, first.id
print("watching station", st.Name, "id", id, "left", TM.clock(first.ends - PX.srv()))
local nLog0 = #SAB.logAll
local events, last = {}, ""
while os.clock() - t0 < 3400 do
  local l = TM.left(st)
  local cur = TM.current()
  local s = ("team=%s want=%s glazeFor=%s"):format(cur, tostring(TM.want), TM.glazeFor and TM.glazeFor.st.Name or "-")
  if s ~= last then events[#events+1] = ("%s left=%s %s tgOn=%s"):format(os.date("%H:%M:%S"), tostring(l), s, tostring(st.SquishyPlaceHolder.TimerGui.Enabled)) last = s end
  if st:GetAttribute("PourId") ~= id then events[#events+1] = os.date("%H:%M:%S") .. " station cleared" task.wait(8) break end
  task.wait((l and l < 120) and 0.5 or 10)
end
print(table.concat(events, "\n"))
print("finished", TM.finished, "glazed", TM.glazed, "switches", TM.switches)
for i = nLog0 + 1, #SAB.logAll do print(SAB.logAll[i]) end
