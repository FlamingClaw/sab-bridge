--id:1795717774337
--to:all
local SAB, T = getgenv().SAB, getgenv().SAB_TEAM
pcall(SAB.QX.refresh)
print(B.me, "QX:", SAB.QX.msg:sub(1, 200), "| pullLeft", SAB.QX.pullLeft, "| team:", T.mode, "| lim:", T.lim.msg, "| robux", (getgenv().SAB_NOROBUX or {}).last)
