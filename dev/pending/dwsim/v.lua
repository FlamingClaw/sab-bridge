local F={} for x in (os.getenv("V") or ""):gmatch("[^,]+") do local k,v=x:match("^(%w+)=?(.*)$") F[k]=v=="" and true or tonumber(v) or v end
return function(c)
  local function r(a,b) local i,j=c:find(a,1,true) assert(i,"no match: "..a) assert(not c:find(a,j+1,true),"twice: "..a) c=c:sub(1,i-1)..b..c:sub(j+1) end
  if F.miss then r("if not own then return H end","if not own or next(oth) == nil then return H end") end
  if F.acc then
    r("local alts, w = 1, D.helped * 12","local alts, by = 1, { [T.me or \"\"] = D.helped * 12 }")
    r("if s.fresh and s.role == \"alt\" then w = w + (tonumber(s.dwh) or 0) * 12 end","if s.fresh and s.role == \"alt\" then by[s.name] = (tonumber(s.dwh) or 0) * 12 end")
    r("T.derbyWaxSample(dd, os.time(), w)","T.derbyWaxSample(dd, os.time(), by)")
    r("  if not z or now - z.t >= 110 then","  H.by, H.w = H.by or {}, H.w or 0\n  if type(waxPts)=='table' then for k, v in pairs(waxPts) do local o = H.by[k] if o then H.w = H.w + (v >= o and v - o or v) end H.by[k] = v end waxPts=H.w end\n  if not z or now - z.t >= 110 then")
  end
  if F.cost then r("math.max(0, z.own - a.own - w) / dt","math.max(0, z.own - a.own - w * "..F.cost..") / dt") end
  if F.reach then r("goal - mine > most * 1.15","goal - mine > most * (on and "..F.reach.." or 1.15)") end
  if F.reach0 then r("1.15",tostring(F.reach0)) end
  if F.ramp then r("local use = math.max(0.25, hrs - 0.3)","local use = math.max(0.25, hrs - (on and 0.1 or "..F.ramp.."))") end
  if F.in6 then r("in6 * 0.7","in6 * "..F.in6) end
  if F.win then r("> 5400","> "..F.win) end
  if F.hist then r("< 1200 then","< (left < 7200 and 1200 or "..F.hist..") then") end
  if F.cush then r("math.max(500, 0.05 * base * hrs)","math.max("..(F.cmin or 500)..", "..F.cush.." * base * hrs)") end
  if F.min then r("T.DW_MIN, T.DW_MAX = 3, 8","T.DW_MIN, T.DW_MAX = "..F.min..", 8") end
  if F.spr then r("table.sort(P, function","local q for i = #H.list - 1, 1, -1 do if z.t - H.list[i].t >= "..F.spr.." then q = H.list[i] break end end\n  if q then P = {} for id, s in pairs(z.oth) do local s0, s1 = a.oth[id], q.oth[id] local r9 = s0 and math.max(0, s - s0) / dt or 0 local r3 = s1 and math.max(0, s - s1) / ((z.t - q.t) / 3600) or 0 P[#P + 1] = s + math.max(r9, r3 * "..(F.sprk or 1)..") * hrs end end\n  table.sort(P, function") end
  if F.hold then r("else D.lessSince = nil end","elseif n == 0 and D.n > 0 and tostring(why):find(\"^top %d is out\") then D.lessSince = D.lessSince or os.clock() if os.clock() - D.lessSince < 600 then n = D.n end else D.lessSince = nil end") end
  return c
end
