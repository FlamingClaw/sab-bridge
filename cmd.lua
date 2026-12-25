--id:1798232970195
--to:o_oFlame3
local ok,v=pcall(function() return game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") end) local d=v.data.gw.derby local s="" for _,x in ipairs(d.standings or {}) do s=s..tostring(x.nm).."="..tostring(x.s).."  " end print(B.me,os.date("%H:%M:%S"),s)
