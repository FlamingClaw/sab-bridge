--id:1798527897922
--to:o_oFlame3
if getgenv().SAB_TEAM.role~="main" then return end
writefile("SAB/closer/close_3080.txt",("pid=3080\nacct=trashgame6o9\nt=%d\nwhy=stuck at Join Error 529 (asked by the user)\n"):format(os.time()))
task.wait(9) local ok,b=pcall(readfile,"SAB/closer/log.txt") print(tostring(b):sub(-260)) print("request file left:",tostring(isfile("SAB/closer/close_3080.txt")))
