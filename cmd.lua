--id:1798536200483
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM if T.role=="main" then T.setReopen(true,6) print(B.me,"reopen limit GB",T.rc.gb) return end
local Q=T.ql task.wait(8) local n=0 for _ in pairs(Q.ids) do n=n+1 end local was=Q.spent Q.spent=math.min(Q.spent,n*1400+1400) Q.bad,Q.check,Q.said,Q.skipAt=0,nil,{}, {} T.qlSave() print(B.me,"books",math.floor(was),"->",Q.spent,"waxing",n)
