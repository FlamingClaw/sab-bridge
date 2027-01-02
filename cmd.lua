--id:1798894711181
--to:all
local r=getgenv().RLM if not r then print(B.me,"none") return end
print(B.me,"done",tostring(r.done)) for _,x in ipairs(r.out) do print(x) end
