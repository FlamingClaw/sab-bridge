--id:1798324037460
--to:all
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer
local SI=require(game.ReplicatedStorage.Modules.SquishyInfo)
local Cn=T.clan or {} local L={} for k,v in pairs(Cn.left or {}) do L[#L+1]=k.."="..tostring(v) end table.sort(L)
local c=0 pcall(function() c=S.QX and S.QX.cash and S.QX.cash() or 0 end)
local m={} for _,x in ipairs({LP:FindFirstChild("leaderstats")}) do for _,y in ipairs(x:GetChildren()) do m[#m+1]=y.Name.."="..tostring(y.Value) end end
print(B.me,os.date("%H:%M:%S"),"cash",LP:GetAttribute("Cash") or c,table.concat(m," "),"inc",LP:GetAttribute("IncomePerSecond"),"quests",table.concat(L," "),"rareRar",tostring(Cn.rareRar),"qs",T.qs.stored,T.qs.want,"full",tostring(T.full),"left",T.dw.left or "")
if B.me=="o_oFlame3" then for _,n in ipairs({"ChristmasTreeButter","GingerbreadHouseButter","NutcrackerButter","PecanPieButter","KeyboardButter","FireNoodlesButter","TteokbokkiButter","FrostedAnimalCookieButter"}) do local v=SI[n] print(n,v and v.income,v and v.incomeType,v and v.waxDuration) end end
