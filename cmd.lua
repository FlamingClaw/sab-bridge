--id:1797102294695
--to:PINKYSAYSG,YourSeniorPapi
local SAB = getgenv().SAB local LP = game.Players.LocalPlayer
local t = SAB.PX.srv()
local o = {}
for id, p in pairs(SAB.SH.drops) do o[#o+1] = ("%s %s pos(%d,%d,%d) opensIn %.0f endsIn %.0f tried %s"):format(p.butter, p.rar, p.pos.X, p.pos.Y, p.pos.Z, p.opens - t, p.ends - t, tostring(SAB.SH.tried[id])) end
local hrp = LP.Character.HumanoidRootPart.Position
local okP, pk = pcall(SAB.SH.pick)
print(B.me, "hrp", math.floor(hrp.X), math.floor(hrp.Z), "island", LP:GetAttribute("Island"), "held", tostring(LP:GetAttribute("SquishyEquipped")), "due", tostring(SAB.SH.due()), "pick", okP and pk and pk.butter or tostring(pk), "running", tostring(SAB.S.running), "reason", tostring(SAB.S.reason):sub(1, 70), "\n" .. table.concat(o, "\n"))
