--id:1798925606477
--to:o_oFlame3,PINKYSAYSG
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local cur,since=nil,os.clock() local t0=os.clock() local n=0
while os.clock()-t0<42 do local r=tostring(S.S.reason):gsub("%d+%.%d+s","Xs"):gsub("in %d+s","in Ns") local pd=tostring(T.padName and T.padName() or "?") local key=pd.." | "..r if key~=cur then if cur and n<40 then n=n+1 print(("%5.1f"):format(since-t0),("%.1fs"):format(os.clock()-since),cur:sub(1,170)) end cur,since=key,os.clock() end task.wait(0.1) end
print("last",("%.1fs"):format(os.clock()-since),cur)
local pl=S.S.plot local m=pl and pl:FindFirstChild("RolledSquishyPlaceHolder") if m then for _,d in ipairs(m:GetDescendants()) do if d:IsA("ProximityPrompt") then print("PROMPT",d.Name,tostring(d.Enabled),d.ObjectText,d.ActionText) elseif d:IsA("TextLabel") then print("TXT",d.Name,d.Text:sub(1,60)) end end end
print("noCash",S.S.noCashUntil and S.S.noCashUntil-os.clock(),"lastBuy",S.S.lastBuyAt)
