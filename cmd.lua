--id:1795164013088
local B = ...
local LP = game.Players.LocalPlayer
local plot = workspace.Plots[tostring(LP:GetAttribute("PlotNumber"))]
local hrp = LP.Character.HumanoidRootPart
local ev = {}
local c1 = LP.AttributeChanged:Connect(function(a) ev[#ev+1] = ("%.1f %s=%s"):format(os.clock() % 1000, a, tostring(LP:GetAttribute(a)):sub(1, 60)) end)
local function hold(p) if p.HoldDuration > 0 then p:InputHoldBegin() task.wait(p.HoldDuration + 0.15) p:InputHoldEnd() else fireproximityprompt(p) end end
-- buy
local bp = plot.RolledSquishyPlaceHolder.BuyPromptAttachment.BuyPrompt
hrp.CFrame = CFrame.new(plot.RolledSquishyPlaceHolder.Position + Vector3.new(0, 3, 5), plot.RolledSquishyPlaceHolder.Position)
task.wait(0.5)
print("buy prompt", bp.ActionText, bp.ObjectText, "hold", bp.HoldDuration)
fireproximityprompt(bp)
task.wait(2)
local tool = LP.Character:FindFirstChildWhichIsA("Tool") or LP.Backpack:FindFirstChildWhichIsA("Tool")
print("holding", tool and tool.Name, "| step", LP:GetAttribute("TutorialStep"), "| money", LP.leaderstats.Money.Value)
-- wax
local st = plot.WaxStations["1"]
local pp = st.SquishyPlaceHolder.PlacePrompt
if tool and tool.Parent ~= LP.Character then LP.Character.Humanoid:EquipTool(tool) task.wait(0.3) end
hrp.CFrame = CFrame.new(st.SquishyPlaceHolder.Position + Vector3.new(0, 3, 6), st.SquishyPlaceHolder.Position)
task.wait(0.5)
fireproximityprompt(pp)
task.wait(2)
print("station", st:GetAttribute("HasSquishy"), st:GetAttribute("PourEnd") and math.floor(st:GetAttribute("PourEnd") - workspace:GetServerTimeNow()), "| step", LP:GetAttribute("TutorialStep"))
task.wait(18)
print("after wait: station", st:GetAttribute("HasSquishy"), "| step", LP:GetAttribute("TutorialStep"))
local col = plot:FindFirstChild("Collector")
print("collector", col and col.ClassName, col and B.tree(col, 2, true):sub(1, 800))
c1:Disconnect()
print(table.concat(ev, "\n"))
