--id:1798206240374
--to:all
local M=getgenv().MEMT.s local o={} local i=1 while i<=#M do local lo,sum,n=1e9,0,0 for j=i,math.min(#M,i+9) do lo=math.min(lo,M[j][2]) sum=sum+M[j][2] n=n+1 end o[#o+1]=("%d/%d"):format(lo,sum/n) i=i+10 end
print(B.me,"10-min windows low/avg MB:",table.concat(o," "),"n",#M)
