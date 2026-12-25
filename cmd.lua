--id:1798203028345
--to:Lightning_God121
local o=getgenv().DOBS
local out={}
for i,r in ipairs(o.rows) do out[#out+1]=r end
local S=getgenv().SAB.S
local T=getgenv().SAB_TEAM
local LP=game.Players.LocalPlayer
-- full wax attributes of one busy station of everyone + butter names
for _,p in ipairs(S.plot.Parent:GetChildren()) do local ws=p:FindFirstChild("WaxStations")
 for _,st in ipairs(ws and ws:GetChildren() or {}) do if st:GetAttribute("HasSquishy") then
  local a={} for k,v in pairs(st:GetAttributes()) do a[#a+1]=k.."="..tostring(v) end
  local ph=st:FindFirstChild("SquishyPlaceHolder") local nm="" 
  for _,c in ipairs(st:GetChildren()) do nm=nm..c.Name.."/" end
  if ph then for _,c in ipairs(ph:GetChildren()) do nm=nm.."ph:"..c.Name.."/" end for k,v in pairs(ph:GetAttributes()) do nm=nm..k.."="..tostring(v).." " end end
  out[#out+1]=p.Name.." "..st.Name.." "..table.concat(a,"; ").." >> "..nm
 end end end
local a={} for k,v in pairs(LP:GetAttributes()) do a[#a+1]=k.."="..tostring(v) end table.sort(a)
out[#out+1]="LP "..table.concat(a,"; ")
out[#out+1]="fill "..tostring(T.fill and T.fill.best).."/"..tostring(T.fill and T.fill.cap).." full="..tostring(T.full).." glazeHere="..tostring(T.glazeHere).." step "..tostring(T.stepName).." mode "..tostring(T.mode)
B.post("derby3.txt",table.concat(out,"\n"))
print("ok")
