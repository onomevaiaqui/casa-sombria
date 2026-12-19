from crypt49 import *
from math import pi
s.render.film_transparent=False
s.world.use_nodes=True
w=s.world.node_tree;w.nodes['Background'].inputs[0].default_value=(.005,.007,.009,1)
s.cycles.samples=5;s.render.use_persistent_data=True
for o in s.objects:
 if o.type=='LIGHT':o.data.energy*=.56
cam.location=(.004,-3,-.009);cam.data.ortho_scale=1.65
b.data.objects['Cylinder_040'].hide_render=True
rings=[b.data.objects['Dial_%03d'%i] for i in range(1,6)]
for o in rings:
 print(o.name,o.matrix_world.translation[:],flush=True)
def material(n,color,metal):
 m=b.data.materials.new(n);m.use_nodes=True
 bs=m.node_tree.nodes['Principled BSDF'];bs.inputs[0].default_value=(*color,1);bs.inputs['Metallic'].default_value=metal;bs.inputs['Roughness'].default_value=.58
 return m
ink=material('ink',(.014,.007,.004),.12)
gold=material('brass',(.48,.32,.145),.42)
s.frame_set(1)
letters=[]
for o in rings:
 x=o.matrix_world.translation.x
 b.ops.mesh.primitive_cube_add(size=1,location=(x,-.304,-.009));p=b.context.object;p.dimensions=(.121,.012,.131);p.data.materials.append(gold)
 b.ops.object.transform_apply(location=False,rotation=False,scale=True)
 mod=p.modifiers.new('edge','BEVEL');mod.width=.005;mod.segments=2
 b.ops.object.text_add(location=(x,-.313,-.009),rotation=(pi/2,0,0))
 t=b.context.object.data;t.align_x='CENTER';t.align_y='CENTER';t.size=.128;t.extrude=.001;t.materials.append(ink)
 t.font=b.data.fonts.load('/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf')
 letters.append(t)
base=[o.matrix_world.copy()for o in rings]
def setchar(chars):
 for t,o,m,c in zip(letters,rings,base,chars):
  t.body=c
  o.matrix_world=Matrix.Translation(m.translation)@Matrix.Rotation((ord(c)-65)*pi/5,4,'X')@Matrix.Translation(-m.translation)@m
setchar('LUTOS');render('Lock49')
closed=cam.location.copy()
half=b.data.objects['Cryptex_002']
pos=half.matrix_world.copy()
b.ops.import_scene.gltf(filepath=str(D.parents[1]/'Mercado Kennedy/Depósito 03/Fusivel.glb'))
f=next(o for o in b.context.selected_objects if o.type=='MESH')
f.matrix_world=Matrix.Translation((.765,-.112,.012))@Matrix.Rotation(-pi/2,4,'Z')@Matrix.Scale(5.2,4)
cam.data.ortho_scale=2.59;cam.location.x=.396
half.matrix_world=Matrix.Translation((.83,0,0))@pos
for i in range(1,5):
 t=i/5
 cam.data.ortho_scale=1.65+.94*t;cam.location.x=.004+.392*t
 half.matrix_world=Matrix.Translation((.83*t,0,0))@pos
 f.location.x=.765-.48*(1-t)
 f.location.y=-.112*t
 render('Unlock49'+str(i))
