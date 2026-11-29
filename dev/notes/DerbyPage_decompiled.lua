-- Script path: game:GetService("Players").o_oFlame3.PlayerScripts.LocalScript.ClanHandler.DerbyPage
-- Decompile time: 19.68 ms

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local GuildWeekly = require((ReplicatedStorage:WaitForChild("Modules")):WaitForChild("GuildWeekly"))
local u33 = require(script.Parent:WaitForChild("Data"))
local Panel = require(script.Parent:WaitForChild("Panel"))
local Derby = Panel.pages:WaitForChild("Derby")
local Top = Derby:WaitForChild("Top")
local Lanes = Derby:WaitForChild("Lanes")
local Bottom = Derby:WaitForChild("Bottom")
local Empty = Derby:WaitForChild("Empty")
local JoinLine = Lanes:WaitForChild("JoinLine")
local Lane = (Derby:WaitForChild("Templates")):WaitForChild("Lane")
local PromoLine = Lanes:WaitForChild("PromoLine")
local DropLine = Lanes:WaitForChild("DropLine")
local DerbyHelp = Panel.overlay:WaitForChild("DerbyHelp")
local DerbyPlace = (((Players.LocalPlayer:WaitForChild("PlayerGui")):WaitForChild("MainGui")):WaitForChild("ClansButton")):WaitForChild("DerbyPlace")
local derby = GuildWeekly.derby
local u107 = 1 / derby.heatSize
local u112 = Color3.fromRGB(96, 178, 72)
local u117 = Color3.fromRGB(235, 150, 40)
local u122 = Color3.fromRGB(214, 186, 152)
local u127 = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local Family = Lane.Guild.FontFace.Family
local u131 = {}
local u132 = nil
local u133 = {}
local u134 = {}
local u135 = false
local u136 = 0
local u137 = false
local u138 = nil

function u131.paintShield(a1, a2, a3)
    -- Line: 58
    -- upvalues: derby (val)
    -- types: a1: userdata, a2: number, a3: boolean
    local v1 = derby.leagueColors[a2] or derby.leagueColors[1]

    for i, j in a1:WaitForChild("Front"):GetChildren() do
        if j:IsA("Frame") then
            j.BackgroundColor3 = v1
        end
    end

    a1.Trophy.Visible = a3
end

local function countdown(a1) -- Line: 71; types: a1: number
    local v1 = math.max(0, (math.floor(a1)))
    local v2 = v1 // 86400
    local v3 = v1 % 86400 // 3600
    local v4 = v1 % 3600 // 60

    if v2 > 0 then
        return (("%*d %*h"):format(v2, v3))
    end

    if v3 > 0 then
        return (("%*h %*m"):format(v3, v4))
    end

    return (("%*m %*s"):format(v4, v1 % 60))
end

local function paintTime() -- Line: 87; upvalues: Top (val), u137 (ref), u136 (ref), u138 (ref), Empty (val)
    local v1, v2, v3, v4, v5
    local ServerTimeNow = workspace:GetServerTimeNow()
    local Text = Top.Time.Text

    if not u137 then
        v2 = math.max(0, (math.floor(u136 - ServerTimeNow)))
        v3 = v2 // 86400
        v4 = v2 % 86400 // 3600
        v5 = v2 % 3600 // 60
        v1 = ("⏱ %*"):format(if v3 > 0 then ("%*d %*h"):format(v3, v4) else if not (v4 > 0) then ("%*m %*s"):format(v5, v2 % 60) else ("%*h %*m"):format(v4, v5))
    else
        v1 = "🏁"
    end

    Text.Text = v1

    if u138 then
        local Text_2 = Empty.Time.Text
        v2 = math.max(0, (math.floor(u138 - ServerTimeNow)))
        v3 = v2 // 86400
        v4 = v2 % 86400 // 3600
        v5 = v2 % 3600 // 60
        Text_2.Text = ("⏱ %*"):format(if v3 > 0 then ("%*d %*h"):format(v3, v4) else if not (v4 > 0) then ("%*m %*s"):format(v5, v2 % 60) else ("%*h %*m"):format(v4, v5))
    end
end

