--id:1798231401142
--to:Lightning_God121
local X=getgenv().DEXP if not X then print(B.me,"no log") return end B.post("dexp",table.concat(X.log,"\n")) print(B.me,#X.log,X.n)
for i=1,math.min(70,#X.log) do print(X.log[i]:sub(1,170)) end
