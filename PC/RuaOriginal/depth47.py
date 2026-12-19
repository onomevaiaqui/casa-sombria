from scene47 import *
from mathutils.bvhtree import BVHTree
mats=open('v46/mat.lua').readlines()[:-1]
lines=open('v46/depth.lua').readlines()[:-1]
for k,o in zip(ids,cams):
 setup(k,o)
 m=o.calc_matrix_camera(b.context.evaluated_depsgraph_get(),x=480,y=270)@o.matrix_world.inverted()@Matrix.Translation((44,80,0))
 line='{m={'+','.join('{'+','.join(str(x)for x in row)+'}'for row in m)+'}},\n'
 if k==9:mats[k]=line
 else:mats.append(line)
 verts=[];faces=[]
 for p in s.objects:
  if p.hide_render or p.type!='MESH':continue
  x,y,z=p.location
  if not(-15<x<-4 and 9<y<31 and .94<z<5.4):continue
  if p.name.startswith(('Bezier','Cylinder','Lid','Curve')):continue
  off=len(verts);verts.extend(p.matrix_world@v.co for v in p.data.vertices)
  faces.extend(tuple(off+i for i in f.vertices) for f in p.data.polygons)
 tree=BVHTree.FromPolygons(verts,faces)
 origin=o.matrix_world.translation
 basis=o.matrix_world.to_3x3()
 z=o.data.lens/36*480
 depths=[]
 for j in range(68):
  for i in range(120):
   v=basis@Vector(((4*i+2-240)/z,(135-(j+.5)*270/68)/z,-1))
   pt=tree.ray_cast(origin,v)[0]
   dist=(pt-origin).dot(basis@Vector((0,0,-1))) if pt else 100
   depths.append(min(255,max(0,round(dist*8))))
 line='"'+''.join(chr(92)+'%03d'%x for x in depths)+'",'+chr(10)
 if k==9:lines[k]=line
 else:lines.append(line)
 print(k,len(verts),flush=True)
open('mat.lua','w').writelines(mats+['}\n'])
open('depth.lua','w').writelines(lines+['}\n'])
