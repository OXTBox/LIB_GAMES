import re,sys
t=open(sys.argv[1]).read()
blocks=t.split('#### ')[1:]
rows=[]
def cnt(s):
    n=0
    for w in s.split():
        w=w.split('(')[0]; m=re.search(r'x(\d+)$',w)
        n+=int(m.group(1)) if m else 0
    return n
for b in blocks:
    name=b.split('\n')[0].strip()
    def g(k):
        m=re.search(r'^'+re.escape(k)+r'[ \t]*(.*)$',b,re.M); return m.group(1).strip() if m else ''
    modes=re.findall(r'mode (\d): (\d+) points, (\d+) ms',b)
    pts={m:int(p) for m,p,_ in modes}; ms={m:int(x) for m,_,x in modes}
    cl=g('closed:'); op=g('open faces (closed faces/all):'); wl=g('lines only:'); hd=g('hand edges:')
    err='FAIL' in b or 'ERROR' in b
    rows.append((name,g('objects:'),cnt(cl),cnt(op),cnt(wl),cnt(hd),pts.get('0'),pts.get('1'),pts.get('3'),ms.get('0'),ms.get('3'),'ERR' if err or not modes else ''))
print('game objs closed open lines hand | p0 p1 p3 | ms0 ms3')
for r in sorted(rows): print(*r)
