--id:1798522698421
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
-- read only: what other players' attributes show, the last log lines about teams, and the running waxes
local S,T=getgenv().SAB,getgenv().SAB_TEAM local LP=game.Players.LocalPlayer local TM=S.TM
print("##",B.me,"plot",S.plot and S.plot:GetFullName())
if T.role=="main" then for _,p in ipairs(game.Players:GetPlayers()) do local a={} for k,v in pairs(p:GetAttributes()) do k=tostring(k) if (k:find("^Pet") or k:find("Gift") or k:find("Social")) then a[#a+1]=k.."="..tostring(v):sub(1,24).."("..#tostring(v)..")" end end table.sort(a) print("  P",p.Name,table.concat(a," "):sub(1,700)) end end
local a={} for k,v in pairs(LP:GetAttributes()) do k=tostring(k) if k:find("Luck") or k:find("Income") or k:find("Mult") or k:find("HeadStart") or k:find("Find") then a[#a+1]=k.."="..tostring(v):sub(1,24) end end table.sort(a) print("  own",table.concat(a," "))
local ws=S.plot and S.plot:FindFirstChild("WaxStations") local L={} local t=workspace:GetServerTimeNow()
for _,s in ipairs(ws and ws:GetChildren() or {}) do L[#L+1]=s.Name..":"..(s:GetAttribute("HasSquishy") and "Y" or "n")..(s:GetAttribute("PourId") and "id" or "-").." end "..(tonumber(s:GetAttribute("PourEnd")) and math.floor(s:GetAttribute("PourEnd")-t) or "?").." left "..tostring(TM.left(s)).." own "..tostring(s:GetAttribute("PourOwner")).."/"..tostring(S.PX.uid) end print("  st",#L,table.concat(L," | "):sub(1,1500))
local c=0 for _,x in ipairs(S.logAll or {}) do if tostring(x):find("[Tt][Ee][Aa][Mm]") or tostring(x):find("GLAZ") or tostring(x):find("wax done") or tostring(x):find("not finishing") or tostring(x):find("did not come") then c=c+1 if c<=70 then print("   "..tostring(x):sub(1,190)) end end end
print("  tmlist",#(TM.list or {}),"later",(function() local n=0 for _ in pairs(TM.later) do n=n+1 end return n end)())
