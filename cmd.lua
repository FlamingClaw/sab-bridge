--id:1798119362490
--to:all
local G=getgenv() local T,SAB=G.SAB_TEAM,G.SAB local LP=game.Players.LocalPlayer
print(B.me,os.date("%H:%M:%S"),"v",T.version,"rg",T.rg.n,"fill",T.fill.best,"waxing",tostring(LP:GetAttribute("WaxingCount")),"inc",tostring(LP:GetAttribute("IncomePerSecond")),"gifts",T.gifts,"dp",T.dp.pulls,"ask",T.ask.made,T.ask.answered,"uns",T.unstick.pulls)
print(" clan",T.clan.done.."/"..T.clan.n,table.concat(T.clan.texts,"; "),"| QX",SAB.QX.msg)
local ok,v=pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State",nil) end)
if ok and type(v)=="table" and v.state then local c={} for _,e in ipairs(v.state.entries) do local g=(e.glaze and e.glaze~="") and "*" or "" c[e.name..g]=(c[e.name..g] or 0)+1 end local s={} for k,n in pairs(c) do s[#s+1]=k:gsub("Butter","").."="..n end print(" stack",table.concat(s," "):sub(1,400)) end
local b,d=0,0 for _,l in ipairs(SAB.logAll or {}) do local s=tostring(l) if s:find("BOUGHT") then b=b+1 end if s:find("wax done") or s:find("GLAZED") or s:find("ERR") or s:find("error") or s:find("stuck") or s:find("gave") or s:find("GUILD") or s:find("CLAIMED") then d=d+1 if d<=14 then print("  ",s:sub(1,110)) end end end
print(" bought in log",b,"log from",tostring((SAB.logAll or {})[1]):sub(1,8))
