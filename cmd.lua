--id:1796946247525
--to:GrayHairedFairy,SeatOnMyPickle,YourSeniorPapi,autofarmcash0
local SAB=getgenv().SAB local LP=game.Players.LocalPlayer print(B.me, "running", tostring(SAB.S.running), "held", tostring(LP:GetAttribute("SquishyEquipped")), ("cash %.3g"):format(LP.MoneyValue.Value), "stations", LP:GetAttribute("WaxStations"), "floors", SAB.S.plot:GetAttribute("FloorsUnlocked"), "packs", LP:GetAttribute("StackPacks"))
