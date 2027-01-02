--id:1798882294278
--to:o_oFlame3
local R=game:GetService("ReplicatedStorage").Remotes.ClanRequest local H=game:GetService("HttpService")
local D=R:InvokeServer("state").data
for _,k in ipairs({"lastWeek","week","stats","hall","history","tasks","weekly"}) do for a,b in pairs(D[k] or {}) do local ok,j=pcall(function() return type(b)=="table" and H:JSONEncode(b) or tostring(b) end) print(k,tostring(a),tostring(j):sub(1,230)) end end
for i,m in ipairs(D.members) do local o={} for a,b in pairs(m) do if type(b)~="table" then o[#o+1]=tostring(a).."="..tostring(b):sub(1,24) end end table.sort(o) print("M",i,table.concat(o," "):sub(1,230)) end
