--id:1798320000039
--to:o_oFlame3,FlamedYou2,PINKYSAYSG
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer local y={} for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do local p=st:GetPivot().Position local k=math.floor(p.Y/3+0.5)*3 y[k]=(y[k] or 0)+1 end local o={} for k,n in pairs(y) do o[#o+1]=("height %d: %d"):format(k,n) end table.sort(o) print(B.me,"stations by floor",table.concat(o," | "))
