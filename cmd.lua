--id:1798277055986
--to:o_oFlame3
local h=game:GetService("HttpService") local v=game:GetService("ReplicatedStorage").Remotes.ClanRequest:InvokeServer("state") local d=v.data
local k={} for a,b in pairs(d) do k[#k+1]=a..":"..typeof(b) end table.sort(k) print("keys",table.concat(k," "))
for _,n in ipairs({"shop","store","gshop","stock","items","buys","league"}) do if d[n]~=nil then print(n,(type(d[n])=="table" and h:JSONEncode(d[n]) or tostring(d[n])):sub(1,2500)) end end
local c={} for a,b in pairs(d.clan or {}) do if type(b)~="table" then c[#c+1]=a.."="..tostring(b) end end print("clan",table.concat(c," "))
for _,g in ipairs(game.Players.LocalPlayer.PlayerGui:GetDescendants()) do if g:IsA("TextLabel") and (g.Text:lower():find("league") or g.Text:lower():find("shop")) and #g.Text<160 then print("GUI",g:GetFullName():sub(-90),"=",g.Text) end end
