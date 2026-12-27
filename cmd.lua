--id:1798408096657
--to:all
local G=getgenv() local T,LP,S=G.SAB_TEAM,game.Players.LocalPlayer,G.SAB
print("==",B.me,os.date("%H:%M:%S"),"placed",T.dw.placed,"helped",T.dw.helped,"tier",T.dw.tier,"dw",T.dw.live.."/"..T.dw.n,"errs",#(T.errs or {}),"FN",T.fill.best,T.fill.inStack,T.fill.glazed,"finished",S.TM.finished,"glazed",S.TM.glazed,"robux",G.SAB_NOROBUX.n,"dpts",T.clan.derbyMine)
if T.role=="main" then
 -- unhelped length of new waxes, read as they start (no input, reading only)
 local seen={} local ws=S.S.plot.WaxStations for _,st in ipairs(ws:GetChildren()) do seen[tostring(st:GetAttribute("PourId"))]=true end
 local t0=os.clock() while os.clock()-t0<100 do for _,st in ipairs(ws:GetChildren()) do local id=tostring(st:GetAttribute("PourId")) if st:GetAttribute("HasSquishy") and not seen[id] and T.waxName(st) then seen[id]=true print("NEW",T.waxName(st),"secs",math.floor(st:GetAttribute("PourEnd")-workspace:GetServerTimeNow()),"long",tostring(st:GetAttribute("PourLong")),"helpers",tostring(st:GetAttribute("Helpers")),"team",S.TM.cur) end end task.wait(0.2) end
 local g=LP.PlayerGui.MainGui.ClansGui print("ClansGui",g.Visible)
end
