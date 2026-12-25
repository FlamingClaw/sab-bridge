--id:1798202747878
--to:Lightning_God121
local LP=game.Players.LocalPlayer local R=game:GetService("ReplicatedStorage").Remotes
local before=LP:GetAttribute("PresentsReady") local ok,v=pcall(function() return R.PresentAction:InvokeServer("openAll") end)
local a={} for k,x in pairs(LP:GetAttributes()) do if k:find("Present") then a[#a+1]=k.."="..tostring(x) end end
print(B.me,"ready",before,"->",LP:GetAttribute("PresentsReady"),ok and game:GetService("HttpService"):JSONEncode(v):sub(1,1200) or tostring(v),"|",table.concat(a," "))
