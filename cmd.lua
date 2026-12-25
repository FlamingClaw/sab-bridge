--id:1798204700804
--to:PINKYSAYSG
if B.me~="PINKYSAYSG" then return end local S=getgenv().MEMDROP print(table.concat(S.log,"\n")) print("now",S.tags(),S.done)
local M=getgenv().MEMSHOW print("shown",M.n,"default style",M.def,"per min",M.n/(os.clock()-M.t)*60)
