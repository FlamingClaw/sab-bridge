--id:1798206841546
--to:all
local G=getgenv() local S,T=G.SAB,G.SAB_TEAM local LP=game.Players.LocalPlayer local o={} for k,v in pairs(T.dp or {}) do if type(v)~="table" and type(v)~="function" then o[#o+1]=k.."="..tostring(v) end end
local pl=S.S.plot local rs=pl and pl:FindFirstChild("RolledSquishy") local m={} for _,c in ipairs(rs and rs:GetChildren() or {}) do m[#m+1]=c.Name end
print(B.me,"clock",math.floor(os.clock()),"dp",table.concat(o," "),"| pad",table.concat(m,","),"| hand",LP:GetAttribute("SquishyEquipped"))
local l=S.logAll or {} for i=math.max(1,#l-4),#l do print("   ",tostring(type(l[i])=="table" and (l[i].text or l[i][1]) or l[i]):sub(1,170)) end
