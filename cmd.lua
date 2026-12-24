--id:1798114877912
--to:trashgame6o9
local o={} local function p(...) local t={...} for i=1,select("#",...) do t[i]=tostring(t[i]) end o[#o+1]=table.concat(t," ") end
local MPS=game:GetService("MarketplaceService")
local ev=MPS.PromptProductPurchaseRequested
p("before",#getconnections(ev))
for _,id in ipairs({2,3,8}) do
  local done
  task.spawn(function()
    setthreadidentity(id)
    local ok,c=pcall(function() return ev:Connect(function() end) end)
    setthreadidentity(8)
    p("identity",id,"connect ok:",ok,ok and "" or c,"count now",#getconnections(ev))
    if ok then c:Disconnect() end
    done=true
  end)
  local t0=os.clock() while not done and os.clock()-t0<2 do task.wait() end
end
p("after",#getconnections(ev))
local G=getgenv() local T=G.SAB_TEAM local S=G.SAB.S
local r=S.hidPurchaseApp p("app",r and r.Enabled,"kids",r and #r:GetChildren())
print(B.me,"\n"..table.concat(o,"\n"))
