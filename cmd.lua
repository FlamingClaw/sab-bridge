--id:1798115034609
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM local o={} local function p(...) local t={...} for i=1,select("#",...) do t[i]=tostring(t[i]) end o[#o+1]=table.concat(t," ") end
local ok,b=pcall(readfile,"SAB/configs/acct_"..B.me..".txt") local keep={} for l in tostring(ok and b or ""):gmatch("[^\n]+") do if l:match("^N|") or l:match("^B|") or l:match("^T|") or l:match("^K|") or l:match("^S|rules") or l:match("^S|stop") then keep[#keep+1]=l end end p("CFGFILE",table.concat(keep,";"))
p("autoload",select(2,pcall(readfile,"SAB/autoload_"..B.me..".txt")))
if B.me=="o_oFlame3" then local ok,r=pcall(function() return game:HttpGet("https://api.github.com/rate_limit?t="..os.time()) end) p("rate",tostring(r):match('"core":(%b{})') or tostring(r):sub(1,200)) end
p("mode",T.mode,"tick",math.floor(os.clock()-T.tickAt),"gifts",T.gifts,"fill",T.fill and T.fill.best,"free",(LP and 0) or (24-(game.Players.LocalPlayer:GetAttribute("WaxingCount") or 0)),"held",game.Players.LocalPlayer:GetAttribute("SquishyEquipped"),"HideHud",SAB.CFG.HideHud,"crateOn",SAB.CRATE and SAB.CRATE.on,"waiting",SAB.CRATE and SAB.CRATE.waiting,"NoWax",SAB.CFG.NoWax)
for i=math.max(1,#T.log-7),#T.log do p("L",T.log[i]) end
local n={} for _,x in ipairs(SAB.logAll or {}) do local k=x:sub(10):gsub("%d+","#"):gsub("%$[%w%.#]+","$"):sub(1,70) n[k]=(n[k] or 0)+1 end local a={} for k,v in pairs(n) do if v>=4 then a[#a+1]=v.."x "..k end end table.sort(a) p("REP",table.concat(a," | "))
for _,x in ipairs(SAB.logAll or {}) do local l=x:lower() if l:find("err") or l:find("fail") or l:find("could not") or l:find("stopped") or l:find("not found") or l:find("did not") or l:find("stuck") then p("E",x:sub(1,170)) end end
print(B.me,"\n"..table.concat(o,"\n"))
