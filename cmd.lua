--id:1798323891845
--to:o_oFlame3
local G=getgenv() local T=G.SAB_TEAM local SAB=G.SAB
print("==",game.Players.LocalPlayer.Name,"BEST",T.BEST,"wrapat",math.floor((T.wrap.at or 0)-os.clock()),"wrapdone",T.wrap.done,"loadedAgo",T.loadedAt and os.clock()-T.loadedAt)
local ok,files=pcall(listfiles,"SAB/team") if ok then local n={} for _,f in ipairs(files) do n[#n+1]=f:match("[^/\\]+$") end print("files",table.concat(n," "):sub(1,900)) end
local ok,files=pcall(listfiles,"SAB/stats") if ok then local n={} for _,f in ipairs(files) do n[#n+1]=f:match("[^/\\]+$") end print("stats",table.concat(n," "):sub(1,600)) end
local n=game:GetService("Players").LocalPlayer:GetAttribute("Pets") print(n)
