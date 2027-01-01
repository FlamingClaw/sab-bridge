--id:1798847156749
--to:o_oFlame3
local r=game.ReplicatedStorage.Remotes.ClanRequest local ok,d=pcall(function() return r:InvokeServer("gw","top") end)
local rows=ok and type(d)=="table" and ((d.data and d.data.rows) or d.rows) if rows then for i=1,5 do local x=rows[i] if x then print(i,x.nm,x.s) end end end print(os.date("%H:%M:%S"))
