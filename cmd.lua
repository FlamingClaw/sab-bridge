--id:1798522472714
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local G=getgenv() local S,T=G.SAB,G.SAB_TEAM local LP=game.Players.LocalPlayer local SI=require(game.ReplicatedStorage.Modules.SquishyInfo)
local R={t0=os.time(),c={},n=0,best=0} G.PETROLL=R
task.spawn(function() local EV=S.EV local la,seq=EV.at,EV.seq
 local hist={} 
 while G.PETROLL==R and os.time()-R.t0<900 do pcall(function()
  local g=tostring(LP:GetAttribute("GuildPetGifts") or ""):match("socialLuck|([%d%.]+)") g=tonumber(g) or 0
  hist[#hist+1]=g if #hist>14 then table.remove(hist,1) end
  if EV.at~=la and EV.name then la=EV.at local i=SI[EV.name] or {} local r=i.rarity or EV.name
   local k=("L%d/%s"):format(hist[1],tostring(LP:GetAttribute("LuckRange"))) R.c[k]=R.c[k] or {} R.c[k][r]=(R.c[k][r] or 0)+1 R.n=R.n+1 end end)
  task.wait(0.1) end end)
local a={} for _,k in ipairs({"PetSocialLuck","PetSocialIncome","PetSocialHeadStart","PetHeadStart","PetNewFind"}) do a[#a+1]=k.."="..tostring(LP:GetAttribute(k)) end
print("ok",B.me,os.date("%H:%M:%S"),table.concat(a," "))
