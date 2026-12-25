--id:1798202784618
--to:all
-- memory tracker: one tiny loop per client, reads only
local G=getgenv()
if G.MEMT then G.MEMT.stop=true end
local M={s={},stop=false,ev={},t0=os.clock()} G.MEMT=M
local St=game:GetService("Stats") local LP=game.Players.LocalPlayer
local R=game:GetService("ReplicatedStorage").Remotes
local tagL=Enum.DeveloperMemoryTag
local function tg(t) local ok,v=pcall(function() return St:GetMemoryUsageMbForTag(t) end) return ok and math.floor(v*10)/10 or -1 end
local function snap()
  return {math.floor(os.clock()-M.t0),math.floor(collectgarbage("count")/102.4)/10,St.InstanceCount,math.floor(St:GetTotalMemoryUsageMb()),tg(tagL.LuaHeap),tg(tagL.Instances),tg(tagL.Signals),tonumber(LP:GetAttribute("TotalRolls") or LP:GetAttribute("Rolls") or 0) or 0}
end
M.snap=snap M.s[1]=snap()
task.spawn(function() while not M.stop do task.wait(60) M.s[#M.s+1]=snap() if #M.s>800 then table.remove(M.s,1) end end end)
local SAB,T=G.SAB,G.SAB_TEAM local C=SAB.CFG
local a={} for _,k in ipairs({"Lite","Calm","NoRender","HideHud","HideBases","HideMine","FpsCap","NcHook"}) do a[#a+1]=k.."="..tostring(C[k]) end
local tags={} for _,t in ipairs(tagL:GetEnumItems()) do local v=tg(t) if v>8 then tags[#tags+1]=t.Name.."="..math.floor(v) end end
local q=0 for _ in pairs(SAB.PF.quiet) do q=q+1 end local re=0 for _ in pairs(SAB.PF.reel) do re=re+1 end
print(B.me,"job time",math.floor(workspace.DistributedGameTime/60),"min | heap,inst,total,luaheap,instMB,sigMB:",table.concat(M.s[1]," "))
print("  cfg",table.concat(a," "),"quiet",q,"reel",re,"calmed",#SAB.PF.calmed)
print("  tags",table.concat(tags," "))
local cn={} for _,r in ipairs(R:GetChildren()) do if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then local ok,l=pcall(getconnections,r.OnClientEvent) if ok then local on,off=0,0 for _,c in ipairs(l) do if c.Enabled==false then off=off+1 else on=on+1 end end if off>0 or on==0 then cn[#cn+1]=r.Name..":"..on.."/"..off end end end end
print("  remotes with no live / disabled listeners (on/off):",table.concat(cn," "))
