--id:1798523044385
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
-- read only: 1 look every 0.5 s for DUR s; transitions printed, 1 s stats
local DUR=170
local S,T=getgenv().SAB,getgenv().SAB_TEAM local LP=game.Players.LocalPlayer local TM,FU,PX=S.TM,S.FU,S.PX
local WS=workspace local t0=os.clock()
local sw0=TM.switches local log={} local function L(s) log[#log+1]=string.format("%s +%.1f %s",os.date("%M:%S"),os.clock()-t0,s) end
local function gifts() local g={} for line in tostring(LP:GetAttribute("GuildPetGifts") or ""):gmatch("[^\n]+") do local k,v,n,p=line:match("^social(%a+)|([%d%.]+)|([^|]*)|(.*)$") if k then g[k]=n end end return g end
local lastCur,lastWant,lastEq,lastE,lastBad=nil,nil,nil,nil,nil
local curAt=os.clock() local stay={} local cnt={} local n=0
local noWax,noLuck,noInc,both,mism,sinceBad=0,0,0,0,0,nil
local calls0={} local st={} local ws=S.S.plot and S.S.plot:FindFirstChild("WaxStations")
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
 if (sx<=0)~=lastBad then L(sx<=0 and "  WAX BOOST OFF" or "  wax boost on") lastBad=(sx<=0) end if not g.Income and eq:find("Swan")==nil then cnt.noSwan=(cnt.noSwan or 0)+1 end if not g.Luck and eq:find("Goldfi")==nil then cnt.noGold=(cnt.noGold or 0)+1 end if TM.glazeFor or cur=="glaze" then cnt.gl=(cnt.gl or 0)+1 end
 if hasE then cnt.E=(cnt.E or 0)+1 if g.Wax then both=both+1 end end
 local nowS=stations()
 for s,id in pairs(nowS) do if id~=prev[s] then
   if id then local ev=string.format("  PLACED st %s cur %s hs %s socHS %s socWax %.2f long %s",s.Name,cur,tostring(LP:GetAttribute("PetHeadStart")),tostring(LP:GetAttribute("PetSocialHeadStart")),sx,tostring(s:GetAttribute("PourLong"))) L(ev) else L("  FINISHED st "..s.Name.." cur "..cur.." want "..tostring(want).." glaze "..tostring(LP:GetAttribute("PetGlazeBonus")).." socWax "..string.format("%.2f",sx)) end end end
 prev=nowS
 task.wait(0.25)
end
print("##",B.me,"samples",n,"switches",TM.switches-sw0,"mismatch",mism,"noWax",noWax,"noIncome",noInc,"noLuck",noLuck,"wore Elephant",cnt.E or 0,"own+gift both",both,"editing",TM.editing,"built",FU.buildMsg,"builds",FU.builds,"noSwan",cnt.noSwan or 0,"noGoldfish",cnt.noGold or 0,"glaze",cnt.gl or 0,"finished",TM.finished,"glazed",TM.glazed)
local pl,fi,plOff,fiOff,plWax=0,0,0,0,0 for _,l in ipairs(log) do if l:find("PLACED") then pl=pl+1 if l:find("socWax 0.00") then plOff=plOff+1 end if l:find("cur wax") then plWax=plWax+1 end elseif l:find("FINISHED") then fi=fi+1 if l:find("socWax 0.00") then fiOff=fiOff+1 end end end print("placed",pl,"with wax team",plWax,"without wax boost",plOff,"finished",fi,"without wax boost",fiOff)
local nx={} for i,w in ipairs(TM._origWaxes and TM._origWaxes() or {}) do if i<=6 then nx[#nx+1]=w.name:sub(1,14)..":"..math.floor(w.ends-workspace:GetServerTimeNow()).."s"..(w.long and "L" or "") end end print("next",table.concat(nx," ")," unhidden",#(TM.list or {}),TM.list and TM.list[1] and math.floor(TM.list[1].ends-workspace:GetServerTimeNow()))
print("stay",table.concat(stay," | "))
for i,l in ipairs(log) do if i<=75 then print(l) end end if #log>75 then print("... "..#log.." lines") end
