--id:1798231563641
--to:o_oFlame3
local h=game:GetService("HttpService") local v=game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") local d=v.data.gw.derby
print("ST",(h:JSONEncode(d.standings)):sub(1,900)) local k={} for a,b in pairs(d) do k[#k+1]=a..":"..typeof(b) end print("KEYS",table.concat(k," ")) print("clan",v.data.clan.name,v.data.clan.id,"cnt",v.data.clan.count)
local SI=require(game.ReplicatedStorage.Modules.SquishyInfo) local n,u=0,0 for _,p in ipairs(workspace.Plots:GetChildren()) do local ws=p:FindFirstChild("WaxStations") for _,st in ipairs(ws and ws:GetChildren() or {}) do if st:GetAttribute("HasSquishy") then local ph=st:FindFirstChild("SquishyPlaceHolder") local f for _,c in ipairs(ph and ph:GetChildren() or {}) do if SI[c.Name] then f=c.Name end end if f then n=n+1 else u=u+1 end end end end print("names readable",n,"unreadable",u)
