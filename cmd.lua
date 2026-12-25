--id:1798206603356
--to:all
local G=getgenv() local M=G.MEMT local s=M and M.snap() if M then M.stop=true end
for _,k in ipairs({"MEMT","MEMPULL","MEMROOT","DEADW","MEMPRUNE","MEMT2","MEMSHOW"}) do G[k]=nil end
print(B.me,"tracker stopped, heap",s and s[2],"inst",s and s[3],"signals",s and s[7])
