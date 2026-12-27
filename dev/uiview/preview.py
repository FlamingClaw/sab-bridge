"""Lays a dumped instance tree out the way Roblox does (UDim2, anchors, UIListLayout, UIPadding, AutomaticSize.Y, UIScale,
ScrollingFrame clip) and renders it with Chromium. preview.py INDIR OUTDIR [long]   Also reports text that is cut and instance counts."""
import json,sys,os,html,re,asyncio
from PIL import ImageFont
sys.setrecursionlimit(5000)
P='/usr/share/fonts/opentype/inter/Inter-%s.otf'
F={k:ImageFont.truetype(P%k,1000) for k in('Regular','Medium','Bold')}
K=.838
icons=dict(re.findall(r"""['"]?([a-z\-]+)['"]?:'(<[^\n]*?>)'""",open('/home/claude/ui/design/mock.html').read()))
icons['chevron-small-right']='<path d="m10 7 5 5-5 5"/>';icons['triangle-exclamation']='<path d="M12 4 21 19.500H3z"/><path d="M12 10v4M12 16.800v.2"/>'
def en(v): return str(v or '').split('.')[-1]
def wt(font):
    f=en(font)
    return 'Bold' if 'Bold' in f else 'Medium' if 'Medium' in f else 'Regular'
def tw(t,ts,w): return F[w].getlength(t)*ts*K/1000
def runs(p):
    t=p.get('Text','');w=wt(p.get('Font'));ts=p.get('TextSize',14);c=p.get('TextColor3',[0,0,0])
    if not p.get('RichText'): return [(t,ts,w,c)]
    out=[]
    for m in re.finditer(r'<font face="(\w+)" size="(\d+)" color="rgb\((\d+),(\d+),(\d+)\)">(.*?)</font>|([^<]+)',t):
        if m.group(7) is not None: out.append((m.group(7),ts,w,c))
        else: out.append((m.group(6),int(m.group(2)),wt(m.group(1)),[int(m.group(i)) for i in(3,4,5)]))
    return out
def wrap(t,ts,w,width):
    n=0
    for para in t.split('\n'):
        cur=''
        n+=1
        for word in para.split(' '):
            x=(cur+' '+word) if cur else word
            if cur and tw(x,ts,w)>width: n+=1;cur=word
            else: cur=x
    return n
def ch(n,c): return [k for k in n['k'] if k['c']==c]
GUI={'Frame','TextLabel','TextButton','TextBox','ScrollingFrame'}
def pads(n,s):
    p=ch(n,'UIPadding')
    if not p: return [0,0,0,0]
    q=p[0]['p'];return [q.get(k,[0,0])[1]*s for k in('PaddingLeft','PaddingTop','PaddingRight','PaddingBottom')]
def hsize(n,w,ph,s):
    """height of n when its width is w"""
    p=n['p'];sz=p.get('Size',[0,0,0,0]);h=sz[2]*ph+sz[3]*s
    if en(p.get('AutomaticSize')) in('Y','XY'):
        pd=pads(n,s);iw=w-pd[0]-pd[2]
        if n['c'] in('TextLabel','TextButton') and p.get('Text'):
            ts=p.get('TextSize',14)*s
            nl=wrap(p['Text'],ts,wt(p.get('Font')),iw) if p.get('TextWrapped') else p['Text'].count('\n')+1
            h=max(h,nl*ts+pd[1]+pd[3])
        h=max(h,content(n,iw,s)+pd[1]+pd[3])
    return h
def content(n,iw,s):
    kids=[k for k in n['k'] if k['c'] in GUI and k['p'].get('Visible',True)]
    ll=ch(n,'UIListLayout')
    if ll:
        gap=ll[0]['p'].get('Padding',[0,0])[1]*s
        return sum(hsize(k,k['p'].get('Size',[0,0,0,0])[0]*iw+k['p'].get('Size',[0,0,0,0])[1]*s,0,s) for k in kids)+gap*max(0,len(kids)-1)
    m=0
    for k in kids:
        q=k['p'];ps=q.get('Position',[0,0,0,0])
        if ps[2]: continue
        m=max(m,ps[3]*s+hsize(k,q.get('Size',[0,0,0,0])[0]*iw+q.get('Size',[0,0,0,0])[1]*s,0,s))
    return m
