from pathlib import Path
import bpy as b
from mathutils import Vector,Matrix
D=Path.home()/'Documents/Casa Sombria - Assets/Mercado Kennedy/Depósito 03'
b.ops.wm.open_mainfile(filepath=str(D/'Deposito-B.blend'))
s=b.context.scene
import math,os,sys
from math import pi
s.timeline_markers.clear()
s.camera=b.data.objects['Deposito']
def dup(o,dy):
 p=o.copy();s.collection.objects.link(p);p.location.y+=dy;return p
def block(name,loc,size,mat):
 import bmesh;mesh=b.data.meshes.new(name);bm=bmesh.new();bmesh.ops.create_cube(bm,size=1);bm.to_mesh(mesh);bm.free()
 p=b.data.objects.new(name,mesh);s.collection.objects.link(p);p.location=loc;p.scale=size;p.data.materials.append(b.data.materials[mat]);return p
def light(loc,color,power,rad):
 d=b.data.lights.new('Lamp47','POINT');d.color=color;d.energy=power;d.shadow_soft_size=rad
 o=b.data.objects.new('Lamp47',d);o.location=loc;s.collection.objects.link(o)
for o in list(s.objects):
 if o.name.startswith(('D03_gas','D03_small')):b.data.objects.remove(o,do_unlink=True);continue
 if o.name.startswith('D03_') and abs(o.location.x+9.06)<.02 and o.location.y>15:
  o.location.x+=.32;o.location.y+=.08
for n in ['Tijolo.003','Tijolo.005','Concreto.012','Concreto.013','Luz.006','Luz.007']:
 dup(b.data.objects[n],10)
with b.data.libraries.load(str(D/'Deposito-A.blend')) as (src,dst):
 dst.objects=[n for n in src.objects if n.startswith('D03_')]
for o in dst.objects:
 x,y,z=o.location
 if y<14 and x>-9 and y>12 and o.type=='MESH':continue
 if y<12 and x<-8.6:o.location.x-=1.94
 if y<13.5 and x<-9 and o.name.startswith('D03_drum'):continue
 s.collection.objects.link(o);o.location.y+=10;o.name='D05_'+o.name
# Opening through the shared wall.
wall=b.data.objects['Tijolo.005']
mat=wall.data.materials[0].name
b.data.objects.remove(wall,do_unlink=True)
for a,e in [(-14.46,-10.52),(-9.28,-5.26)]:
 block('Divisoria',((a+e)/2,20,3.34),(e-a,.24,4.9),mat)
block('Verga',(-9.9,20,3.94),(1.24,.24,3.70),mat)
def vent(name,ys):
 b.ops.import_scene.gltf(filepath=str(D/'PSX_Horror_Vent_Crawl_Kit/Models/GLB'/(name+'.glb')))
 o=next(v for v in b.context.selected_objects if v.type=='MESH')
 o.matrix_world=Matrix.Translation((-9.9,ys,.925))@Matrix.Diagonal((1.18,.84,1.17,1))@o.matrix_world
 return o
vent('Duct_Straight_1m_Rusty',20)
gate=[vent('Vent_Cover',19.54)]
for x in [-10.43,-9.37]:
 for z in [1.02,2.04]:gate.append(block('Parafuso',(x,19.48,z),(.064,.054,.064),'Ferro'))
light((-9.91,18.8,2.42),(.84,.55,.32),46,.21)
light((-9.95,19.25,3.63),(1,.52,.22),83,.25)
light((-10.2,20.6,3.2),(.34,.69,.85),85,.32)
# Interior shutter, covering the inside face of the facade.
shutter=dup(b.data.objects['Porta.004'],0);shutter.location.x=-5.69
for z in [1+i*.135 for i in range(27)]:block('Lamina',(-5.78,25,z),(.034,4.04,.023),'Ferro')
for y in [22.96,27.04]:block('Guia',(-5.78,y,2.77),(.14,.13,3.76),'Ferro')
light((-6.7,23.1,3.64),(.89,.87,.69),122,.35)
from box48 import box48
parts=box48()
for o in parts:
 o.matrix_world=Matrix.Translation((-5.605,22.23,2.46))@Matrix.Rotation(pi/2,4,'Z')@Matrix.Scale(.171,4)@Matrix.Translation((6.75,15.43,-31.88))
