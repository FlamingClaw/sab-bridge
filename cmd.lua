--id:1795363870922
local B = ...
local url = "https://raw.githubusercontent.com/FlamingClaw/sab-farm/dev/SAB_Farm.lua"
local src, t0 = "", os.clock()
repeat src = game:HttpGet(url .. "?t=" .. tick()) if #src == 180798 then break end task.wait(15) until os.clock() - t0 > 400
if #src ~= 180798 then print("GitHub still serves the old build", #src) return end
local f, e = loadstring(src)
if not f then print("compile", e) return end
f()
task.wait(14)
local SAB = getgenv().SAB
print("alive", SAB.S.alive, "running", SAB.S.running, "| config", SAB.S.config, "| uiErrs", SAB.S.uiErrs, "| reason", SAB.S.reason)
for i = math.max(1, #SAB.logAll - 5), #SAB.logAll do print(SAB.logAll[i]) end
getgenv().UIVIEWS = { "farm","farm1","farm2","run","run1","but","but1","crt","crt1","pet","pet1","pet2","team","team1","team2","srv","srv1","adm","adm1","set","set1","set2","set3" }
-- dump the CHURN window as it really is on screen (Roblox's own layout): one JSON per view
local HS = game:GetService("HttpService")
local function c3(c) return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) } end
local function shown(o)
    local p = o
    while p and not p:IsA("ScreenGui") do
        if p:IsA("GuiObject") and not p.Visible then return false end
        p = p.Parent
    end
    return p == nil or p.Enabled
end
local function clipOf(o)
    local x1, y1, x2, y2 = -1e5, -1e5, 1e5, 1e5
    local p = o.Parent
    while p and not p:IsA("ScreenGui") do
        if p:IsA("GuiObject") and (p.ClipsDescendants or p:IsA("ScrollingFrame")) then
            local a, s = p.AbsolutePosition, p.AbsoluteSize
            x1, y1 = math.max(x1, a.X), math.max(y1, a.Y)
            x2, y2 = math.min(x2, a.X + s.X), math.min(y2, a.Y + s.Y)
        end
        p = p.Parent
    end
    return { x1, y1, x2, y2 }
end
local function dumpGui(g, out)
    for _, o in ipairs(g:GetDescendants()) do
        if o:IsA("GuiObject") and shown(o) then
            local a, s = o.AbsolutePosition, o.AbsoluteSize
            local e = { c = o.ClassName, n = o.Name, x = a.X, y = a.Y, w = s.X, h = s.Y, z = o.ZIndex,
                bg = c3(o.BackgroundColor3), bt = o.BackgroundTransparency, clip = clipOf(o) }
            local cr = o:FindFirstChildOfClass("UICorner")
            if cr then e.r = cr.CornerRadius.Offset + cr.CornerRadius.Scale * math.min(s.X, s.Y) end
            local st = o:FindFirstChildOfClass("UIStroke")
            if st and st.Enabled then e.st = { c3(st.Color), st.Transparency, st.Thickness } end
            local gr = o:FindFirstChildOfClass("UIGradient")
            if gr and gr.Enabled then
                local k = gr.Color.Keypoints
                e.gr = { c3(k[1].Value), c3(k[#k].Value), gr.Rotation }
            end
            if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                e.t = o.Text ~= "" and o.Text or (o:IsA("TextBox") and o.PlaceholderText or "")
                e.ph = o.Text == "" and o:IsA("TextBox")
                e.tc = c3(o.Text == "" and o:IsA("TextBox") and o.PlaceholderColor3 or o.TextColor3)
                e.ts, e.tt, e.f = o.TextSize, o.TextTransparency, o.Font.Name
                e.xa, e.ya = o.TextXAlignment.Name, o.TextYAlignment.Name
                e.wr, e.tr = o.TextWrapped, o.TextTruncate.Name
                e.fit = o.TextFits
                e.tb = { math.floor(o.TextBounds.X + 0.5), math.floor(o.TextBounds.Y + 0.5) }
                local pd = o:FindFirstChildOfClass("UIPadding")
                if pd then e.pd = { pd.PaddingLeft.Offset, pd.PaddingTop.Offset, pd.PaddingRight.Offset, pd.PaddingBottom.Offset } end
            end
            out[#out + 1] = e
        end
    end
end
local SAB = getgenv().SAB
local vp = workspace.CurrentCamera.ViewportSize
local inset = game:GetService("GuiService"):GetGuiInset()
local function snap(name)
    local out = {}
    local pg = game.Players.LocalPlayer.PlayerGui
    for _, gn in ipairs({ "SABFarmGui", "SABToggle" }) do local g = pg:FindFirstChild(gn) if g then dumpGui(g, out) end end
    B.post("ui_" .. name, HS:JSONEncode({ vw = vp.X, vh = vp.Y, iy = inset.Y, ix = inset.X, items = out }))
end
local function tap(b) for _, c in ipairs(getconnections(b.MouseButton1Click)) do c:Fire() end end
local VIEWS = getgenv().UIVIEWS or { "farm" }
local tabsBtn = { farm = "tabFarm", run = "tabRun", but = "tabBut", crt = "tabCrt", pet = "tabPet", team = "tabTeam", srv = "tabSrv", adm = "tabAdm", set = "tabSet" }
local made = {}
for _, v in ipairs(VIEWS) do
    local tabName, page = v:match("^(%a+)(%d*)$")
    if SAB.U[tabsBtn[tabName] or ""] then tap(SAB.U[tabsBtn[tabName]]) end
    task.wait(0.8)
    local pane = SAB.U[tabName]
    if pane and pane:IsA("ScrollingFrame") then
        local p = tonumber(page) or 0
        pane.CanvasPosition = Vector2.new(0, p * math.max(1, pane.AbsoluteSize.Y - 40))
        task.wait(0.3)
        made[#made + 1] = v .. "(canvas " .. math.floor(pane.AbsoluteCanvasSize.Y) .. ", view " .. math.floor(pane.AbsoluteSize.Y) .. ")"
    end
    snap(v)
end
for _, k in pairs(tabsBtn) do local p = SAB.U[k:gsub("^tab", ""):lower()] end
tap(SAB.U.tabFarm)
SAB.U.farm.CanvasPosition = Vector2.new(0, 0)
print("views:", table.concat(made, "  "), "| viewport", vp.X, vp.Y, "| uiErrs", SAB.S.uiErrs)

task.wait(0.5)
tap(SAB.U.minB) task.wait(0.8) snap("min") tap(SAB.U.minB) task.wait(0.5)
print("min view done")
