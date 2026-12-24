--id:1798114223223
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local CFG,S=SAB.CFG,SAB.S local LP=game.Players.LocalPlayer
local o={}
local function p(s) o[#o+1]=s end
p(("now=%s os=%d v=%s churn=%s place=%s job=%s ver=%s upt=%d"):format(os.date("%m-%d %H:%M:%S"),os.time(),tostring(T.version),tostring(SAB.VERSION or S.version),game.PlaceId,game.JobId:sub(1,8),game.PlaceVersion,workspace.DistributedGameTime))
p("boot="..tostring(G.SAB_ALT_BOOT).." ref="..tostring(G.SAB_ALT_REF).." loops="..tostring(G.SAB_ALT_LOOP).." alive="..tostring(T.alive).." running="..tostring(S.running).." reason="..tostring(S.reason).." step="..tostring(T.stepName).." tickAge="..(T.tickAt and math.floor(os.clock()-T.tickAt) or "?").." mode="..tostring(T.mode).." srv="..tostring(T.serverKind and T.serverKind()).." BEST="..tostring(T.BEST).." rar="..tostring(T.BESTRAR))
local ks={} for k in pairs(CFG) do ks[#ks+1]=tostring(k) end table.sort(ks)
local L={} for _,k in ipairs(ks) do local v=CFG[k] if type(v)=="table" then local t={} for a,b in pairs(v) do if b then t[#t+1]=tostring(a)..(type(b)=="table" and "{}" or b==true and "" or "="..tostring(b)) end end table.sort(t) v="{"..#t..":"..table.concat(t,","):sub(1,600).."}" end L[#L+1]=k.."="..tostring(v) end
p("CFG "..table.concat(L," ; "))
local gk={} for k,v in pairs(G) do if type(k)=="string" and k:sub(1,4)=="SAB_" then gk[#gk+1]=k.."="..(type(v)=="table" and "tbl" or tostring(v):sub(1,40)) end end table.sort(gk) p("G "..table.concat(gk," ; "))
local at=LP:GetAttributes() local al={} for k,v in pairs(at) do al[#al+1]=k.."="..tostring(v):sub(1,90) end table.sort(al) p("ATTR "..table.concat(al," ; "))
p("NR n="..tostring(G.SAB_NOROBUX and G.SAB_NOROBUX.n).." last="..tostring(G.SAB_NOROBUX and G.SAB_NOROBUX.last))
local app=game:GetService("CoreGui"):FindFirstChild("PurchasePromptApp") p("app="..tostring(app and app.Enabled).." hideErr="..tostring(S.hideErr))
B.post("info",table.concat(o,"\n"))
B.post("tlog",table.concat(T.log,"\n"))
B.post("clog",table.concat(SAB.logAll or {},"\n"))
print(B.me,"ok",#T.log,#(SAB.logAll or {}))
if B.me=="o_oFlame3" then
 local f={} for _,x in ipairs(listfiles("SAB/team")) do local ok,b=pcall(readfile,x) f[#f+1]="## "..x.." len="..(ok and #b or -1).."\n"..(ok and b:sub(1,1800) or "") end
 for _,d in ipairs({"SAB","SAB/team_asks","SAB/configs"}) do local ok,l=pcall(listfiles,d) f[#f+1]="DIR "..d..": "..(ok and table.concat(l," , "):sub(1,3000) or tostring(l)) end
 B.post("files",table.concat(f,"\n"))
end
