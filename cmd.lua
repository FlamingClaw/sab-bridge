--id:1798925503954
--to:o_oFlame3,PINKYSAYSG
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local pr={} local t0=os.clock() local last
local function pad() local ok,v=pcall(function() return T.padName and T.padName() end) return ok and tostring(v) or "?" end
print(B.me,os.date("%H:%M:%S"),"held",tostring(LP:GetAttribute("SquishyEquipped")),"confirmAttr?") 
for k,v in pairs(LP:GetAttributes()) do if tostring(k):lower():find("roll") or tostring(k):lower():find("gate") or tostring(k):lower():find("tier") or tostring(k):lower():find("best") or tostring(k):lower():find("confirm") then print("  at",k,tostring(v):sub(1,80)) end end
local A=S.logAll or {} for i=math.max(1,#A-45),#A do print("  A",tostring(type(A[i])=="table" and (A[i].text or A[i][2] or A[i][1]) or A[i]):sub(1,190)) end
