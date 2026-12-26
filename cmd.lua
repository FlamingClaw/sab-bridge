--id:1798276045111
--to:o_oFlame3
local h=game:GetService("HttpService") local v=game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") local d=v.data.gw and v.data.gw.derby
print("now",os.time(),"clan",v.data.clan and v.data.clan.name,"level",v.data.clan and v.data.clan.level)
if d then local c={} for k,x in pairs(d) do if type(x)~="table" then c[#c+1]=k.."="..tostring(x) end end table.sort(c) print("DERBY",table.concat(c," ")) for k,x in pairs(d) do if type(x)=="table" and k~="points" then print("T",k,(h:JSONEncode(x)):sub(1,900)) end end else print("no derby table") end
local g={} for k,x in pairs(v.data.gw or {}) do g[#g+1]=k..":"..(type(x)=="table" and "table" or tostring(x)) end print("GW",table.concat(g," "))
