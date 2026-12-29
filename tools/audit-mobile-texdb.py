#!/usr/bin/env python3
from __future__ import annotations
import json, re, struct, shutil
from pathlib import Path

ROOT=Path("assets/txd-extracted")
OUT=Path("assets/txd-audit")
OUT.mkdir(parents=True,exist_ok=True)
ENC={0x1401:"RGBA8888",0x8033:"RGBA4444",0x8363:"RGB565",0x83F0:"DXT1",0x83F3:"DXT5",0x8C02:"PVRTC"}
TARGETS=["blkdot","radar_LocoSyndicate","radar_pizza","radar_diner","radar_girlfriend","radar_tshirt","radar_hostpital","radar_centre","right","left","shoot_LD_SPAC"]

def hash16(name):
    h=0
    for b in name.encode("utf-8"): h=(h+(h<<5)+b)&0xffffffff
    h=(h+(h>>5))&0xffffffff
    return h&0xffff

def parse_txt(path):
    rows=[]
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        m=re.match(r'^"([^"]+)"(.*)$',line)
        if not m: continue
        name,tail=m.group(1),m.group(2)
        def prop(k):
            x=re.search(r'\b'+re.escape(k)+r'=([^\s"]+)',tail)
            return x.group(1) if x else None
        w=prop("width"); h=prop("height")
        rows.append({"name":name,"affiliate":prop("affiliate"),
          "width":int(w) if w and w.isdigit() else None,
          "height":int(h) if h and h.isdigit() else None})
    return rows

def real_dat(path):
    if path.exists(): return path
    parts=sorted(path.parent.glob(path.name+".part*"))
    if not parts: return path
    dest=Path("/tmp/txd-audit-reassembled")/path.parent.name/path.name
    dest.parent.mkdir(parents=True,exist_ok=True)
    with dest.open("wb") as out:
        for part in parts:
            with part.open("rb") as src: shutil.copyfileobj(src,out,8*1024*1024)
    return dest

