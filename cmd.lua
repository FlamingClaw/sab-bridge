--id:1798206639453
--to:PINKYSAYSG,FlamedYou2,o_oFlame3
local G=getgenv() local LP=game.Players.LocalPlayer local RS=game:GetService("ReplicatedStorage")
local EP=require(RS.Packages.ExpressivePrompts) local root for _,u in pairs(debug.getupvalues(EP.Init)) do if type(u)=="table" and rawget(u,"Trove") and rawget(u,"InnerScope") then root=u end end
local function c() return #rawget(root,"Trove")._objects,LP:GetAttribute("PetPullCount") end
local sh=0 local cn=game:GetService("ProximityPromptService").PromptShown:Connect(function() sh=sh+1 end)
local a,p=c() local t=os.clock() task.wait(40) local a2,p2=c() cn:Disconnect() local m=(os.clock()-t)/60
local on for _,x in ipairs(getconnections(game:GetService("ProximityPromptService").PromptShown)) do local ok,s=pcall(debug.info,x.Function,"s") if ok and tostring(s):find("ExpressivePrompts",1,true) then on=x.Enabled end end
print(B.me,("root %d -> %d (%.0f/min) prompts shown %.0f/min pulls %.0f/min popup listener %s"):format(a,a2,(a2-a)/m,sh/m,(p2-p)/m,tostring(on)))
