"""Export the same procedural model used by the renderer to an editor-friendly binary glTF."""
import io, json, math, struct, subprocess, tempfile, zlib
from pathlib import Path

root = Path(__file__).resolve().parents[2]
cpp = root / "entry/src/main/cpp"
with tempfile.TemporaryDirectory() as tmp:
    binary = Path(tmp)/"rig"
    subprocess.run(["c++","-std=c++17","-O2","-I",str(cpp),str(cpp/"Model.cpp"),
                    str(Path(__file__).with_name("read-mesh.cpp")),"-o",str(binary)],check=True)
    stream = io.BytesIO(subprocess.check_output([binary]))

def read(fmt):
    n, = struct.unpack("<I",stream.read(4))
    return list(struct.iter_unpack("<"+fmt,stream.read(n*struct.calcsize("<"+fmt))))
count,=struct.unpack('<I',stream.read(4))
meshes = [(read("6f"),read("H")) for _ in range(count)]
poses = [[read("20f") for _ in range(count)] for _ in range(8)]
assert stream.read()==b''
data=bytearray()
g=dict(asset=dict(version='2.0',generator='Chicken Coop / Yard3D'),scene=0,scenes=[],nodes=[],meshes=[],
       materials=[],bufferViews=[],accessors=[],buffers=[])

def view(chunk):
    while len(data)%4:data.append(0)
    g['bufferViews'].append(dict(buffer=0,byteOffset=len(data),byteLength=len(chunk)))
    data.extend(chunk)
    return len(g['bufferViews'])-1

def access(points,kind,fmt='f'):
    chunk=b''.join(struct.pack('<'+str(len(v))+fmt,*v) for v in points)
    a=dict(bufferView=view(chunk),componentType=5126 if fmt=='f' else 5123,count=len(points),type=kind)
    if kind=='VEC3':
        a.update(min=list(map(min,zip(*points))),max=list(map(max,zip(*points))))
    g['accessors'].append(a)
    return len(g['accessors'])-1

def pngpart(tag,content):
    return struct.pack('>I',len(content))+tag+content+struct.pack('>I',zlib.crc32(tag+content))
cloth=b''.join(b'\0'+b''.join(bytes((221,86,109)) if abs(x-32)<4 or abs(y-32)<4 else
                    bytes((176,50,75)) for x in range(64)) for y in range(64))
png=b'\x89PNG\r\n\x1a\n'+pngpart(b'IHDR',struct.pack('>2I5B',64,64,8,2,0,0,0))+pngpart(b'IDAT',zlib.compress(cloth))+pngpart(b'IEND',b'')
g.update(images=[dict(bufferView=view(png),mimeType='image/png')],textures=[dict(source=0)])
mat_ids={}; draw_ids={}; geometry={}
for k,(vs,idx) in enumerate(meshes):
    if not any(p[k] for p in poses): continue
    geometry[k]=(dict(POSITION=access([v[:3] for v in vs],'VEC3'),NORMAL=access([v[3:] for v in vs],'VEC3'),
                      TEXCOORD_0=access([(2.65*v[0]+v[2]*.18,2.65*v[1]+v[0]*.2) for v in vs],'VEC2')),
                 access(idx,'SCALAR','H'))
labels=['Thinking','Putting','Driver','Balance','Walking','Serving','Celebrating','Cooking']
for pose,groups in enumerate(poses):
    children=[]
    for k,parts in enumerate(groups):
        for j,item in enumerate(parts):
            key=item[16:]
            if key not in mat_ids:
                base=dict(roughnessFactor=.73,metallicFactor=0.)
                if key[-1] in (1,11):base.update(baseColorTexture=dict(index=0))
                else:base.update(baseColorFactor=[pow(c,2.2) for c in key[:3]]+[1.])
                mat_ids[key]=len(g['materials'])
                g['materials'].append(dict(pbrMetallicRoughness=base,doubleSided=True))
            mk=(k,mat_ids[key])
            if mk not in draw_ids:
                attrs,indices=geometry[k]
                draw_ids[mk]=len(g['meshes'])
                g['meshes'].append(dict(primitives=[dict(attributes=attrs,indices=indices,material=mk[1])]))
            children.append(len(g['nodes']))
            g['nodes'].append(dict(mesh=draw_ids[mk],matrix=list(item[:16]),name=f"{labels[pose]}_{k}_{j}"))
    g['scenes'].append(dict(name=labels[pose],nodes=[len(g['nodes'])]))
    g['nodes'].append(dict(name='Chicken_'+labels[pose],children=children))
g['buffers']=[dict(byteLength=len(data))]
meta=bytearray(json.dumps(g,separators=(',',':'),allow_nan=False).encode())
while len(meta)%4:meta.append(32)
while len(data)%4:data.append(0)
glb=struct.pack('<4s4I',b'glTF',2,28+len(data)+len(meta),len(meta),0x4e4f534a)+meta+struct.pack('<2I',len(data),0x004e4942)+data
dest=root/'assets/yard3d/Chicken.glb'
dest.write_bytes(glb)
print('Validated GLB',len(glb),'bytes,',len(g['scenes']),'poses,',len(g['meshes']),'shared material/mesh pairs')