def en(tag): return ">" if tag.lower() in ("ps3","360") else "<"
def mip_size(enc,w,h):
    if enc==0x1401:return w*h*4
    if enc in (0x8033,0x8363):return w*h*2
    if enc==0x83F0:return ((w+3)//4)*((h+3)//4)*8
    if enc==0x83F3:return ((w+3)//4)*((h+3)//4)*16
    return 0

def total_size(enc,w,h,mips,ps3):
    total=mip_size(enc,w,h)
    if not mips or not total:return total
    if not ps3 and enc in (0x83F0,0x83F3):
        while w>4 and h>4:
            w=max(1,w//2); h=max(1,h//2); total+=mip_size(enc,w,h)
    else:
        while w>1 or h>1:
            w=max(1,w//2); h=max(1,h//2); total+=mip_size(enc,w,h)
    return total

def rle_decode(data,expected,block,endian):
    if len(data)<4:raise ValueError("RLE header truncated")
    control=data[3] if endian==">" else data[0]
    block=max(4,block); pos=4; out=bytearray()
    while pos<len(data) and len(out)<expected:
        if data[pos]!=control:
            copy=min(block,expected-len(out))
            if pos+copy>len(data):raise ValueError("RLE literal truncated")
            out.extend(data[pos:pos+copy]);pos+=block
        else:
            if pos+2+block>len(data):raise ValueError("RLE repeat truncated")
            count=data[pos+1];pos+=2
            out.extend(data[pos:pos+block]*count);pos+=block
    if len(out)<expected:raise ValueError(f"RLE length {len(out)} shorter than {expected}")
    return bytes(out[:expected])

def record(dat,off,tag,decode=False):
    endian=en(tag)
    if off<0 or off+16>len(dat):raise ValueError("header out of bounds")
    h,enc,w,hm,stored,rle=struct.unpack_from(endian+"HHHHII",dat,off)
    ps3=tag.lower()=="ps3"
    console_style=tag.lower() in ("ps3","360")
    height=((hm&0x7fff)//2) if console_style else (hm&0x7fff)
    mips=bool(hm&1) if console_style else bool(hm&0x8000)
    if not w or not height:raise ValueError("zero dimensions")
    if stored<4 or off+12+stored>len(dat):raise ValueError("payload out of bounds")
    size=total_size(enc,w,height,mips,ps3)
    block={0x83f0:8,0x83f3:16,0x1401:4,0x8033:2,0x8363:2}.get(enc,4)
    body=dat[off+12:off+12+stored]
    if decode and size:
        pix=rle_decode(body,size,block,endian) if rle else body[4:]
        if len(pix)<mip_size(enc,w,height):raise ValueError("pixel payload too short")
    elif enc==0x8c02 and not decode:
        # PVRTC is structurally checked but not decoded by this script.
        pix=b""
    elif size:
        # During whole-pack audit, leave RLE/raw pixels opaque; offsets, hashes and spans are still checked.
        pix=b""
    else:
        raise ValueError("unsupported encoding "+hex(enc))
    return {"hash":h,"enc":enc,"w":w,"h":height,"stored":stored,"rle":rle,"span":12+stored,"pixels":pix[:mip_size(enc,w,height)]}

def audit_tmb(path,entries,offsets,tag):
    if not path.exists():return {"status":"missing","records":0,"errors":[]}
    data=path.read_bytes(); pos=0; recs=[]; errors=[]; endian=en(tag)
    while pos<len(data):
        if len(data)-pos<12:errors.append(f"truncated header at {pos}");break
        h,enc,w,hm,stored,rle=struct.unpack_from(endian+"HHHHII",data,pos)
        if stored<4 or pos+12+stored>len(data):errors.append(f"bad record size at {pos}");break
        recs.append(h);pos+=12+stored
    expected=[i for i,x in enumerate(entries) if offsets[i]>=0]
    if len(recs)!=len(expected):errors.append(f"record count {len(recs)} != {len(expected)}")
    for j,i in enumerate(expected[:len(recs)]):
        if recs[j]!=hash16(entries[i]["name"]):errors.append(f"hash mismatch for {entries[i]['name']} at TMB record {j}")
    return {"status":"failed" if errors else "ok","records":len(recs),"errors":errors}

def decode_image(payload,enc,w,h,endian):
    from PIL import Image
    if enc==0x1401:return Image.frombytes("RGBA",(w,h),payload[:w*h*4])
    if enc in (0x8033,0x8363):
        out=bytearray(w*h*4)
        for i in range(w*h):
            v=struct.unpack_from(endian+"H",payload,i*2)[0]
            if enc==0x8363:
                r=(v>>11)&31;g=(v>>5)&63;b=v&31
                c=((r<<3)|(r>>2),(g<<2)|(g>>4),(b<<3)|(b>>2),255)
            else:c=(((v>>12)&15)*17,((v>>8)&15)*17,((v>>4)&15)*17,(v&15)*17)
            out[i*4:i*4+4]=bytes(c)
        return Image.frombytes("RGBA",(w,h),bytes(out))
    if enc not in (0x83f0,0x83f3):raise ValueError("decoder not implemented for "+ENC.get(enc,hex(enc)))
    out=bytearray(w*h*4);pos=0;dxt5=enc==0x83f3
    def c565(v):
        r=(v>>11)&31;g=(v>>5)&63;b=v&31
        return ((r<<3)|(r>>2),(g<<2)|(g>>4),(b<<3)|(b>>2),255)
    for by in range((h+3)//4):
      for bx in range((w+3)//4):
        if dxt5:
            a0,a1=payload[pos],payload[pos+1];ab=int.from_bytes(payload[pos+2:pos+8],"little")
            al=[a0,a1]
            if a0>a1:al += [((7-i)*a0+i*a1)//7 for i in range(1,7)]
            else:al += [((5-i)*a0+i*a1)//5 for i in range(1,5)]+[0,255]
            cp=pos+8
        else:al=None;cp=pos
        c0,c1=struct.unpack_from("<HH",payload,cp);bits=struct.unpack_from("<I",payload,cp+4)[0]
        p0,p1=c565(c0),c565(c1)
        if c0>c1 or dxt5:
            pal=[p0,p1,tuple((2*p0[i]+p1[i])//3 for i in range(3))+(255,),tuple((p0[i]+2*p1[i])//3 for i in range(3))+(255,)]
        else:pal=[p0,p1,tuple((p0[i]+p1[i])//2 for i in range(3))+(255,),(0,0,0,0)]
        for py in range(4):
          for px in range(4):
            n=py*4+px; c=list(pal[(bits>>(2*n))&3])
            if dxt5:c[3]=al[(ab>>(3*n))&7]
            x=bx*4+px;y=by*4+py
            if x<w and y<h:
                p=(y*w+x)*4;out[p:p+4]=bytes(c)
        pos+=16 if dxt5 else 8
    return Image.frombytes("RGBA",(w,h),bytes(out))

def main():
    report={"databases":[],"orphans":[],"exports":[],"errors":[],"warnings":[]}
    txts=sorted(ROOT.rglob("*.txt"))
    txtmap={p.parent/p.stem:p for p in txts}
    dats=sorted(ROOT.rglob("*.dat"))
    # The extraction workflow splits files above GitHub's per-file limit.
    # Reconstruct each split DAT during audit so large packs are not silently skipped.
    split_bases={Path(str(p).rsplit(".part",1)[0]) for p in ROOT.rglob("*.dat.part*")}
    dats=sorted(set(dats)|split_bases)
    paired=set()
    for src in dats:
        bits=src.name.split(".")
        if len(bits)<3:continue
        base=src.parent/".".join(bits[:-2]);tag=bits[-2]
        txt=txtmap.get(base);toc=src.with_suffix(".toc")
        if not txt or not toc.exists():
            report["orphans"].append({"dat":str(src),"txt":bool(txt),"toc":toc.exists()});continue
        paired.add(src)
        try:
            entries=parse_txt(txt);dp=real_dat(src);size=dp.stat().st_size;raw=dp.read_bytes();endian=en(tag);tb=toc.read_bytes()
            db={"database":str(base),"tag":tag,"txt_entries":len(entries),"dat_bytes":size,"records":0,"rle_records":0,"encodings":{},"errors":[],"warnings":[]}
            offsets=[]
            if len(tb)<4 or (len(tb)-4)%4:db["errors"].append("malformed TOC")
            else:
                declared=struct.unpack_from(endian+"I",tb,0)[0]
                offsets=list(struct.unpack_from(endian+str((len(tb)-4)//4)+"i",tb,4))
                if declared!=size:db["errors"].append(f"TOC size {declared} != DAT {size}")
                if len(offsets)!=len(entries):db["errors"].append(f"TOC offsets {len(offsets)} != TXT rows {len(entries)}")
            prev_end=0
            for i,x in enumerate(entries):
                if i>=len(offsets):break
                off=offsets[i]
                if x["affiliate"]:
                    if off>=0:db["errors"].append(f"affiliate {x['name']} unexpectedly has offset {off}")
                    continue
                if off<0:db["errors"].append(f"{x['name']} has negative offset");continue
                if off<prev_end:db["errors"].append(f"record overlap/order at {x['name']}")
                try:
                    r=record(raw,off,tag)
                    if r["hash"]!=hash16(x["name"]):db["errors"].append(f"DAT hash mismatch: {x['name']}")
                    if r["enc"]!=0x8c02:
                        if x["width"] and x["width"]!=r["w"]:db["warnings"].append(f"{x['name']} TXT width {x['width']} != DAT {r['w']}")
                        if x["height"] and x["height"]!=r["h"]:db["warnings"].append(f"{x['name']} TXT height {x['height']} != DAT {r['h']}")
                    key=ENC.get(r["enc"],hex(r["enc"]));db["encodings"][key]=db["encodings"].get(key,0)+1
                    if r["rle"]:db["rle_records"]+=1
                    db["records"]+=1;prev_end=off+r["span"]
                except Exception as ex:db["errors"].append(f"{x['name']} at {off}: {ex}")
            if len(offsets)==len(entries):
                for i,x in enumerate(entries):
                    off=offsets[i]
                    if off<0:continue
                    nxt=next((v for v in offsets[i+1:] if v>=0),size)
                    try:
                        if off+record(raw,off,tag)["span"]!=nxt:db["warnings"].append(f"boundary mismatch after {x['name']}")
                    except:pass
            tmb=audit_tmb(src.with_suffix(".tmb"),entries,offsets,tag) if len(offsets)==len(entries) else {"status":"not_checked","records":0,"errors":[]}
            db["tmb"]=tmb
            has_unsupported=any(k not in ("RGBA8888","RGBA4444","RGB565","DXT1","DXT5") for k in db["encodings"])
            if db["rle_records"]: db["warnings"].append(f"{db['rle_records']} RLE payloads structurally checked but not fully decoded")
            if has_unsupported: db["warnings"].append("PVRTC/other encoded records validated structurally but not decoded")
            db["status"]="failed" if db["errors"] or tmb["status"]=="failed" else ("warning" if db["warnings"] or tmb["status"]=="missing" else "passed")
            report["databases"].append(db)
            report["errors"] += [f"{base.name}.{tag}: {e}" for e in db["errors"]]
            report["warnings"] += [f"{base.name}.{tag}: {e}" for e in db["warnings"]]
            report["errors"] += [f"{base.name}.{tag}.tmb: {e}" for e in tmb["errors"]]
        except Exception as ex:report["errors"].append(f"{src}: {ex}")
    # Export required sprites from txd.etc.
    txt=ROOT/"txd"/"txd.txt";src=ROOT/"txd"/"txd.etc.dat";toc=ROOT/"txd"/"txd.etc.toc"
    try:
        entries=parse_txt(txt);dp=real_dat(src);raw=dp.read_bytes();tb=toc.read_bytes()
        offsets=list(struct.unpack_from("<"+str((len(tb)-4)//4)+"i",tb,4));byname={x["name"]:i for i,x in enumerate(entries)}
        for name in TARGETS:
            if name not in byname:
                report["exports"].append({"name":name,"status":"not_found"});continue
            i=byname[name];off=offsets[i]
            if off<0:
                report["exports"].append({"name":name,"status":"affiliate","target":entries[i]["affiliate"]});continue
            try:
                r=record(raw,off,"etc",True);img=decode_image(r["pixels"],r["enc"],r["w"],r["h"],"<")
                path=OUT/"sprites"/(re.sub(r"[^A-Za-z0-9_.-]","_",name)+".png")
                path.parent.mkdir(parents=True,exist_ok=True);img.save(path,optimize=True)
                report["exports"].append({"name":name,"status":"exported","file":str(path),"size":[r["w"],r["h"]],"encoding":ENC.get(r["enc"],hex(r["enc"])),"alpha_extrema":img.getchannel("A").getextrema()})
            except Exception as ex:report["exports"].append({"name":name,"status":"failed","error":str(ex)})
        if "radar_hospital" not in byname and "radar_hostpital" in byname:
            report["warnings"].append("Texture index spelling is radar_hostpital, not radar_hospital")
    except Exception as ex:report["errors"].append("sprite export: "+str(ex))
    total={"txt_indexes":len(txts),"dat_toc_pairs":len(report["databases"]),
      "passed":sum(x["status"]=="passed" for x in report["databases"]),
      "warning":sum(x["status"]=="warning" for x in report["databases"]),
      "failed":sum(x["status"]=="failed" for x in report["databases"]),
      "records_checked":sum(x["records"] for x in report["databases"]),
      "orphan_dat":len(report["orphans"]),"exported_sprites":sum(x["status"]=="exported" for x in report["exports"]),
      "structurally_consistent":sum(x["status"]!="failed" for x in report["databases"]),
      "structural_failures":sum(x["status"]=="failed" for x in report["databases"])}
    report["totals"]=total
    (OUT/"audit-report.json").write_text(json.dumps(report,indent=2),encoding="utf-8")
    md=["# Mobile TexDB Audit","",f"- TXT indexes: {total['txt_indexes']}",f"- DAT/TOC pairs: {total['dat_toc_pairs']}",f"- Structurally consistent / failed: {total['structurally_consistent']} / {total['structural_failures']}",f"- Passed / warning / failed: {total['passed']} / {total['warning']} / {total['failed']}",f"- Records checked: {total['records_checked']}",f"- Orphan DAT: {total['orphan_dat']}",f"- Exported sprites: {total['exported_sprites']}","","## Database results"]
    for db in report["databases"]:
        md.append(f"- {Path(db['database']).name}.{db['tag']}: {db['status']}; records={db['records']}; RLE={db['rle_records']}; encodings={db['encodings']}; TMB={db['tmb']['status']}")
        md.extend(["  ERROR: "+x for x in db["errors"]]);md.extend(["  WARNING: "+x for x in db["warnings"]])
    md += ["","## Sprite exports"]
    for x in report["exports"]:md.append(f"- {x['name']}: {x['status']}"+(f" ({x.get('error')})" if x.get("error") else ""))
    md += ["","## Global errors"]+["- "+x for x in report["errors"]]+["","## Global warnings"]+["- "+x for x in report["warnings"]]
    (OUT/"audit-summary.md").write_text("\n".join(md)+"\n",encoding="utf-8")
    print(json.dumps(total,indent=2))
    if report["errors"]:print("ERRORS:",*report["errors"],sep="\n")
    if report["warnings"]:print("WARNINGS:",*report["warnings"],sep="\n")
    if total["failed"]:raise SystemExit(2)

if __name__=="__main__":main()
