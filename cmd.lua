--id:1795985895300
--to:all
-- live: CHURN v33 HugeFirst (FU.bestKinds + FU.plan from the v33 source), then a rebuild
local SAB = getgenv().SAB
local FU, CFG, PX = SAB.FU, SAB.CFG, SAB.PX
CFG.HugeFirst = true
FU.SIZE = { [""] = 0, Big = 1, Huge = 2 }
function FU.sizeSum(list) local n = 0 for _, p in ipairs(list) do n = n + (FU.SIZE[p.variant or ""] or 0) end return n end
function FU.bestKinds(role, kinds, slots, keepN, thrifty) -- greedy fill, then swaps until nothing improves (counts respected)
    local chosen, used = {}, {}
    local huge = not thrifty and CFG.HugeFirst ~= false
    local function sc(idx)
        local l, c = {}, {}
        for i, k in ipairs(idx) do l[i] = kinds[k] c[k] = (c[k] or 0) + 1 end
        local v = FU.score(role, l)
        if keepN then for k, n in pairs(c) do v = v + 1e-7 * math.min(n, keepN[k] or 0) end end -- ties: stay as you are
        -- ...but a Huge before a Big before a regular first (the user, Nov 29: a capped boost made a Huge
        -- score no better than the Big already worn, so the Big stayed)
        if huge then for k, n in pairs(c) do v = v + 3e-7 * n * (FU.SIZE[kinds[k].variant] or 0) end end
        if thrifty then for k, n in pairs(c) do v = v - 1e-8 * n * thrifty[kinds[k].variant] end end -- ties: fewer copies to find
        return v
    end
    for _ = 1, slots do
        local bi, bs
        for k = 1, #kinds do
            if (used[k] or 0) < kinds[k].n then
                chosen[#chosen + 1] = k
                local v = sc(chosen)
                chosen[#chosen] = nil
                if not bs or v > bs + 1e-12 then bi, bs = k, v end
            end
        end
        if not bi then break end
        used[bi] = (used[bi] or 0) + 1
        chosen[#chosen + 1] = bi
        if #kinds > 40 then task.wait() end
    end
    for _ = 1, 6 do
        task.wait() -- spread the search over frames
        local improved, cur = false, sc(chosen)
        for a = 1, #chosen do
            for k = 1, #kinds do
                local old = chosen[a]
                if k ~= old and (used[k] or 0) < kinds[k].n then
                    chosen[a] = k
                    local v = sc(chosen)
                    if v > cur + 1e-9 then used[old], used[k], cur, improved = used[old] - 1, (used[k] or 0) + 1, v, true
                    else chosen[a] = old end
                end
            end
        end
        if not improved then break end
    end
    local l = {}
    for i, k in ipairs(chosen) do l[i] = kinds[k] end
    return chosen, FU.score(role, l)
end
function FU.plan() -- which of your role teams would change, and to what
    local d = PX.data()
    if not d then return {} end
    local arriving = {}
    for _, id in ipairs(d.arriving or {}) do arriving[tostring(id)] = true end
    local pets = {}
    for _, p in ipairs(d.pets or {}) do
        if not arriving[tostring(p.id)] then pets[#pets + 1] = { id = tostring(p.id), name = p.name, variant = p.variant or "" } end
    end
    local byId = {}
    for _, p in ipairs(pets) do byId[p.id] = p end
    local slots = tonumber(d.slots) or 3
    local out, seen = {}, {}
    for _, r in ipairs(FU.ROLES) do
        local name = CFG[r[1]]
        if name ~= "" and not seen[name] then
            seen[name] = true
            local cur, curList, broken = {}, {}, false
            for _, t in ipairs(d.teams or {}) do
                if t.name == name then
                    for _, id in ipairs(t.pets or {}) do
                        local p = byId[tostring(id)]
                        if p then cur[p.id] = true curList[#curList + 1] = p else broken = true end
                    end
                end
            end
            local ids, best = FU.best(r[2], pets, slots, cur)
            local now0 = FU.score(r[2], curList)
            local same = #ids == #curList
            for _, id in ipairs(ids) do if not cur[id] then same = false end end
            local newList = {}
            for _, id in ipairs(ids) do newList[#newList + 1] = byId[tostring(id)] end
            local bigger = CFG.HugeFirst ~= false and FU.sizeSum(newList) > FU.sizeSum(curList) and best >= now0 - 1e-6
            if not same and (broken or #curList < math.min(slots, #pets) or best > now0 + 1e-4 or bigger) then
                out[#out + 1] = { team = name, role = r[2], ids = ids, gain = best - now0 }
            end
        end
    end
    return out
end

local ch = FU.plan()
local l = {}
for _, x in ipairs(ch) do l[#l + 1] = x.team .. "(" .. #x.ids .. ")" end
local ok = (#ch > 0) and FU.rebuild("Huges first") or false
print(B.me, "HugeFirst live | teams to rebuild:", table.concat(l, ","), "| rebuilt:", tostring(ok), tostring(FU.buildMsg))
