--id:1798926186991
--to:all
local RS=game:GetService("ReplicatedStorage") local T=getgenv().SAB_TEAM
local function S(t,d) d=d or 0 if type(t)~="table" then return tostring(t) end if d>2 then return ".." end local o={} for k,v in pairs(t) do o[#o+1]=tostring(k).."="..S(v,d+1) end table.sort(o) return "{"..table.concat(o,",").."}" end
local _,d=pcall(function() return RS.Remotes.DiceAction:InvokeServer("state") end)
local x="" pcall(function() for _,g in ipairs(game:GetService("CoreGui"):GetDescendants()) do if g:IsA("TextLabel") and g.Text:find("Join Team Lychee") then x="GROUP PROMPT OPEN" end end end)
print(B.me,x,"saved",tostring(game.Players.LocalPlayer:GetAttribute("SavedBoosts")),"dice",S(d):sub(1,500))
