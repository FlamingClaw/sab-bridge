--id:1798320117959
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,LP=getgenv().SAB_TEAM,game.Players.LocalPlayer
local ok,r=pcall(function() return game.ReplicatedStorage.Remotes.EditStack:InvokeServer("State") end)
local st=type(r)=="table" and (r.state or r) or {}
local c,g={},0 for _,e in ipairs(st.entries or {}) do c[e.name]=(c[e.name] or 0)+1 end
local o={} for k,v in pairs(c) do o[#o+1]=k.."="..v end table.sort(o)
local s=0 if type(st.stored)=="table" then for _ in pairs(st.stored) do s=s+1 end else s=st.stored end
print(B.me,"entries",#(st.entries or {}),"cap",tostring(st.capacity),"stored",tostring(s),"F",tostring(T.fill.inStack),tostring(T.fill.best),tostring(T.fill.cap),table.concat(o," "):sub(1,400))
print(B.me,"eff/real",T.freeStations(),"dwcan",tostring(T.dw.can),T.dw.msg,"ups",tostring(LP:GetAttribute("WaxStations")))
