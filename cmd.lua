--id:1798925678731
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local T,S=getgenv().SAB_TEAM,getgenv().SAB
local o={}
local function p(...) local t={} for i=1,select("#",...) do t[i]=tostring((select(i,...))) end o[#o+1]=table.concat(t," ") end
local SI=require(RS.Modules.SquishyInfo)
p(LP.Name,"place",game.PlaceVersion,"v",T.VERSION or T.version or T.VER,"time",os.date("!%H:%M:%S"),"BEST",T.BEST,T.BESTRAR,"tierRank",T.tierRank,"tierAt",T.tierAt,"new",T.tierNew,"locked",T.tierLocked(),"gated",T.gated,"LuckRange",LP:GetAttribute("LuckRange"))
p("full",T.full,"role",T.role,"mode",T.mode)
local F=T.fill p("fill best",F.best,"cap",F.cap,"inStack",F.inStack,"entries",F.entries,"glazed",F.glazed,"plain",F.plain)
p("dw n",T.dw.n,"on",T.dw.on,"want",T.dw.want,"share",T.dw.share,"base",T.dw.base,"msg",T.dw.msg) 
p("sharefile",(pcall(readfile,"SAB/team_derbyshare.txt") and readfile("SAB/team_derbyshare.txt")))
p("fx",T.fx and T.fx.short,T.fx and T.fx.n) p("paused",T.paused,"newButters",(function() local t={} for k in pairs(T.newButters) do t[#t+1]=k end return table.concat(t,",") end)())
p("clan texts",table.concat(T.clan.texts or {}," | "),"lane",T.ql.msg)
local need={} for k in pairs(S.IX.need or {}) do need[#need+1]=k end p("IXneed",table.concat(need,","))
local tg={} for k in pairs(S.CFG.Targets) do tg[#tg+1]=k end p("targets",table.concat(tg,","))
local w={} for k in pairs(type(S.CFG.WaxOk)=="table" and S.CFG.WaxOk or {}) do w[#w+1]=k end p("waxok",table.concat(w,","),"nowax",S.CFG.NoWax,"autoidx",S.CFG.AutoIndex,"BestCrate",S.CFG.BestCrate)
local lim={} for k in pairs(T.LIMITED) do lim[#lim+1]=k end p("LIM",#lim,table.concat(lim,","))
local free,real=T.freeStations() p("free",free,real,"stations",LP:GetAttribute("WaxStations"),"hand",LP:GetAttribute("SquishyEquipped"),"income",LP:GetAttribute("Income") or LP:GetAttribute("MoneyPerSecond"))
local c={} for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do if st:GetAttribute("HasSquishy") then local nm="?" for _,d in ipairs(st:GetDescendants()) do if d:IsA("Model") and SI[d.Name] then nm=d.Name break end end c[nm]=(c[nm] or 0)+1 end end
local x={} for k,v in pairs(c) do x[#x+1]=k.."="..v end p("waxing",table.concat(x,","))
local ok,v=pcall(function() return RS.Remotes.EditStack:InvokeServer("State",nil) end)
local st=ok and type(v)=="table" and v.state if st then local c={} for _,e in ipairs(st.entries) do local k=e.name..((e.glaze and e.glaze~="") and "*" or "") c[k]=(c[k] or 0)+1 end local x={} for k,n in pairs(c) do x[#x+1]=k.."="..n end p("stack",#st.entries,st.capacity,table.concat(x,","))
 local ks={} for k,v in pairs(st) do ks[#ks+1]=k..":"..(type(v)=="table" and "#"..#v or tostring(v)) end p("statekeys",table.concat(ks," ")) end
p("errs",#T.errs,T.errLast)
p("stats",T.gifts,T.toMain)
print(table.concat(o,"\n")) return table.concat(o,"\n")
