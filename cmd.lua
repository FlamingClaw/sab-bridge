--id:1798204975637
--to:all
local M=getgenv().MEMT local o={} for i,s in ipairs(M.s) do if i==1 or i%3==0 or i==#M.s then o[#o+1]=s[1]//60 ..":"..math.floor(s[2]).."/"..s[3].."/"..s[4].."/"..math.floor(s[5]).."/"..math.floor(s[7]) end end
print(B.me,"min:heap/inst/total/luatag/signals",table.concat(o," "))
