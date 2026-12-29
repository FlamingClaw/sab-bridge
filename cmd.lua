--id:1798523760808
--to:o_oFlame3
local S,T=getgenv().SAB,getgenv().SAB_TEAM local LP=game.Players.LocalPlayer
print("##",B.me,"finished",S.TM.finished,"glazed",S.TM.glazed,"gSeen",S.TM.gSeen,"GuildUpGlaze",LP:GetAttribute("GuildUpGlaze"),"bonus now",LP:GetAttribute("PetGlazeBonus"),"up",os.clock()//60,"min; SAB since",S.S.t0)
local L=T.hist.list or {} print("  rows",#L) for i=math.max(1,#L-45),#L do local s=L[i] print("   ",os.date("%d %H:%M",s.t or 0),"best",s.best,"glazed",s.glazed) end
local r=game.ReplicatedStorage.Remotes.EditStack local ok,v=pcall(function() return r:InvokeServer("State",nil) end) local st=ok and v.state or {} local c={} for _,e in ipairs(st.entries or {}) do local k=tostring(e.name).."|"..tostring(e.glaze or "") c[k]=(c[k] or 0)+1 end for k,n in pairs(c) do print("   stack",k,n) end
local o={} for k,x in pairs(st) do if type(x)~="table" then o[#o+1]=k.."="..tostring(x) else o[#o+1]=k.."#"..#x end end print("   state",table.concat(o," "))
for _,x in ipairs(S.logAll or {}) do x=tostring(x) if x:find("wax done") or x:find("GLAZED") or x:find("LAZE") then print("   "..x:sub(1,170)) end end
