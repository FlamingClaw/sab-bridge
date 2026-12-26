--id:1798244840960
--to:FlamedYou2
local T=getgenv().SAB_TEAM print(#T.log) for i=math.max(1,#T.log-22),#T.log do print("  ",tostring(T.log[i]):sub(1,170)) end local S=getgenv().SAB local L=S.S.log or S.log or {} for i=math.max(1,#L-25),#L do print("  C",tostring(L[i]):sub(1,150)) end
