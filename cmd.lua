--id:1798231411935
--to:FlamedYou2
-- every wax in the server right now: base seconds, effective, long flag (read only)
local SI=require(game.ReplicatedStorage.Modules.SquishyInfo) local seen={}
for _,st in ipairs(workspace:GetDescendants()) do if st:GetAttribute("PourOwner") and st:GetAttribute("PourEnd") then local ph=st:FindFirstChild("SquishyPlaceHolder") local n for _,c in ipairs(ph and ph:GetChildren() or {}) do if SI[c.Name] then n=c.Name end end
 local k=tostring(st:GetAttribute("PourOwner")).."|"..tostring(n) .."|long="..tostring(st:GetAttribute("PourLong")).."|full="..tostring(st:GetAttribute("PourFull")) seen[k]=(seen[k] or 0)+1 if not B.shown then B.shown=true local a={} for x,y in pairs(st:GetAttributes()) do a[#a+1]=x.."="..tostring(y) end print("attrs",table.concat(a," ")) end end end
for k,v in pairs(seen) do print(k,v) end