out=[];warn=[];vis=0
def inter(a,b): return (max(a[0],b[0]),max(a[1],b[1]),min(a[2],b[2]),min(a[3],b[3]))
def draw(n,x,y,w,h,s,clip,path,LONG):
    global vis
    p=n['p'];z=n.get('z',0)
    if n['n']=='cfgName': print('cfgName at',round(x),round(y))
    sc=ch(n,'UIScale')
    if sc and n['n']=='Root': s2=sc[0]['p'].get('Scale',1);w*=s2;h*=s2;s*=s2
    on=x<clip[2] and y<clip[3] and x+w>clip[0] and y+h>clip[1]
    bt=p.get('BackgroundTransparency',0)
    if on:
        vis+=1
        r=0
        c=ch(n,'UICorner')
        if c: r=min(c[0]['p'].get('CornerRadius',[0,0])[1]*s,min(w,h)/2)
        st=[f'left:{x:.2f}px;top:{y:.2f}px;width:{max(0,w):.2f}px;height:{max(0,h):.2f}px;border-radius:{r:.1f}px']
        if clip[0]>x or clip[1]>y or clip[2]<x+w or clip[3]<y+h: st.append(f'clip-path:inset({max(0,clip[1]-y):.1f}px {max(0,x+w-clip[2]):.1f}px {max(0,y+h-clip[3]):.1f}px {max(0,clip[0]-x):.1f}px)')
        if bt<1:
            b=p.get('BackgroundColor3',[255,255,255]);st.append(f'background:rgba({b[0]},{b[1]},{b[2]},{1-bt:.2f})')
        k=ch(n,'UIStroke')
        if k: st.append(f"box-shadow:0 0 0 1px rgba(0,0,0,{1-k[0]['p'].get('Transparency',0):.2f})")
        t=p.get('Text','') or ''
        col=p.get('TextColor3',[255,255,255]);inn=''
        if n['c']=='TextBox' and not t: t=p.get('PlaceholderText','');col=p.get('PlaceholderColor3',col)
        if t and p.get('TextTransparency',0)<1:
            a=1-p.get('TextTransparency',0);pd=pads(n,s)
            if p.get('FontFace'):
                bold='Bold' in p['FontFace']['weight'];g=icons.get(t,'<rect x="3" y="3" width="18" height="18" fill="red"/>')
                if t not in icons: warn.append(('icon?',t))
                ts=p['TextSize']*s
                inn=f'<svg viewBox="0 0 24 24" style="position:absolute;left:{(w-ts)/2:.1f}px;top:{(h-ts)/2:.1f}px;width:{ts}px;height:{ts}px;color:rgba({col[0]},{col[1]},{col[2]},{a})" fill="none" stroke="currentColor" stroke-width="{2.3 if bold else 1.8}" stroke-linecap="round" stroke-linejoin="round">{g}</svg>'
            else:
                q=dict(p);q['Text']=t;q['TextColor3']=col
                rr=runs(q);ts=p.get('TextSize',14)*s;iw=w-pd[0]-pd[2]
                full=sum(tw(a_,b_*s,c_) for a_,b_,c_,_ in rr)
                wr=p.get('TextWrapped')
                if not wr and full>iw+.5: warn.append((path+'/'+n['n'],t[:60],f'{full:.0f}>{iw:.0f}'))
                if wr:
                    nl=wrap(t,ts,wt(p.get('Font')),iw)
                    if nl*ts>h-pd[1]-pd[3]+1: warn.append((path,'WRAP '+t[:50],f'{nl} lines in {h:.0f}'))
                ja={'Left':'flex-start','Right':'flex-end'}.get(en(p.get('TextXAlignment','Center')),'center')
                al={'Top':'flex-start','Bottom':'flex-end'}.get(en(p.get('TextYAlignment','Center')),'center')
                sp=''.join(f'<span style="font-size:{b_*s*K:.2f}px;font-weight:{ {"Bold":700,"Medium":500,"Regular":400}[c_]};color:rgba({d_[0]},{d_[1]},{d_[2]},{a})">{html.escape(a_)}</span>' for a_,b_,c_,d_ in rr)
                inn=f'<div style="position:absolute;left:{pd[0]}px;right:{pd[2]}px;top:{pd[1]}px;bottom:{pd[3]}px;display:flex;justify-content:{ja};align-items:{al};overflow:hidden"><div style="line-height:{ts}px;text-align:{en(p.get("TextXAlignment","Center")).lower()};white-space:{"pre-wrap" if wr else "pre"};overflow:hidden;text-overflow:ellipsis;max-width:100%">{sp}</div></div>'
        out.append(f'<div style="position:absolute;{";".join(st)}">{inn}</div>')
    pd=pads(n,s);ix,iy,iw,ih=x+pd[0],y+pd[1],w-pd[0]-pd[2],h-pd[1]-pd[3]
    c2=clip
    if n['c']=='ScrollingFrame':
        c2=inter(clip,(x,y,x+w,y+h))
        cv=content(n,iw,s)+pd[1]+pd[3]
        if cv>h and on:
            b=p.get('ScrollBarImageColor3',[90,90,90]);out.append(f'<div style="position:absolute;left:{x+w-4*s}px;top:{y}px;width:{4*s}px;height:{h*h/cv:.0f}px;border-radius:2px;background:rgb({b[0]},{b[1]},{b[2]})"></div>')
    if n['c']=='ScrollingFrame': iy-=p.get('CanvasPosition',[0,0])[1]*s
    kids=[k for k in n['k'] if k['c'] in GUI and k['p'].get('Visible',True)]
    ll=ch(n,'UIListLayout')
    if ll:
        gap=ll[0]['p'].get('Padding',[0,0])[1]*s;kids=sorted(kids,key=lambda k:k['p'].get('LayoutOrder',0));yy=iy
        for k in kids:
            q=k['p'].get('Size',[0,0,0,0]);kw=q[0]*iw+q[1]*s;kh=hsize(k,kw,ih,s)
            draw(k,ix,yy,kw,kh,s,c2,path+'/'+n['n'],LONG);yy+=kh+gap
    else:
        for k in sorted(kids,key=lambda k:k['p'].get('ZIndex',1)):
            q=k['p'];sz=q.get('Size',[0,0,0,0]);ps=q.get('Position',[0,0,0,0]);kw=sz[0]*iw+sz[1]*s;kh=hsize(k,kw,ih,s)
            an=q.get('AnchorPoint',[0,0])
            draw(k,ix+ps[0]*iw+ps[1]*s-an[0]*kw,iy+ps[2]*ih+ps[3]*s-an[1]*kh,kw,kh,s,c2,path+'/'+n['n'],LONG)
