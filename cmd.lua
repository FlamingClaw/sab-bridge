--id:1798413326647
--to:trashgame6o9
local S,T=getgenv().SAB,getgenv().SAB_TEAM
local d=game.ReplicatedStorage:FindFirstChild("AdminAbuseClient") print("attr",d and d:GetAttribute("NextStartsAt"))
local ok,st=pcall(function() return S.IX.aac and S.IX.aac:GetState() end) print("state",ok,type(st)=="table" and tostring(st.NextStartsAt) or tostring(st))
local n,k=0,{} for _,r in pairs(T.dw.ids) do n=n+(r and 1 or 0) end print("dw ids",n,"live",T.dw.live,"n",T.dw.n)
for _,st in ipairs(S.S.plot.WaxStations:GetChildren()) do if st:GetAttribute("HasSquishy") then local nm=T.waxName(st) or "?" k[nm]=(k[nm] or 0)+1 end end for a,b in pairs(k) do print(a,b) end
print("dph",T.rates and T.rates.dph,"uiErrs",S.S.uiErrs)
