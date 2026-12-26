--id:1798321110619
--to:all
local S,T,LP=getgenv().SAB,getgenv().SAB_TEAM,game.Players.LocalPlayer
local h=game:GetService("HttpService")
print(B.me,"shr.now",h:JSONEncode(T.shr.now),"MemLimit",S.CFG.MemLimit,"PF.mem",S.PF.mem,"HX",S.HX.msg)
local t0,c,n,pads,free=os.clock(),{},0,0,0
while os.clock()-t0<100 do n=n+1 local g=tostring(LP:GetAttribute("GuildPetGifts") or "") for _,k in ipairs({"socialHeadStart","socialWax","socialLuck","socialIncome"}) do if g:find(k) then c[k]=(c[k] or 0)+1 end end local _,r=T.freeStations() if r>0 then free=free+1 end task.wait(0.5) end
local o={} for k,v in pairs(c) do o[#o+1]=k.." "..math.floor(v/n*100).."%" end print("  gifts seen",table.concat(o,", "),"| station free",math.floor(free/n*100).."%")
