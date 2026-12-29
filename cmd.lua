--id:1798523546196
--to:o_oFlame3,FlamedYou2,Lightning_God121,PINKYSAYSG,Trashgame6o9o
local T=getgenv().SAB_TEAM local ok,b=pcall(readfile,"SAB/stats/"..T.me..".csv") local L={} for l in tostring(ok and b or ""):gmatch("[^\n]+") do L[#L+1]=l end
print(B.me,"lines",#L) local n=B.me=="o_oFlame3" and 300 or 40 for i=math.max(1,#L-n),#L do if B.me=="o_oFlame3" and i<#L-40 then if i%6==0 then print("H",L[i]) end else print("H",L[i]) end end
local St=game:GetService("Stats") local o={} for _,t in ipairs({"Internal","LuaHeap","Instances","GraphicsTexture","Sounds","Gui","BaseParts","Signals"}) do o[#o+1]=t.."="..math.floor(St:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[t])) end print("MEM",os.date("%H:%M:%S"),table.concat(o,","))
