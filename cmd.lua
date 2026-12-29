--id:1798522486992
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
-- read only: 1 look every 0.5 s for DUR s; transitions printed, 1 s stats
local DUR=150
local S,T=getgenv().SAB,getgenv().SAB_TEAM local LP=game.Players.LocalPlayer local TM,FU,PX=S.TM,S.FU,S.PX
local WS=workspace local t0=os.clock()
local sw0=TM.switches local log={} local function L(s) log[#log+1]=string.format("%s +%.1f %s",os.date("%M:%S"),os.clock()-t0,s) end
local function gifts() local g={} for line in tostring(LP:GetAttribute("GuildPetGifts") or ""):gmatch("[^\n]+") do local k,v,n,p=line:match("^social(%a+)|([%d%.]+)|([^|]*)|(.*)$") if k then g[k]=n end end return g end
local lastCur,lastWant,lastEq,lastE,lastBad=nil,nil,nil,nil,nil
local curAt=os.clock() local stay={} local cnt={} local n=0
local noWax,noLuck,noInc,both,mism,sinceBad=0,0,0,0,0,nil
local calls0={} local st={} local ws=S.plot and S.plot:FindFirstChild("WaxStations")
local function stations() local o={} for _,s in ipairs(ws and ws:GetChildren() or {}) do o[s]=s:GetAttribute("HasSquishy") and s:GetAttribute("PourId") or false end return o end
local prev=stations()
while os.clock()-t0<DUR do
 n=n+1
 local d=PX.data() or {} local by={} for _,p in ipairs(d.pets or {}) do by[tostring(p.id)]=p end
 local e={} local hasE=false for _,id in ipairs(d.equipped or {}) do local p=by[tostring(id)] local nm=p and p.name or "?" e[#e+1]=nm:sub(1,6) if nm=="Elephant" then hasE=true end end table.sort(e) local eq=table.concat(e,"+")
 local cur,want=TM.current(d,TM.want~="" and TM.want or nil),TM.want
 local sx,li,lu=tonumber(LP:GetAttribute("PetSocialWax")) or 0,tonumber(LP:GetAttribute("PetSocialIncome")) or 0,tonumber(LP:GetAttribute("PetSocialLuck")) or 0
 local g=gifts()
 if cur~=lastCur or eq~=lastEq then if lastCur then stay[#stay+1]=string.format("%s %.1fs",lastCur=="" and "-" or lastCur,os.clock()-curAt) end L("ON "..(cur=="" and "(none)" or cur).." want "..tostring(want).." ["..eq.."]"..(TM.editing and " EDITING" or "")..(TM.placing and " placing" or "")) lastCur,lastEq,curAt=cur,eq,os.clock() end
 if want~=cur then mism=mism+1 end
 if sx<=0 then noWax=noWax+1 end if li<=0 then noInc=noInc+1 end if lu<=0 then noLuck=noLuck+1 end
 local gs=(g.Wax or "-").."/"..(g.Income or "-").."/"..(g.Luck or "-") local key=string.format("wax %.2f inc %.2f luck %.1f gifts %s",sx,li,lu,gs)
 if key~=lastE then L("  SHARED "..key..(hasE and " ownE" or "")) lastE=key end
 if hasE then cnt.E=(cnt.E or 0)+1 if g.Wax then both=both+1 end end
 local nowS=stations()
 for s,id in pairs(nowS) do if id~=prev[s] then
   if id then local ev=string.format("  PLACED st %s cur %s hs %s socHS %s socWax %.2f long %s",s.Name,cur,tostring(LP:GetAttribute("PetHeadStart")),tostring(LP:GetAttribute("PetSocialHeadStart")),sx,tostring(s:GetAttribute("PourLong"))) L(ev) else L("  FINISHED st "..s.Name.." cur "..cur.." want "..tostring(want).." glaze "..tostring(LP:GetAttribute("PetGlazeBonus")).." socWax "..string.format("%.2f",sx)) end end end
 prev=nowS
 task.wait(0.5)
end
print("##",B.me,"samples",n,"switches",TM.switches-sw0,"mismatch",mism,"noWax",noWax,"noIncome",noInc,"noLuck",noLuck,"wore Elephant",cnt.E or 0,"own+gift both",both,"editing",TM.editing,"built",FU.buildMsg,"builds",FU.builds)
print("stay",table.concat(stay," | "))
for i,l in ipairs(log) do if i<=110 then print(l) end end if #log>110 then print("... "..#log.." lines") end