local function heatRows(a1, a2) -- Line: 98; upvalues: u132 (ref), derby (val)
    local v1
    local standings = if not a2.standings then
        if not u132 then {} else if not (#u132 > 0) then {} else u132
    else
        if #a2.standings > 0 then
            a2.standings
        else
            if not u132 then {} else if not (#u132 > 0) then {} else u132
    local v2 = {}
    local clan = a1.clan or {}
    local v3 = false
    local v4 = nil
    local v5 = nil

    for i, j in standings, v4, v5 do
        v1 = table.clone(j)

        if v1.me then
            v1.s = a2.score
            v3 = true
        end

        table.insert(v2, v1)
    end

    if not v3 then
        table.insert(
            v2,
            {
                me = true,
                id = clan.id or "me",
                nm = clan.name,
                tg = clan.tag,
                em = clan.emblem,
                co = clan.color,
                lv = clan.level,
                s = a2.score,
            }
        )
    end

    table.sort(
        v2,
        function(a1, a2) -- Line: 128
            if (a1.s or 0) == (a2.s or 0) then
                return (tostring(a1.id)) < tostring(a2.id)
            end

            local v1 = a1.s or 0

            return (a2.s or 0) < v1
        end
    )

    while true do
        if not (derby.heatSize < #v2) then
            break
        end

        table.remove(v2)
    end

    return v2
end

local function myPlace(a1) -- Line: 143; upvalues: GuildWeekly (val); types: a1: table
    for i, j in a1 do
        if j.me then
            return GuildWeekly.placeOf(a1, j.s or 0)
        end
    end

    return nil
end

local function laneFor(a1) -- Line: 153; upvalues: u133 (val), Lane (val), Lanes (val); types: a1: string
    local v1 = u133[a1]

    if v1 and v1.Parent then
        return v1, false
    end

    v1 = Lane:Clone()
    v1.Name = "Lane"
    v1.Visible = true
    v1.Parent = Lanes
    u133[a1] = v1

    return v1, true
end

local function popUp(a1) -- Line: 167; upvalues: TweenService (val); types: a1: userdata
    local Up = a1.Up
    local Size = Up.Size
    Up.Visible = true
    Up.Size = UDim2.fromScale(Size.X.Scale * 0.4, Size.Y.Scale * 0.4)

    TweenService:Create(
        Up,
        TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {Size = Size}
    ):Play()

    task.delay(
        1.4,
        function() -- Line: 177; upvalues: Up (val)
            Up.Visible = false
        end
    )
end

local function paintFlags(a1, a2, a3) -- Line: 182; upvalues: u122 (val); types: a1: userdata, a3: number
    local Prize, v1,v2, v3
    local Flags = a1.Track.Flags
    Flags.Visible = true
    local v4 = {}

    for i, j in a2.flags do
        v1 = j.at / a3
        v2 = (v4[i - 1] or -1) + 0.08
        v4[i] = (math.max(v1, v2))
    end

    local v5 = (v4[#v4] or 0) - 0.985
    local v6 = nil
    local v7 = nil

    for k, n in a2.flags, v6, v7 do
        v1 = Flags[("Flag%*"):format(k)]
        v1.Position = UDim2.fromScale(if not (v5 > 0) then v4[k] else v4[k] - v5, v1.Position.Y.Scale)
        v1.Pin.TextTransparency = if not n.got then 0.45 else 0
        v1.Prize.Icon.Text = n.icon
        v1.Prize.Icon.TextTransparency = if not n.got then 0.35 else 0
        Prize = v1.Prize
        v3 = if not n.got then Color3.new(1, 1, 1) else Color3.fromRGB(255, 232, 140)
        Prize.BackgroundColor3 = v3
        v1.Prize.Ring.Color = if not n.got then u122 else Color3.fromRGB(235, 164, 19)
    end
end

local function paintLanes(a1, a2)
    -- Line: 209
    -- upvalues: heatRows (val), u133 (val), Lane (val), Lanes (val), GuildWeekly (val), u107 (val), derby (val)
    -- upvalues: u33 (val), Family (val), u112 (val), u117 (val), u122 (val), paintFlags (val), u134 (val), popUp (val)
    -- upvalues: TweenService (val), u127 (val), PromoLine (val), DropLine (val)
    local Place, v1, v2, v3, v4, v5, v6, v7, v8
    local v9 = heatRows(a1, a2)
    local v10 = 0
    local at = nil
    local v11 = nil

    for i, j in v9 do
        v10 = math.max(v10, j.s or 0)

        if j.me then
            v11 = i
        end
    end

    for k, n in a2.flags do
        if not n.got then
            at = n.at
            break
        end
    end

    local v12 = math.max(v10, at or 0, 1) * 1.08
    local v13 = {}
    local v14 = nil
    local v15 = nil

    for m, i5 in v9, v14, v15 do
        v10 = tostring(i5.id)
        v3 = u133[v10]

        if not v3 or not v3.Parent then
            v3 = Lane:Clone()
            v3.Name = "Lane"
            v3.Visible = true
            v3.Parent = Lanes
            u133[v10] = v3
            v1 = v3
            v2 = true
        else
            v1 = v3
            v2 = false
        end

        v3 = GuildWeekly.placeOf(v9, i5.s or 0)
        v4 = (i5.s or 0) / v12
        v5 = UDim2.new(0, 0, (m - 1) * u107 + u107 * 0.05, 0)
        v6 = v11

        if v6 then
            v6 = false

            if m == v11 - 1 then
                v7 = i5.s or 0
                v6 = (v9[v11].s or 0) < v7
            end
        end

        v13[v10] = true
        v1.LayoutOrder = m
        Place = v1.Place
        v8 = derby.medalIcons[v3] or tostring(v3)
        Place.Text = v8

        u33.paint(v1.Badge, i5.em, i5.co, i5.lv)
        u33.paint(v1.Track.Runner, i5.em, i5.co, i5.lv)

        v1.Guild.Text = i5.nm or "Guild"
        v1.Guild.FontFace = Font.new(Family, if not i5.me then Enum.FontWeight.Bold else Enum.FontWeight.Heavy)

        u33.fill(v1.Track, v4)

        v1.Track.Runner.Position = UDim2.fromScale(math.clamp(v4, 0.02, 0.98), 0.5)
        v1.Score.Text = u33.short(i5.s or 0)
        v1.Edge.Color = if not i5.me then if not v6 then u122 else u117 else u112
        v1.Edge.Thickness = if not i5.me then if not v6 then 1.5 else 2.5 else 3
        v1.Gap.Visible = false

        if not i5.me then
            v1.Track.Flags.Visible = false
        else
            paintFlags(v1, a2, v12)

            v6 = v11

            if v6 then
                v6 = false

                if v11 > 1 then
                    v6 = v9[v11 - 1]
                end
            end

            if v6 then
                v7 = v6.s or 0

                if (i5.s or 0) < v7 then
                    v1.Gap.Visible = true
                    v1.Gap.Text.Text = ("−%*"):format((u33.short((v6.s or 0) - (i5.s or 0))))
                end
            end

            if u134[v10] and m < u134[v10] then
                popUp(v1)
            end
        end

        if v2 or not u134[v10] then
            v1.Position = v5
        elseif u134[v10] ~= m then
            TweenService:Create(
                v1,
                u127,
                {Position = v5}
            ):Play()
        end

        u134[v10] = m
    end

    for i6, i7 in u133 do
        if not v13[i6] then
            i7:Destroy()

            u133[i6] = nil
            u134[i6] = nil
        end
    end

    PromoLine.Visible = derby.up < #v9
    PromoLine.Position = UDim2.fromScale(0, derby.up * u107)
    DropLine.Visible = derby.noDropBelow <= #v9
    DropLine.Position = UDim2.fromScale(0, (#v9 - derby.down) * u107)
end

local function paintHud(a1) -- Line: 299; upvalues: DerbyPlace (val), myPlace (val), heatRows (val)
    local gw = a1.gw
    local derby = gw and gw.derby

    if a1.inClan and gw and gw.derbyOn and derby then
        if derby.racers == 0 and not derby.heat then
            DerbyPlace.Visible = false
            return
        end

        local v1 = myPlace((heatRows(a1, derby)))
        DerbyPlace.Visible = v1 ~= nil
        DerbyPlace.Text.Text = ("🏁 %*"):format(v1 or "")

        return
    end

    DerbyPlace.Visible = false
end

function u131.render(a1)
    -- Line: 314
    -- upvalues: paintHud (val), Derby (val), Lanes (val), Bottom (val), Top (val), Empty (val), u138 (ref)
    -- upvalues: paintTime (val), u131 (val), u136 (ref), u137 (ref), JoinLine (val), u135 (ref), u33 (val)
    -- upvalues: paintLanes (val)
    local v1
    paintHud(a1)

    if not Derby.Visible then
        return
    end

    local gw = a1.gw
    local v2 = false

    if a1.inClan == true then
        v2 = false

        if gw ~= nil then
            v2 = false

            if gw.derbyOn == true then
                v2 = gw.derby ~= nil
            end
        end
    end

    Lanes.Visible = v2
    Bottom.Visible = v2
    Top.Shield.Visible = v2
    Top.League.Visible = v2
    Top.Time.Visible = v2
    Empty.Visible = not v2

    if not v2 then
        local startsAt = gw and gw.startsAt
        u138 = if not startsAt then
            nil
        else
            if not (workspace:GetServerTimeNow() < startsAt) then nil else startsAt
        Empty.Line.Text = if not u138 then
            "Derby starts soon"
        else
            ("Derby starts %*"):format((DateTime.fromUnixTimestamp(u138):FormatLocalTime("ddd", "en-us")))
        Empty.Time.Visible = u138 ~= nil
        Top.Tip.Visible = false

        paintTime()

        return
    end

    u138 = nil
    local derby = gw.derby

    u131.paintShield(Top.Shield, derby.league, derby.win == true)

    Top.League.Text = derby.leagueName
    u136 = derby.endsAt
    u137 = derby.over == true

    paintTime()

    JoinLine.Visible = derby.heat ~= true

    if gw.tip and not u135 and not v1 then
        u135 = true
        task.delay(1.5, u33.requestQuiet, "gw", "tip")
    end

    local v3 = u135 and not v1
    Top.Tip.Visible = v3

    paintLanes(a1, derby)

    local Share = Bottom.Share
    Share.Icon.Text = if not gw.locked then "👤" else "🔒"
    Share.Bar.Label.Text = ("%*/%*"):format(u33.short(derby.mine), (u33.short(derby.cap)))

    u33.fill(Share.Bar, derby.mine / math.max(derby.cap, 1))
end

local function onShow() -- Line: 373; upvalues: u33 (val), u132 (ref), u131 (val)
    local v1 = u33.requestQuiet("gw", "standings")

    if v1 and v1.ok and type(v1.data) == "table" then
        u132 = v1.data
        u131.render(u33.state)
    end
end

function u131.init()
    -- Line: 382
    -- upvalues: Panel (val), u131 (val), onShow (val), u33 (val), Top (val), u135 (ref), DerbyHelp (val), Derby (val)
    -- upvalues: paintTime (val), u132 (ref), paintHud (val)
    Panel.register("Derby", u131.render, onShow)
    u33.onChanged(u131.render)

    Top.Tip.Activated:Connect(function() -- Line: 386; upvalues: u33 (upval), u135 (upval), Top (upval)
        u33.click()

        u135 = false
        Top.Tip.Visible = false
    end)

    Top.HelpButton.Activated:Connect(function() -- Line: 392; upvalues: u33 (upval), Panel (upval)
        u33.click()
        Panel.showOverlay("DerbyHelp")
    end)

    ;(DerbyHelp:WaitForChild("CloseButton")).Activated:Connect(function()
        -- Line: 397
        -- upvalues: u33 (upval), Panel (upval)
        u33.click()
        Panel.hideOverlay()
    end)

    ;(Panel.gui:GetPropertyChangedSignal("Visible")):Connect(function()
        -- Line: 402
        -- upvalues: Panel (upval), u135 (upval)
        if not Panel.gui.Visible then
            u135 = false
        end
    end)

    task.spawn(function()
        -- Line: 409
        -- upvalues: Derby (upval), Panel (upval), paintTime (upval), u33 (upval), u132 (upval), u131 (upval)
        local v1
        local v2 = 0

        while true do
            task.wait(1)

            v2 = v2 + 1

            if Derby.Visible and Panel.isOpen() then
                paintTime()

                if v2 % 60 == 0 then
                    v1 = u33.requestQuiet("gw", "standings")

                    if v1 and v1.ok and type(v1.data) == "table" then
 u132 = v1.data
                        u131.render(u33.state)
                    end
                end
            end
        end
    end)

    paintHud(u33.state)
end

return u131
