--id:1798203246939
--to:o_oFlame3,Trashgame6o9o
local LP=game.Players.LocalPlayer local G=getgenv() local SAB,T=G.SAB,G.SAB_TEAM
local a={} for i=math.max(1,#T.log-25),#T.log do a[#a+1]=T.log[i] end print(LP.Name,"v",T.version,"asked",T.gold and T.gold.asked,"ps",LP:GetAttribute("GoldenPulls")) print(table.concat(a,"\n"))
local m={} for i=math.max(1,#SAB.logAll-70),#SAB.logAll do m[#m+1]=SAB.logAll[i] end print(table.concat(m,"\n"))
local at={} for _,k in ipairs({"FinishCredits","FinishAllCredits","WaxBoostEnds","GuildPoints","FinishAllProduct"}) do at[#at+1]=k.."="..tostring(LP:GetAttribute(k)) end print(table.concat(at," "),"pts",T.clan.points)
