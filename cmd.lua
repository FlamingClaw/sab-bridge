--id:1794963743817
local LP=game.Players.LocalPlayer print("FastWax", LP:GetAttribute("FastWax"), "SuperFastWax", LP:GetAttribute("SuperFastWax")) local GP=require(game.ReplicatedStorage.Modules.GamepassPerks) print("wax mult", GP.getWaxPassMult(LP), "Apple Pie with current pets:", GP.getWaxDuration(LP, "ApplePieButter"))
