--id:1798202663724
--to:PINKYSAYSG
local SI=require(game:GetService("ReplicatedStorage").Modules.SquishyInfo) local n,l=0,{} for k,v in pairs(SI) do if type(v)=="table" then n=n+1 if v.rarity=="Limited" then l[#l+1]=k end end end print(B.me,"butters",n,"limited",#l,table.concat(l,","),"best",getgenv().SAB_TEAM.BEST)
