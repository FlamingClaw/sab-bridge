--id:1798323354016
--to:all
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local d=S.PX.data() local by={} for _,p in ipairs(d.pets or {}) do by[tostring(p.id)]=p end
local function nm(id) local p=by[tostring(id)] return p and ((p.variant or "").." "..tostring(p.name)) or "?" end
print(B.me,"v",T.version,"slots",d.slots,"cur",S.TM.cur,"want",S.TM.want,"sw",S.TM.switches,"full",T.full,"cfg",S.CFG.TeamNormal,S.CFG.TeamFull,S.CFG.TeamGlaze,S.CFG.TeamWax,"FarmSpeed",S.CFG.FarmSpeed)
local e={} for _,id in ipairs(d.equipped or {}) do e[#e+1]=nm(id) end print("  on:",table.concat(e," + "))
for _,t in ipairs(d.teams or {}) do local o={} for _,id in ipairs(t.pets or {}) do o[#o+1]=nm(id) end print("  team",t.name,table.concat(o," + ")) end
local c={} for _,p in ipairs(d.pets or {}) do local k=(p.variant or "").." "..p.name c[k]=(c[k] or 0)+1 end local o={} for k,n in pairs(c) do if k:find("Huge") or k:find("Goat") or k:find("Polar") or k:find("Tricer") or k:find("Snail") or k:find("Eleph") then o[#o+1]=k.."x"..n end end table.sort(o) print("  own",table.concat(o,", "))
print("  gifts",(tostring(LP:GetAttribute("GuildPetGifts")):gsub("\n"," ; ")))
print("  shr",T.shr.sig) for k,x in pairs(T.shr.seen) do print("    seen",k,x.v,("%.0fs ago"):format(os.clock()-x.at)) end
local a={} for k,v in pairs(LP:GetAttributes()) do if (k:find("^Pet") or k:find("^GuildUp") or k:find("Wax")) and v~=0 and v~="" and v~=false and #tostring(v)<60 then a[#a+1]=k.."="..tostring(v) end end table.sort(a) print("  attrs",table.concat(a," "))
local n=0 local now=workspace:GetServerTimeNow()
for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do if st:GetAttribute("HasSquishy") then n=n+1 local q=T.waxName(st) local i=q and require(game.ReplicatedStorage.Modules.SquishyInfo)[q]
 local l=S.TM.left(st) local h=0 for _ in tostring(st:GetAttribute("Helpers") or ""):gmatch("%d+") do h=h+1 end
 print(("   st %s %s base %s left %s end %+.0f long %s full %s helps %d id %s"):format(st.Name,tostring(q),tostring(i and i.waxDuration),tostring(l),(st:GetAttribute("PourEnd") or 0)-now,tostring(st:GetAttribute("PourLong")),tostring(st:GetAttribute("PourFull")),h,tostring(st:GetAttribute("PourId")):sub(1,8))) end end
if n>0 then local x={} for k,v in pairs(S.S.plot.WaxStations:GetChildren()[1]:GetAttributes()) do x[#x+1]=k.."="..tostring(v):sub(1,30) end print("  st attrs",table.concat(x," ")) end
