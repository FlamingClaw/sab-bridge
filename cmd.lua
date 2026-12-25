--id:1798202887181
--to:Lightning_God121
-- live wax picture of all six + obs rows
local P=game:GetService("Players")
local o=getgenv().DOBS
local out={}
for _,r in ipairs(o and o.rows or {}) do out[#out+1]=r end
local bases=workspace:FindFirstChild("Plots") or workspace:FindFirstChild("Bases")
local S=getgenv().SAB and getgenv().SAB.S
local cont=S and S.plot and S.plot.Parent
for _,p in ipairs(cont:GetChildren()) do
 local ws=p:FindFirstChild("WaxStations")
 if ws then
  local n,busy,long,full,hist,own,ends=0,0,0,0,{},nil,{}
  for _,st in ipairs(ws:GetChildren()) do n=n+1
   if st:GetAttribute("HasSquishy") then busy=busy+1 end
   if st:GetAttribute("PourLong")==true then long=long+1 end
   if st:GetAttribute("PourFull")==true then full=full+1 end
   own=own or st:GetAttribute("PourOwner")
   if st:GetAttribute("HasSquishy") then local h=0 for _ in tostring(st:GetAttribute("Helpers") or ""):gmatch("[^,%s]+") do h=h+1 end hist[h]=(hist[h] or 0)+1 ends[#ends+1]=math.floor(((tonumber(st:GetAttribute("PourEnd")) or 0)-os.time())/60) end
  end
  table.sort(ends)
  if busy>0 then local s="" for h,c in pairs(hist) do s=s..h.."h:"..c.." " end
  out[#out+1]=("%s own=%s st=%d busy=%d long=%d full=%d | %s | mins left %s"):format(p.Name,tostring(own),n,busy,long,full,s,table.concat(ends,",")) end
 end
end
local st=S.plot.WaxStations:GetChildren()[1]
local a="" for k,v in pairs(st:GetAttributes()) do a=a..k.."="..tostring(v).."; " end out[#out+1]=a
for _,p in ipairs(P:GetPlayers()) do out[#out+1]=p.Name.." "..p.UserId end
local HX=getgenv().SAB.HX
out[#out+1]="HX "..tostring(HX.msg).." n="..tostring(HX.n).." calls "..tostring(getgenv().SAB_TEAM.calls.msg).." all="..tostring(getgenv().SAB_TEAM.calls.helpedAll)
print(B.me,os.time(),"\n"..table.concat(out,"\n"))
