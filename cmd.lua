--id:1798114761270
--to:all
local LP=game.Players.LocalPlayer local G=getgenv() local T=G.SAB_TEAM local SAB=G.SAB
local function s(f) local ok,v=pcall(f) return ok and tostring(v) or "?"..tostring(v) end
print(B.me,"rolling",s(T.rollingNow),"derbyPull",s(T.derbyPullOn),"full",tostring(T.full),"wrap",T.wrap.msg,"next",math.floor(T.wrap.at-os.clock()),"busy",tostring(T.wrap.busy),"hold",tostring(SAB.PF.hold~=nil),"ghost",tostring(SAB.CFG.Ghost),"released",T.gh.released,"park",tostring(SAB.PF.parked),"y",s(function() return math.floor(LP.Character.HumanoidRootPart.Position.Y) end),"InW",tostring(LP:GetAttribute("InWorkshop")),"wrapped",LP:GetAttribute("GiftsWrapped"),"AutoRollOn",tostring(LP:GetAttribute("AutoRollOn")),"CFG.AutoRoll",tostring(SAB.CFG.AutoRoll),"snow",T.snow.msg,"tix",LP:GetAttribute("DiceTickets"),"bag",LP:GetAttribute("SavedBoosts"))
for _,l in ipairs(T.log) do local x=tostring(l) if x:find("WRAP") or x:find("SNOWFL") or x:find("pass rank") then print("  L",x:sub(1,130)) end end
