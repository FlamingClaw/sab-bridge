--id:1798926160021
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local RS=game:GetService("ReplicatedStorage") local LP=game.Players.LocalPlayer
local T,S=getgenv().SAB_TEAM,getgenv().SAB
local function dump(v,d,pre,out) if type(v)=="table" then if d<=0 then out[#out+1]=pre.."={..}" return end for k,x in pairs(v) do dump(x,d-1,pre.."."..tostring(k),out) end elseif type(v)~="function" then out[#out+1]=pre.."="..tostring(v) end end
local ok,st=pcall(function() return RS.Remotes.NewYearPassAction:InvokeServer("state") end)
local o={} dump(st,3,"ny",o) print(ok,table.concat(o," "):sub(1,1700))
print("v",T.version,"rank",LP:GetAttribute("NewYearPassRank"),"ready",LP:GetAttribute("NewYearPassReady"))
local q={} for k,v in pairs(S.QX or {}) do if type(v)~="table" and type(v)~="function" then q[#q+1]=k.."="..tostring(v) end end print("QX",table.concat(q," "):sub(1,500))
if T.role=="main" then local c=require(RS.Modules.NewYearPassConfig) for _,r in ipairs({1,5,10,15,19,20}) do local x={} dump(c.ranks and c.ranks[r],3,"r"..r,x) print(table.concat(x," "):sub(1,300)) end end
