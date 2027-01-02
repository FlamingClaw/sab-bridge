--id:1798926636352
--to:Trashgame6o9o,trashgame6o9
local o={} for k,v in pairs(game.Players.LocalPlayer:GetAttributes()) do if tostring(k):find("Pass") or tostring(k):find("Ready") or tostring(k):find("Year") or tostring(k):find("Confetti") then o[#o+1]=k.."="..tostring(v) end end print(table.concat(o," "))
local X=require(game.ReplicatedStorage.Modules.ChristmasConfig) local function d(t,p,k) for a,b in pairs(t) do if type(b)=="table" and k<3 then d(b,p..tostring(a)..".",k+1) elseif tostring(a):find("price") or tostring(a):find("opens") or tostring(a):find("limit") then print("C",p..tostring(a),tostring(b)) end end end d(X,"",0)
local pg=game.Players.LocalPlayer.PlayerGui for _,g in ipairs(pg:GetDescendants()) do if g:IsA("TextLabel") and g.Text:find("Lychee") then print("GUI",g:GetFullName(),g.Text:sub(1,80),"vis",tostring(g.Visible)) end end
for _,g in ipairs(game:GetService("CoreGui"):GetDescendants()) do local ok,t=pcall(function() return g:IsA("TextLabel") and g.Text end) if ok and t and t:find("Lychee") then print("CORE",g:GetFullName(),t:sub(1,80)) end end
