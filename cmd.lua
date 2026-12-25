--id:1798204633783
--to:Lightning_God121
-- end of my test on Lightning_God121: no new Legendary waxes; the last ones are sold once finished, then all is cleared
local G=getgenv() local X,T,SAB=G.DWX,G.SAB_TEAM,G.SAB
X.stop=true
if G.DOBS then G.DOBS.id=nil end
if G.DPAD then for _,c in ipairs(G.DPAD.conns or {}) do pcall(function() c:Disconnect() end) end G.DPAD=nil end
if G.DEXP then G.DEXP.stop=true end
task.spawn(function()
 local t0=os.time()
 repeat task.wait(5) if G.SAB_TEAM~=T then return end pcall(T.derbyWaxScan) pcall(T.derbyWaxSell) until (T.dw.live==0 and os.time()-t0>90) or os.time()-t0>900
 for _=1,8 do task.wait(12) if G.SAB_TEAM~=T then return end T.dw.sellAt=0 pcall(T.derbyWaxSell) end
 G.DWDONE=os.time().." live "..T.dw.live.." placed "..T.dw.placed.." sold "..T.dw.sold.." "..X.inv()
 if G.SAB_TEAM==T then T.derbyWax,T.derbyWaxOn,T.derbyWaxScan,T.derbyWaxSell,T.derbyWaxExtra,T.dw,T.DW_KEYS,T.DW_N,T.DW_END=nil end
 G.DWX,G.DEXP,G.DOBS=nil,nil,nil
end)
task.wait(1)
local ks="" for k in pairs(SAB.CFG.Targets) do ks=ks..k.." " end
print(B.me,"stopping; targets now:",ks,"reserve flag",tostring(G.SAB_TEAM_DERBYWAX_RESERVE),"off flag",tostring(G.SAB_TEAM_DERBYWAX))
