--id:1798115066719
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local LP=game.Players.LocalPlayer local H=game:GetService("HttpService")
local SAB,T=getgenv().SAB,getgenv().SAB_TEAM local C=SAB.CFG
local d=SAB.PX.data() or {} local by={} for _,p in ipairs(d.pets or {}) do by[tostring(p.id)]=(p.variant or "").." "..p.name end
local function nm(l) local o={} for _,i in ipairs(l or {}) do o[#o+1]=by[tostring(i)] or "?" end return table.concat(o,"+") end
local out={worn=nm(d.equipped),slots=d.slots,farm=C.TeamFarm,full=C.TeamFull,glaze=C.TeamGlaze,wax=C.TeamWax,cur=SAB.TM.current and SAB.TM.current(),teams={},at={},eagles=0,dream=T.derbyTeamOn and T.derbyTeamOn()}
for _,t in ipairs(d.teams or {}) do out.teams[tostring(t.name)]=nm(t.pets) end
for _,p in ipairs(d.pets or {}) do if p.name=="Eagle" then out.eagles=out.eagles+1 end end
for k,v in pairs(LP:GetAttributes()) do if (k:find("^Pet") and (k:find("Find") or k:find("Luck") or k:find("Extra") or k:find("Roll") or k:find("Income") or k:find("Wax"))) or k:find("Luck") then out.at[k]=v end end
local pr=getgenv().BUTTER_PROBE out.dur=pr and pr.dur out.n=pr and pr.n out.S=pr and pr.rar.Sleepover out.but=pr and pr.but out.gold=pr and pr.gold
out.placed=SAB.S.placed out.bought=SAB.S.bought out.free=0 for _,x in ipairs(SAB.S.plot.WaxStations:GetChildren()) do if x:GetAttribute("HasSquishy")~=true then out.free=out.free+1 end end
out.gifts=T.gifts
print(H:JSONEncode(out))
