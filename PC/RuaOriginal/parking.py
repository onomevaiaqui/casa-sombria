import bpy as b,numpy as np
from mathutils import Matrix,Vector
from pathlib import Path
b.ops.wm.open_mainfile(filepath=str(Path('RuaServico.blend').resolve()))
s=b.context.scene
s.timeline_markers.clear()
# Vehicles are baked into the approved parking plates.
for obj in s.objects:
 p=obj.location
 if obj.type=="MESH" and 8.1<p.x<12.96 and 10.29<p.y<22.56 and .16<p.z<2.6:obj.hide_render=True
for n in [133,143,80,117]:
 m=np.array([list(map(float,l.split()[1:]))for l in open('cidade.txt')if l.startswith(str(n)+'\t')])[[0,1,3]]
 p=-np.linalg.solve(m[:,:3],m[:,3])+[44,80,0]
 r=m[:,:3]/np.linalg.norm(m[:,:3],axis=1)[:,None];r[2]*=-1
 b.ops.object.camera_add(location=p);o=b.context.object;o.rotation_euler=Matrix(r.T.tolist()).to_euler()
 o.data.lens=18*np.linalg.norm(m[0,:3]);s.camera=o
 s.render.filepath=str(Path('Novo'+str(n)+'.png').resolve());b.ops.render.render(write_still=True)
 if n in (133,143,80,117):
  b.context.view_layer.update()
  src=open('rua.py').read();cams=[o];floor=b.data.materials['Asfalto']
  exec(src[src.index("with open('depth.lua'"):].replace("depth.lua","z%d.depth"%n).replace('dist*8','dist*10').replace('255,max','255,max').replace('else 100','else 25.5'))
