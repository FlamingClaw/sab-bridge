import json, sys, html, asyncio
from playwright.async_api import async_playwright
FONT = {"x": 800, "b": 700, "m": 500, "r": 400}
def fw(f):
    f = f or ""
    if "ExtraBold" in f or "Black" in f or "Heavy" in f: return 800
    if "Bold" in f: return 700
    if "Medium" in f or "Semi" in f: return 500
    return 400
def rgba(c, t=0): return f"rgba({c[0]},{c[1]},{c[2]},{1-t:.3f})"
def mul(c, g): return [round(c[i]*g[i]/255) for i in range(3)]
import re
MOCK=open("/home/claude/sab-bridge/dev/uiview/design/mock.html").read()
ICONS=dict(re.findall(r"""['"]?([a-z\-]+)['"]?:'(<[^\n]*?>)'""",MOCK))
ICONS['chevron-small-right']='<path d="m10 7 5 5-5 5"/>'; ICONS['triangle-exclamation']='<path d="M12 4 21 19.5H3z"/><path d="M12 10v4M12 16.8v.2"/>'
def rich(t):
    def f(m):
        a=m.group(1); sz=re.search(r'size="(\d+)"',a); co=re.search(r'color="([^"]+)"',a); fa=re.search(r'face="([^"]+)"',a)
        return '<b style="font-weight:%d;%s%s">'%(fw(fa.group(1)) if fa else 400, ('font-size:%.2fpx;'%(float(sz.group(1))*0.83)) if sz else '', ('color:%s;'%co.group(1)) if co else '')
    return re.sub(r'<font ([^>]*)>',f,t).replace('</font>','</b>')
def page(data):
    vw, vh = data["vw"], data["vh"]
    out = [f'<div style="position:absolute;left:0;top:0;width:{vw}px;height:{vh}px;background:linear-gradient(160deg,#5a7a96,#3d5a45 60%,#6b5a3a);"></div>']
    iy, ix = data.get("iy", 0), data.get("ix", 0)
    for i, e in enumerate(data["items"]):
        x, y, w, h = e["x"] + ix, e["y"] + iy, e["w"], e["h"]
        cx1, cy1, cx2, cy2 = e["clip"]
        cx1, cx2, cy1, cy2 = cx1 + ix, cx2 + ix, cy1 + iy, cy2 + iy
        if cx2 <= x or cy2 <= y or cx1 >= x + w or cy1 >= y + h: continue
        top, left = max(0, cy1 - y), max(0, cx1 - x)
        bottom, right = max(0, (y + h) - cy2), max(0, (x + w) - cx2)
        st = [f"left:{x}px;top:{y}px;width:{w}px;height:{h}px", f"z-index:{i}"]
        if top or left or bottom or right: st.append(f"clip-path:inset({top}px {right}px {bottom}px {left}px)")
        if e.get("r"): st.append(f"border-radius:{e['r']}px")
        bt = e["bt"]
        if bt < 1:
            if e.get("gr"):
                g1, g2, rot = e["gr"]
                st.append(f"background:linear-gradient({(rot+90)%360}deg,{rgba(mul(e['bg'],g1),bt)},{rgba(mul(e['bg'],g2),bt)})")
            else:
                st.append(f"background:{rgba(e['bg'], bt)}")
        if e.get("st"):
            c, t, th = e["st"]
            if t < 1: st.append(f"box-shadow:0 0 0 {th}px {rgba(c, t)}")
        inner = ""
        if e.get("t") in ICONS and "BuilderSans" not in e["f"]:
            sz=e["ts"]; col=rgba(e["tc"],e.get("tt",0))
            inner=f'<svg viewBox="0 0 24 24" style="position:absolute;left:{(w-sz)/2}px;top:{(h-sz)/2}px;width:{sz}px;height:{sz}px;fill:none;stroke:{col};stroke-width:1.9;stroke-linecap:round;stroke-linejoin:round;color:{col}">{ICONS[e["t"]]}</svg>'
            e["t"]=""
        if "t" in e and e.get("tt", 0) < 1 and e["t"]:
            pd = e.get("pd") or [0, 0, 0, 0]
            ja = {"Left": "flex-start", "Center": "center", "Right": "flex-end"}[e["xa"]]
            al = {"Top": "flex-start", "Center": "center", "Bottom": "flex-end"}[e["ya"]]
            ta = e["xa"].lower()
            mono = "Code" in e["f"] or "Mono" in e["f"]
            fam = "'DejaVu Sans Mono',monospace" if mono else "'Inter','Noto Color Emoji',sans-serif"
            wrap = "white-space:pre-wrap;" if e["wr"] else "white-space:pre;"
            trunc = "overflow:hidden;text-overflow:ellipsis;" if e["tr"] != "None" else ""
            txt = rich(e["t"]) if "<font" in e["t"] else html.escape(e["t"])
            tb = e.get("tb")
            single = tb and "\n" not in e["t"] and tb[1] <= e["ts"] * 1.6
            tbw = tb[0] if single else ""
            ls = "" if single or mono else ""
            inner = (f'<div style="position:absolute;inset:{pd[1]}px {pd[2]}px {pd[3]}px {pd[0]}px;display:flex;justify-content:{ja};'
                     f'align-items:{al};overflow:hidden;"><span style="{wrap}{trunc}max-width:100%;text-align:{ta};color:{rgba(e["tc"], e.get("tt",0))};'
                     f'font:{fw(e["f"])} {e["ts"]*0.83:.2f}px/{e["ts"]}px {fam};{ls}" data-w="{tbw}">{txt}</span></div>')
        out.append(f'<div style="position:absolute;{";".join(st)}">{inner}</div>')
    return f'<html><body style="margin:0;width:{vw}px;height:{vh}px;position:relative;overflow:hidden">{"".join(out)}</body></html>', vw, vh
async def main(files, outdir):
    async with async_playwright() as p:
        b = await p.chromium.launch()
        for f in files:
            data = json.load(open(f))
            h, vw, vh = page(data)
            pg = await b.new_page(viewport={"width": int(vw), "height": int(vh)}, device_scale_factor=2)
            await pg.set_content(h)
            await pg.wait_for_timeout(200)
            await pg.evaluate("""() => { for (const sp of document.querySelectorAll('span[data-w]')) {
                const w = parseFloat(sp.dataset.w); if (!w) continue;
                const n = Math.max(1, sp.textContent.length); const cur = sp.scrollWidth;
                sp.style.letterSpacing = ((w - cur) / n) + 'px'; } }""")
            await pg.wait_for_timeout(50)
            name = f.rsplit("/", 1)[-1].replace(".json", ".png")
            await pg.screenshot(path=f"{outdir}/{name}")
            await pg.close()
        await b.close()
asyncio.run(main(sys.argv[2:], sys.argv[1]))
