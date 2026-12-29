--id:1798522253896
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o,trashgame6o9
local S,T=getgenv().SAB,getgenv().SAB_TEAM local LP=game.Players.LocalPlayer
local d=S.PX.data() or {} local by={} for _,p in ipairs(d.pets or {}) do by[tostring(p.id)]=p end
local function nm(p) return p and ((p.variant and p.variant~="" and p.variant.." " or "")..tostring(p.name)) or "?" end
print("##",B.me,os.date("%H:%M:%S"),"v",T.version,"slots",d.slots,"full",tostring(T.full),"pets",#(d.pets or {}))
local e={} for _,id in ipairs(d.equipped or {}) do e[#e+1]=nm(by[tostring(id)]) end print(" worn:",table.concat(e,", "))
local C=getgenv().SAB.CFG or {} 
for _,t in ipairs(d.teams or {}) do local n={} for _,id in ipairs(t.pets or {}) do n[#n+1]=nm(by[tostring(id)]) end print(" team",t.name,":",table.concat(n,", ")) end
local own={} for _,p in ipairs(d.pets or {}) do local n=nm(p) own[n]=(own[n] or 0)+1 end local L={} for n,c in pairs(own) do L[#L+1]=n.." x"..c end table.sort(L) print(" own:",table.concat(L,", "))
local a={} for k,v in pairs(LP:GetAttributes()) do k=tostring(k) if k:find("Pet") or k:find("Wax") or k:find("GuildUp") or k:find("GuildPerk") or k:find("Speed") or k:find("Luck") or k:find("Roll") then a[#a+1]=k.."="..tostring(v):gsub("\n"," ; "):sub(1,160) end end table.sort(a) print(" attr:",table.concat(a," "))
print(" shr:",T.shr and T.shr.sig, "| snail",tostring(T.lm and T.lm.on),"findsShort",tostring(T.findsShort and T.findsShort()),"dw n",T.dw and tostring(T.dw.n),"base",T.dw and tostring(T.dw.base),T.dw and tostring(T.dw.msg))
local n=0 for _,st in ipairs(LP:GetAttribute("x") and {} or (function() for _,P in ipairs(workspace.Plots:GetChildren()) do local w=P:FindFirstChild("WaxStations") if w then for _,s in ipairs(w:GetChildren()) do if s:GetAttribute("PourOwner")==LP.UserId then return w:GetChildren() end end end end return {} end)()) do n=n+1 if n<=2 then local x={} for k,v in pairs(st:GetAttributes()) do x[#x+1]=k.."="..tostring(v):sub(1,50) end table.sort(x) print("  st",st.Name,table.concat(x," ")) end end
print(" now",workspace:GetServerTimeNow())
