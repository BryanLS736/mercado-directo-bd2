"""Extrae los INSERT ALL del script de datos de Oracle y los guarda como CSV (uno por tabla)."""
import re,csv,sys,collections
SRC,OUT=sys.argv[1],sys.argv[2]
pat=re.compile(r"\s*INTO (\w+) \(([^)]*)\) VALUES \((.*)\)\s*$")
def tokens(v):
    out=[];i=0;n=len(v)
    while i<n:
        while i<n and v[i] in ' ,': 
            if v[i]==',' and out==[] : pass
            i+=1
        if i>=n: break
        if v[i]=="'":
            j=i+1;s=[]
            while True:
                if v[j]=="'":
                    if j+1<n and v[j+1]=="'": s.append("'");j+=2;continue
                    break
                s.append(v[j]);j+=1
            out.append(''.join(s));i=j+1
        else:
            j=i
            while j<n and v[j]!=',': j+=1
            raw=v[i:j].strip()
            m=re.match(r"(TIMESTAMP|DATE) '([^']*)'$",raw)
            if raw=='NULL': out.append(None)
            elif m: out.append(m.group(2))
            else: out.append(raw)
            i=j
    return out
files={};writers={};cnt=collections.Counter()
for line in open(SRC,encoding='utf-8'):
    m=pat.match(line)
    if not m: continue
    t,cols,vals=m.groups(); cols=[c.strip() for c in cols.split(',')]
    row=tokens(vals)
    assert len(row)==len(cols),(t,len(row),len(cols),vals[:120])
    if t not in writers:
        files[t]=open(f"{OUT}/{t}.csv",'w',encoding='utf-8',newline='')
        writers[t]=csv.writer(files[t],lineterminator='\n'); writers[t].writerow(cols)
    writers[t].writerow(['' if x is None else x for x in row]); cnt[t]+=1
for f in files.values(): f.close()
print(dict(cnt))
