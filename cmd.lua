--id:1798118023185
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG
local LP=game.Players.LocalPlayer local st=getgenv().CORE_W local n=0
if st and not st.pb then st.pb={{math.floor(os.clock()-st.t0),LP:GetAttribute("PetGlazeBonus"),LP:GetAttribute("PetGlazeUp"),LP:GetAttribute("PetRollSpeed")}}
 st.cn[#st.cn+1]=LP:GetAttributeChangedSignal("PetGlazeBonus"):Connect(function() st.pb[#st.pb+1]={math.floor((os.clock()-st.t0)*10)/10,LP:GetAttribute("PetGlazeBonus"),LP:GetAttribute("PetGlazeUp"),LP:GetAttribute("PetRollSpeed")} end)
 -- when the farm asks for the glaze team vs when it is on
 task.spawn(function() local TM=getgenv().SAB.TM local last st.tw={} for _=1,43000 do if not getgenv().CORE_W or #st.tw>400 then break end local w=tostring(TM.want).."/"..tostring(TM.cur) if w~=last then last=w st.tw[#st.tw+1]={math.floor((os.clock()-st.t0)*10)/10,w} end task.wait(0.125) if os.clock()-st.t0>5400 then break end end end)
end
print(LP.Name,os.time(),st and #st.fin,st and #st.g,LP:GetAttribute("GlazeCharges"))
