--id:1798925797667
--to:o_oFlame3,FlamedYou2,PINKYSAYSG
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local function dumpf(list,tag,pat,n) local o={} for _,l in ipairs(list or {}) do l=tostring(type(l)=="table" and (l.text or l[2] or l[1]) or l) local hit=false for _,p in ipairs(pat) do if l:find(p) then hit=true end end if hit then o[#o+1]=l end end print(B.me,tag,#o) for i=math.max(1,#o-n),#o do print("   ",o[i]:sub(1,190)) end end
local lg=S.logAll or {} print(B.me,os.date("%H:%M:%S"),"logAll",#lg,tostring(lg[1]):sub(1,60))
dumpf(lg,"CH",{"Banana"},14) dumpf(T.log,"TEAM",{"Banana","bananasplit","inish","best butter","stack"},16)
local h=T.hist and T.hist.list or {} local o={} for i=math.max(1,#h-25),#h do local s=h[i] o[#o+1]=os.date("%H:%M",s.t).." "..("%.2g"):format(s.inc or 0).." d"..tostring(s.dpts) end for i=1,#o,9 do print("  H",table.concat(o," | ",i,math.min(i+8,#o))) end
