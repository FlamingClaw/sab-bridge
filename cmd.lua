--id:1797661130989
--to:trashgame6o9
local LS = game:GetService("LogService")
local rp = (getrenv and getrenv().print) or print
local seen = 0
local c = LS.MessageOut:Connect(function(m) if string.find(m, "COLOG", 1, true) then seen = seen + 1 end end)
rp("COLOG via getrenv print")
print("COLOG via probe print")
getgenv().print("COLOG via genv print")
warn("COLOG via warn")
task.wait(1)
c:Disconnect()
local hist, inHist = LS:GetLogHistory(), 0
for _, h in ipairs(hist) do if string.find(h.message, "COLOG", 1, true) or string.find(h.message, "COTEST", 1, true) then inHist = inHist + 1 end end
local nconn = "?"
pcall(function() nconn = #getconnections(LS.MessageOut) end)
print(B.me, "MessageOut fired", seen, "| history size", #hist, "| COLOG/COTEST in history", inHist, "| MessageOut conns", nconn,
  "| print==genv print", tostring(print == getgenv().print), "| renv print==genv print", tostring(getrenv().print == getgenv().print))
for i = math.max(1, #hist - 4), #hist do print(B.me, "  hist", string.sub(hist[i].message, 1, 120)) end
