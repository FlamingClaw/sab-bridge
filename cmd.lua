--id:1798202811741
--to:o_oFlame3,Trashgame6o9o,trashgame6o9
local G=getgenv() local SAB,T,LP=G.SAB,G.SAB_TEAM,game.Players.LocalPlayer
local o={}
local function p(...) local t={} for _,x in ipairs({...}) do t[#t+1]=tostring(x) end o[#o+1]=table.concat(t," ") end
p(B.me,os.date("%H:%M:%S"),"v"..tostring(T.version),"GP",G.SAB_GLAZEPLACE,"cur",SAB.TM.cur,"want",SAB.TM.want,"sw",SAB.TM.switches,"fin",SAB.TM.finished,"gl",SAB.TM.glazed)
for k,v in pairs(LP:GetAttributes()) do local l=k:lower() if l:find("glaz") or l:find("wax") or l:find("reroll") or l:find("golden") then p(" A",k,v) end end
p(" teams",SAB.CFG.TeamNormal,"|",SAB.CFG.TeamFull,"|",SAB.CFG.TeamGlaze,"|",SAB.CFG.TeamWax)
local ws=SAB.S.plot and SAB.S.plot:FindFirstChild("WaxStations")
local n=0
for _,st in ipairs(ws and ws:GetChildren() or {}) do
  local ph=st:FindFirstChild("SquishyPlaceHolder")
  local a={} for k,v in pairs(st:GetAttributes()) do a[#a+1]=k.."="..tostring(v) end
  local h={}
  if ph then for k,v in pairs(ph:GetAttributes()) do h[#h+1]=k.."="..tostring(v) end
   for _,c in ipairs(ph:GetChildren()) do local s=c.Name..":"..c.ClassName
     if c:IsA("BillboardGui") then for _,d in ipairs(c:GetDescendants()) do if d:IsA("TextLabel") then s=s.."["..d.Text.."]" end end s=s..(c.Enabled and "+" or "-") end
     if c:IsA("Model") then for k,v in pairs(c:GetAttributes()) do s=s.."{"..k.."="..tostring(v).."}" end end
     h[#h+1]=s end end
  p(" ST",st.Name,table.concat(a,","),"PH",table.concat(h,","))
end
B.post("p1_"..B.me,table.concat(o,"\n"))
print(B.me,#o,"lines",o[1])
