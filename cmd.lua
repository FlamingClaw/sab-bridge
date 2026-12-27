--id:1798413648972
--to:trashgame6o9
local S,T=getgenv().SAB,getgenv().SAB_TEAM local U,CFG=S.U,S.CFG
local function tap(b) local n=0 for _,c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() n=n+1 end return n end
local function st() local r=U.root local sc=r:FindFirstChildWhichIsA("UIScale",true) return "root "..tostring(r.Position).." "..tostring(r.AbsoluteSize).." scale "..tostring(sc and sc.Scale) end
local function seg(name) for _,o in ipairs(U.root:GetDescendants()) do if o:IsA("TextButton") and o.Text==name then return o,tap(o) end end end
for _,n in ipairs({"Large","Compact","Normal"}) do tap(U.tabSet) task.wait(.7) local o,c=seg(n) task.wait(2) print(n,o and "clicked "..tostring(c) or "no button",st(),"canvas",U.set.AbsoluteCanvasSize,U.set.AbsoluteSize)
 if n=="Large" then U.set.CanvasPosition=Vector2.new(0,9999) task.wait(.3) print("  scrolls to",U.set.CanvasPosition) end end
tap(U.tabFarm) print("uiErrs",S.S.uiErrs)
