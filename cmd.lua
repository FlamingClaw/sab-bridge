--id:1798155858466
--to:trashgame6o9
local LP=game.Players.LocalPlayer local n,vis=0,0
local plot for _,p in ipairs(workspace:GetDescendants()) do if p.Name=="GlazeAheadGui" then n=n+1
  local on=p:IsA("BillboardGui") and p.Enabled local t={} for _,d in ipairs(p:GetDescendants()) do if d:IsA("TextLabel") then t[#t+1]=d.Text elseif d:IsA("ImageLabel") then t[#t+1]="img" end end
  if n<=14 then local a={} for k,v in pairs(p:GetAttributes()) do a[#a+1]=k.."="..tostring(v) end local st=p.Parent local sa={} for k,v in pairs(st:GetAttributes()) do sa[#sa+1]=k.."="..tostring(v) end print("  ",p:GetFullName():sub(11,120),"enabled",tostring(on),table.concat(t,"/"),table.concat(a," "),"| st:",table.concat(sa," "):sub(1,300)) end end end
print(B.me,"GlazeAheadGui count",n)
