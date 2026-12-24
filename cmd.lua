--id:1798114632349
--to:o_oFlame3,FlamedYou2
local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local S=SAB.S local LP=game.Players.LocalPlayer
local o={} local function p(...) local t={...} for i=1,select("#",...) do t[i]=tostring(t[i]) end o[#o+1]=table.concat(t," ") end
local MPS=game:GetService("MarketplaceService")
local function lst(sig,n) local ok,cs=pcall(getconnections,sig) if not ok then p(n,"ERR",cs) return end local t={} for _,c in ipairs(cs) do local f; pcall(function() f=c.Function end) local s,l="?","?" if f then pcall(function() s=debug.info(f,"s") l=debug.info(f,"l") end) end t[#t+1]=tostring(s):sub(1,70)..":"..tostring(l).."/en="..tostring(c.Enabled) end p(n,#cs,table.concat(t," | ")) end
for _,ev in ipairs({"PromptProductPurchaseRequested","PromptGamePassPurchaseRequested","PromptPurchaseRequested","PromptBundlePurchaseRequested","PromptPremiumPurchaseRequested","PromptPurchaseRequestedV2","PromptRobloxPurchaseRequested"}) do local ok,sig=pcall(function() return MPS[ev] end) if ok then lst(sig,ev) else p(ev,"noaccess",sig) end end
lst(LP.Idled,"Idled") lst(LP:GetAttributeChangedSignal("SquishyEquipped"),"Equipped")
p("ident",getthreadidentity and getthreadidentity() or (getidentity and getidentity()),"hookmm",type(hookmetamethod),"gnm",type(getnamecallmethod),"exec",identifyexecutor and identifyexecutor())
p("Sconns",type(S.conns)=="table" and #S.conns,"NR",G.SAB_NOROBUX and G.SAB_NOROBUX.n,"NC",type(G.SAB_NC))
if type(S.conns)=="table" then local n=0 for _,c in ipairs(S.conns) do local ok,x=pcall(function() return c.Connected end) if ok and x then n=n+1 end end p("connected",n) end
local names={} for k,v in pairs(S) do if type(v)=="table" and #v>0 and typeof(v[1])=="RBXScriptConnection" then names[#names+1]=k.."="..#v end end p("connlists",table.concat(names,","))
p("wrap",T.wrap.msg,T.wrap.done,"adv",T.adv.msg,"mode",T.mode)
print(B.me,"\n"..table.concat(o,"\n"))
