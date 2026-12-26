--id:1798283222762
--to:o_oFlame3,FlamedYou2,Lightning_God121,trashgame6o9,PINKYSAYSG,Trashgame6o9o
local T,S,LP=getgenv().SAB_TEAM,getgenv().SAB,game.Players.LocalPlayer local now=workspace:GetServerTimeNow()
local l={} for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do if st:GetAttribute("HasSquishy") then local n=T.waxName(st) or "?" if n:find("FrostedAnimal") then l[#l+1]=math.floor((S.TM.left and S.TM.left(st) or ((st:GetAttribute("PourEnd") or 0)-now))/60) end end end table.sort(l)
local si=require(game.ReplicatedStorage.Modules.SquishyInfo)[T.BESTNAME or "FrostedAnimalCookieButter"]
local cash=S.S.cash local ls=LP:FindFirstChild("leaderstats") print(B.me,os.date("%H:%M:%S"),"best waxing",#l,"min left:",table.concat(l,","),"| cash",tostring(LP:GetAttribute("Cash") or LP:GetAttribute("Money") or (ls and ls:GetChildren()[1] and ls:GetChildren()[1].Value)),"inc",("%.3g"):format(LP:GetAttribute("IncomePerSecond") or 0),"best price",("%.3g"):format(si and si.price or 0))
for i=1,#T.log do local x=tostring(T.log[i]) if x:find("CAMPFIRE") or x:find("not back") then print("   ",x:sub(1,120)) end end
