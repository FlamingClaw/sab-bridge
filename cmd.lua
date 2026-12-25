--id:1798206313333
--to:all
local LP=game.Players.LocalPlayer local G=getgenv() local c=LP:GetAttribute("PetPullCount") local p=G.MEMPULL G.MEMPULL={c=c,t=os.clock()} print(B.me,"pulls",c,p and ("per min %.1f over %.0f s"):format((c-p.c)/(os.clock()-p.t)*60,os.clock()-p.t) or "", "heap",math.floor(collectgarbage("count")/1024))
if B.me~="PINKYSAYSG" then return end
local S=G.MEMDROP if not S.restored then local n=0 for i,id in pairs(S.img) do if i.Parent and i.Image=="" then i.Image=id n=n+1 end end S.restored=true print("images restored",n) end
if not S.q0 then local ok,q=pcall(function() return settings().Rendering.QualityLevel end) print("quality",ok,tostring(q)) S.q0=ok and q print("before",S.tags()) pcall(function() settings().Rendering.QualityLevel=Enum.QualityLevel.Level01 end) print("cam",tostring(workspace.CurrentCamera.ViewportSize)) else print("quality now",tostring(settings().Rendering.QualityLevel),S.tags()) end