fuse=parts[11]
block('Soquete',(-6.01,22.22,2.42),(.07,.167,.17),'Ferro')
block('Chave',(-5.81,22.975,2.44),(.23,.24,.64),'Ferro')
lever=block('Alavanca',(-6.03,22.975,2.31),(.38,.06,.065),'Ferro')
grip=block('Punho',(-6.17,22.975,2.20),(.097,.31,.098),'Madeira')
light((-6.83,22.69,3.12),(.82,.88,.87),32,.24)
def cam(n,pt,at,lens):
 b.ops.object.camera_add(location=pt)
 c=b.context.object;c.name=n;c.rotation_euler=(Vector(at)-Vector(pt)).to_track_quat('-Z','Y').to_euler();c.data.lens=lens;return c
a=dup(s.camera,10)
cams=[s.camera,s.camera,a,a]
for y in [15,25]:
 c=cam('Alto',(-10.8,y,13.25),(-9.8,y,1.25),19)
 cams.extend([c,c])
cams.append(cam('Fusiveis',(-8.08,22.52,2.57),(-6,22.42,2.46),29))
g=cam('Passagem03',(-10.35,15.22,4.98),(-9.82,19.6,2.04),22)
cams.extend([g,g])
s.render.resolution_percentage=50;s.cycles.samples=10
b.context.view_layer.update()
cams.append(a)
cams.extend([cams[8],cams[8]])
ids=[9]+list(range(14,27))
for start,end in [(17.05,22.98),(27.02,38.99)]:
 block('Fachada05',(-5.28,(start+end)/2,3.7),(.56,end-start,7.4),mat)
block('Fachada05',(-5.28,25,5.45),(.56,4.04,3.9),mat)
block('Fachada05',(-5.15,25,.89),(1.11,4.1,.06),'Ferro')
block('Fachada05',(-5.68,25,4.03),(.12,4.04,1.06),shutter.data.materials[0].name)
def setup(k,o):
 for p in gate:p.hide_render=k in [14,16,18,20,23,24,25,26]
 fuse.hide_render=k not in (24,25,26)
 lever.rotation_euler.y=.68 if k in (24,26) else -.68
 lever.location.z=2.57 if k in (24,26) else 2.31
 grip.location.z=2.68 if k in (24,26) else 2.20
 for p in s.objects:
  if p.type=='MESH' and p.location.z>5.25 and p.location.x< -5.55 and 9<p.location.y<31:p.hide_render=k in [17,18,19,20]
  if p.type=='MESH' and abs(p.location.z-5.08)<.02 and p.location.x< -5.55:p.hide_render=k in [17,18,19,20]
  if p.name.startswith('Fachada05'):p.hide_render=k!=24
  if p==shutter or p.name.startswith('Lamina') or p.name in ('Tijolo.001','Porta.004') or (p.name.startswith('Ferro.') and p.name[6:].isdigit() and 239<=int(p.name[6:])<=266):p.hide_render=k==24
 s.camera=o;b.context.view_layer.update()
def output(k,o):
 setup(k,o)
 s.render.filepath=os.path.abspath(('Deposito' if k==9 else 'Armazem'+str(k))+'.png')
 b.ops.render.render(write_still=True)
if __name__=='__main__':
 for k in [21,25,26,22,23,9,14,15,16,19,20,24,17,18]:
  output(k,cams[ids.index(k)])
 setup(9,cams[0]);b.ops.wm.save_as_mainfile(filepath=str(D/'Depositos-48.blend'),compress=True)