def find(n,name):
    if n['n']==name: return n
    for k in n['k']:
        r=find(k,name)
        if r: return r
async def main(ind,outd,LONG):
    global out,warn,vis
    from playwright.async_api import async_playwright
    os.makedirs(outd,exist_ok=True)
    async with async_playwright() as pw:
        b=await pw.chromium.launch()
        for f in sorted(os.listdir(ind)):
            if not f.endswith('.json'): continue
            d=json.load(open(f'{ind}/{f}'));out=[];warn=[];vis=0
            vw,vh=d['vw'],d['vh'];root=find(d['guis'][0],'Root');H=vh
            if LONG:
                sz=root['p']['Size'];body=find(root,'Window')
                pane=[k for k in body['k'] if k['c']=='ScrollingFrame' and k['p'].get('Visible',True)]
                if not pane or not root['p'].get('Visible',True): continue
                pane=pane[0];w=sz[1]+pane['p']['Size'][1];pd=pads(pane,1);need=content(pane,w-pd[0]-pd[2],1)+pd[1]+pd[3]+pane['p']['Position'][3]
                sz[3]=max(sz[3],need+2);root['p']['Position']=[0,20,0,20];H=int(sz[3]+40);vw=sz[1]+40
            for g in d['guis']:
                if LONG and g is d['guis'][1]: continue
                for k in sorted([k for k in g['k'] if k['c'] in GUI and k['p'].get('Visible',True)],key=lambda k:k['p'].get('ZIndex',1)):
                    q=k['p'];sz=q['Size'];ps=q['Position']
                    draw(k,ps[0]*vw+ps[1],ps[2]*H+ps[3],sz[0]*vw+sz[1],sz[2]*H+sz[3],1,(0,0,vw,H),'',LONG)
            pg=await b.new_page(viewport={'width':int(vw),'height':int(H)},device_scale_factor=1 if LONG else 2)
            await pg.set_content(f'<body style="margin:0;width:{vw}px;height:{H}px;position:relative;overflow:hidden;font-family:Inter;background:linear-gradient(180deg,#86b7dc 0,#bcd8e6 44%,#93b573 44.2%,#6f985a 100%)">{"".join(out)}</body>')
            nm=f[:-5]+('-long' if LONG else '')
            await pg.screenshot(path=f'{outd}/{nm}.png');await pg.close()
            print(f'{nm}: {d["count"]} instances, {vis} gui objects on screen')
            for x in warn: print('   ',x)
        await b.close()
asyncio.run(main(sys.argv[1],sys.argv[2],len(sys.argv)>3))
