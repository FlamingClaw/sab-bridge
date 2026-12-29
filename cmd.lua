--id:1798523850725
--to:o_oFlame3
local S,T=getgenv().SAB,getgenv().SAB_TEAM local TM=S.TM
local D=T.dw local n=0 for _ in pairs(D.ids or {}) do n=n+1 end
print("##",B.me,"v",T.VERSION or T.version,"dw.on",D.on,"share",D.share,"n",D.n,"base",D.base,"why",D.why,"msg",D.msg,"seen",D.seen,"ids",n,"err",D.err,"dm",T.dm.on,"hook",S.HX._dwT==T,"cur",TM.cur,"want",TM.want,"finished",TM.finished,"tier",D.tier,"paused",T.paused,"mode",T.mode)
local ws=S.S.plot.WaxStations for _,s in ipairs(ws:GetChildren()) do local nm=s:GetAttribute("HasSquishy") and T.waxName(s) if nm then print("  ",s.Name,nm,"derby",T.isDerbyWax(nm),"id known",D.ids[tostring(s:GetAttribute("PourId") or "")]~=nil,"left",TM.left(s)) end end
local r=game.ReplicatedStorage.Remotes.EditStack local ok,v=pcall(function() return r:InvokeServer("State",nil) end) local st=ok and v.state or {} local c={} for _,e in ipairs(st.stored or {}) do local k=tostring(e.name).."|"..tostring(e.glaze or "") c[k]=(c[k] or 0)+1 end for k,x in pairs(c) do print("   stored",k,x) end
local e=(st.entries or {})[1] or {} local o={} for k,x in pairs(e) do o[#o+1]=k.."="..tostring(x):sub(1,40) end print("   entry",table.concat(o," "))
local g=0 local t0=os.clock() local w={} while os.clock()-t0<60 do w[TM.cur or "?"]=(w[TM.cur or "?"] or 0)+1 task.wait(0.5) end for k,x in pairs(w) do print("   60 s:",k,x/2) end
for _,x in ipairs(S.logAll or {}) do x=tostring(x) if x:find("wax done") or x:find("team: glaze") or x:find("DERBY") or x:find("loaded") or x:find("TEAM") then print("   "..x:sub(1,150)) end end
