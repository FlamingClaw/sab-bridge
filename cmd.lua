--id:1798203654621
--to:all
local G=getgenv() local D=G.DEADW.d D.hist={D.hist[1]} D.done=nil
task.spawn(function() local ok,r=pcall(D.pass) if ok then D.hist[#D.hist+1]=r else D.err=r end D.done=true end)
local M=G.MEMT print(B.me,"ok")
