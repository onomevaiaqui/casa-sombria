import bpy as b,math,random,os
from mathutils import Vector,Matrix
from pathlib import Path
from math import pi
random.seed(27)
b.ops.wm.read_factory_settings(use_empty=True)
s=b.context.scene
s.render.engine='CYCLES';s.cycles.samples=int(os.getenv('N','4'));s.cycles.use_denoising=True;s.cycles.max_bounces=4
s.render.resolution_x=960;s.render.resolution_y=540;s.render.resolution_percentage=int(os.getenv('SIZE','50'))
s.world=b.data.worlds.new('Noite');s.world.use_nodes=True
s.world.node_tree.nodes['Background'].inputs[0].default_value=(.052,.055,.068,1)
s.view_settings.exposure=-.1
s.view_settings.look='AgX - Medium High Contrast'
def material(name,c,r=.6,m=0,light=0,tex=None,scale=3):
 a=b.data.materials.new(name);a.use_nodes=True;t=a.node_tree;n=t.nodes;bs=n['Principled BSDF'];I=bs.inputs
 I['Base Color'].default_value=(*c,1);I['Roughness'].default_value=r;I['Metallic'].default_value=m
 if light:I['Emission Color'].default_value=(*c,1);I['Emission Strength'].default_value=light
 if tex:
  def node(k):return n.new('ShaderNode'+k)
  def link(q,j,p,i):t.links.new(q.outputs[j],p.inputs[i])
  tc=node('TexCoord');v=node('VectorMath');v.operation='SCALE';v.inputs['Scale'].default_value=1/scale;link(tc,'Object',v,0)
  def img(k):
   i=node('TexImage');i.projection='BOX';i.image=b.data.images.load(str(next(Path('assets',tex,'textures').glob('*_'+k+'_*.jpg')).resolve()))
   link(v,0,i,0);return i
  d=img('diff');mix=node('MixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=1;mix.inputs[2].default_value=(*c,1)
  link(d,0,mix,1);link(mix,0,bs,'Base Color')
  h=node('Bump');h.inputs['Strength'].default_value=.5;h.inputs['Distance'].default_value=.036;link(d,0,h,'Height');link(h,0,bs,'Normal')
  if tex=='worn_asphalt':
   noise=node('TexNoise');link(v,0,noise,0);noise.inputs['Scale'].default_value=3
   ramp=node('ValToRGB');e=ramp.color_ramp.elements;e[0].position=.24;e[0].color=(.38,)*3+(1,);e[1].position=.51;e[1].color=(.84,)*3+(1,)
   link(noise,0,ramp,0);link(ramp,0,bs,'Roughness')
 return a
brick=material('Tijolo',(.85,.45,.32),tex='worn_brick_wall')
cement=material('Concreto',(.68,.72,.66),tex='worn_asphalt',scale=2)
floor=material('Asfalto',(.55,.55,.53),.68,.01,tex='worn_asphalt',scale=6)
rust=material('Zinco',(.6,.55,.5),.46,.36,tex='rusty_corrugated_iron')
shutter=material('Porta',(.52,.63,.61),.45,.4,tex='rusty_metal_shutter')
iron=material('Ferro',(.055,.045,.034),.4,.7)
dark=material('Borracha',(.009,.009,.011),.58)
glass=material('Vidro',(.015,.036,.043),.16,.48)
white=material('Cal',(.52,.47,.35))
gold=material('Amarelo',(.73,.36,.025))
wood=material('Madeira',(.21,.11,.048))
chrome=material('Aluminio',(.26,.26,.25),.29,.7)
cyan=material('Fluorescente',(.32,1,.89),light=6)
amber=material('Sodio',(1,.36,.065),light=8)
def box(c,p,d,a=0,bevel=0):
 x,y,z=[i/2 for i in d]
 mesh=b.data.meshes.new(c.name)
 mesh.from_pydata([(i*x,j*y,k*z)for i in [-1,1]for j in [-1,1]for k in [-1,1]],[],[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)])
 o=b.data.objects.new(c.name,mesh);s.collection.objects.link(o);o.location=p;o.rotation_euler.z=a;mesh.materials.append(c)
 if bevel:q=o.modifiers.new('Chanfro','BEVEL');q.width=bevel;q.segments=2
 return o
def pipe(c,a,d,r):
 v=Vector(d)-Vector(a);b.ops.mesh.primitive_cylinder_add(vertices=12,radius=r,depth=v.length,location=Vector(a)+v*.5)
 o=b.context.object;o.rotation_euler=v.to_track_quat('Z','Y').to_euler();o.data.materials.append(c)
def lamp(p,c,e,size=1):
 l=b.data.lights.new('Luz','POINT');l.energy=e;l.color=c;l.shadow_soft_size=size
 o=b.data.objects.new('Luz',l);s.collection.objects.link(o);o.location=p
lib={}
def asset(name,key,p,d,rot=0):
 if name not in lib:
  b.ops.import_scene.gltf(filepath=str(Path('assets',name,name+'.gltf')))
  lib[name]={o.name:o for o in b.context.selected_objects}
  for o in lib[name].values():o.hide_render=True;o.hide_set(True)
 src=lib[name][key or name];o=src.copy();o.parent=None;s.collection.objects.link(o);o.hide_render=False;o.hide_set(False)
 pts=[Vector(i)for i in o.bound_box];o.scale=tuple(d[i]/max(.001,max(t[i]for t in pts)-min(t[i]for t in pts)) for i in range(3));o.rotation_euler=(0,0,rot)
 o.location=Vector(p)-Matrix.Rotation(rot,3,'Z')@Vector([sum(t[i]for t in pts)/8*o.scale[i]for i in range(3)])
 return o
box(floor,(0,-5,-.1),(160,160,.2))

def origin():
 return set(s.objects)
def place(prev,x,y,rot=0):
 T=Matrix.Translation((x,y,0))@Matrix.Rotation(rot,4,'Z')
 b.context.view_layer.update()
 for o in set(s.objects)-prev:
  if not o.parent and not o.hide_render:o.matrix_world=T@o.matrix_world
 b.context.view_layer.update()
base=origin()
# A recessed warehouse with four shutter bays. Local X maps to street Y+26.
for lo,hi in [(-53,-13.05),(-8.95,13)]:
 box(brick,((hi+lo)/2,1.28,3.7),(hi-lo,.56,7.4))
box(brick,(-11,1.28,5.58),(4.12,.56,3.64))
for x in range(-39,12,3):
 box(glass,(x+1.46,.95,5.6),(2.65,.14,1.26))
 for j in range(7):box(iron,(x+.23+j*.41,.84,5.6),(.04,.07,1.32))
 box(iron,(x+1.45,.82,5.6),(2.65,.06,.05))
def pallet(x,y,z,a):
 for i in range(7):box(wood,(x+.15*i*math.cos(a),y+.15*i*math.sin(a),z+.08),(.134,1.08,.084),a)
 for h in [0,.45,.9]:box(wood,(x+h,y,z),(.11,1.1,.12))
dockParts=origin()
for i,x in enumerate([-21,-16,-11,-6,-1,4]):
 bottom=.90 if i==2 else .075
 box(shutter,(x,.91,(3.72+bottom)/2),(4.06,.15,3.72-bottom))
 for j in range(round((3.7-bottom)/.135)):
  box(iron,(x,.818,3.65-j*.135),(4.02,.038,.023))
 box(iron,(x,.8,bottom+.03),(4.1,.17,.09))
 for sign in [-1,1]:
  box(cement,(x+sign*2.15,.78,1.92),(.24,.42,3.85))
  box(dark,(x+sign*2.15,.49,.61),(.24,.13,1.22))
  for j in range(4):box(gold,(x+sign*2.15,.418,.18+.27*j),(.23,.025,.097))
 box(rust,(x,.68,3.86),(4.51,.65,.3))
 box(cyan,(x,.13,3.89),(1.45,.23,.068))
 lamp((x,-.39,3.48),(.56,.72,.75),155 if i==2 else 62,.75)
 b.ops.object.text_add(location=(x,.72,2.84),rotation=(pi/2,0,0))
 f=b.context.object.data;f.body='0'+str(i+1);f.align_x='CENTER';f.size=.65;f.materials.append(white)
box(rust,(-6.25,-.29,4.4),(35,2.68,.14)).rotation_euler.x=.105
for x in [-23.5,-18.5,-13.5,-8.5,-3.5,1.5,6.5,10.5]:pipe(iron,(x,.58,3.18),(x,-1.5,4.21),.058)
for x in [-12,-9]:box(white,(x,-1.33,-.879),(.083,3.35,.012))
box(brick,(-11,10.4,2.45),(11,.38,4.9))
for x in [-16,-6]:box(brick,(x,5.86,2.45),(.24,9.2,4.9))
box(cement,(-11,5.95,4.68),(10,8.9,.19))
box(cement,(-11,5.95,.015),(10,8.9,.03))
for i,x in enumerate([-15.2,-13.85,-9.1,-7.75]):
 for y in [2.5,4.1,6,8.4]:
  pallet(x,y,.08,0)
  for j in range(1+int((x+y)%2)):
   box(wood,(x+.45,y,.68+j*.91),(1.12,1.1,.88),0,.03)
   for dx in [.15,.77]:box(iron,(x+dx,y,.68+j*.91),(.045,1.13,.9))
for y in [3,7]:
 box(cyan,(-11,y,4.19),(1.62,.2,.07))
 lamp((-11,y,3.74),(.52,.71,.73),195,1.08)
lamp((-10.8,2.3,.86),(.97,.5,.16),65,.55)
for part in set(s.objects)-dockParts:
 part.location.z+=.89
# Warehouse platform. The front edge stays solid, access is at the far end.
box(cement,(-7.5,-.01,.46),(32,2.38,.92))
box(dark,(-7.5,-1.215,.8),(32,.065,.23))
for i in range(79):
 box(gold,(-23.3+i*.405,-1.253,.797),(.18,.024,.243)).rotation_euler.y=.55
for k in range(1,16):
 box(iron,(-23.5+k*2,-.015,.923),(.013,2.32,.006))
# Stairs facing the open landing by the gate
for j in range(5):
 h=.92*(5-j)/6
 x=8.68+j*.36
 box(cement,(x,-.01,h/2),(.36,2.38,h),0,.008)
 box(gold,(x+.14,-.01,h+.002),(.062,2.32,.008))
for x,z in [(8.26,.92),(10.12,.154)]:
 pipe(iron,(x,.79,z),(x,.79,z+.88),.038)
pipe(gold,(8.26,.79,1.8),(10.12,.79,1.034),.042)
lamp((9.55,-.55,3.6),(.95,.72,.48),175,.65)
for j,t in enumerate(['CARGA E','DESCARGA']):
 b.ops.object.text_add(location=(8.2,.92,2.54-j*.6),rotation=(pi/2,0,0))
 f=b.context.object.data;f.body=t;f.align_x='CENTER';f.size=.49;f.materials.append(white)
for j in range(5):
 box(cement,(-21-j*2.7,8,4.2+j*.2),(3,5,8.4+j*.4))
for j in range(3):
 pipe(iron,(-23+j*4,5,6),(-23+j*4,5,10+j*.6),.4)
for j in range(4):
 pipe(iron,(-17+j*3,6,8),(-17+j*3,6,9.35),.049)
pipe(iron,(-17,6,9.35),(-8,6,9.35),.041)
for i in range(2):
 for j in range(18):
  x=-24+j*.94
  pipe(iron,(x,.38,5.6+i*.24-.013*j*(18-j)),(x+.94,.38,5.6+i*.24-.013*(j+1)*(17-j)),.024)

place(base,-4,26,pi/2)
base=origin()
for i,x in enumerate([-14.3,-10.1,-5]):
 paint=material('Pintura',[(.078,.122,.165),(.055,.103,.08),(.088,.089,.103)][i],.51,.24)
 y=-3.5;h=[1.13,.73,.66][i];w=1.87 if not i else 1.76
 box(paint,(x,y,.69),(w,4.33,.78),0,.17)
 wind=box(glass,(x,y+.23,1.04+h/2),(w-.16,3.49 if not i else 2.65,h),0,.19)
 for vert in wind.data.vertices:
  if vert.co.z>0:
   vert.co.x*=.91;vert.co.y*=.88 if not i else .68
 box(paint,(x,y+.23,1.01+h),(w-.25,3.08 if not i else 1.85,.105),0,.045)
 if not i:box(glass,(x,y+1.97,1.53),(w-.28,.09,.66),0,.04)
 if i==2:
  box(dark,(x,y-1.64,1.09),(1.52,1.0,.05))
  hood=box(paint,(x,y-1.55,1.52),(1.62,1.18,.059))
  hood.rotation_euler.x=-.95
  for k in range(4):box(iron,(x-.39+k*.23,y-1.73,1.18),(.17,.4,.1))
 box(dark,(x,y+2.13,.45),(w,.14,.16))
 box(white,(x,y+2.13,.7),(.43,.055,.12))
 for sign in [-1,1]:
  box(material('Lanterna',(.21,.014,.007)),(x+sign*.66,y+2.15,.78),(.32,.06,.14))
  for yy in [-1.38,1.38]:
   pipe(dark,(x+sign*.64,y+yy,.36),(x+sign*.96,y+yy,.36),.36)
   pipe(chrome,(x+sign*.96,y+yy,.36),(x+sign*.97,y+yy,.36),.19)
  for dy in ([-1.7,-.51,.5,1.7]if not i else [-1.29,0,1.29]):
   pipe(paint,(x+sign*(w/2-.08),y+.23+dy,1),(x+sign*(w/2-.14),y+.23+dy*(.88 if not i else .68),1+h),.046)
  box(chrome,(x+sign*w*.5,y+.14,.94),(.03,.21,.04))
  box(white,(x+sign*.62,y-2.14,.87),(.39,.055,.2),0,.032)
  box(dark,(x+sign*.97,y-.84,1.2),(.22,.21,.13),0,.04)
 box(dark,(x,y-2.15,.49),(w,.16,.17),0,.04)
 box(dark,(x,y-2.17,.84),(.8,.067,.25));box(white,(x,y-2.25,.57),(.5,.04,.12))
 for dz in [.78,.84,.9]:box(chrome,(x,y-2.21,dz),(.79,.014,.016))
 for side in [-1,1]:
  box(gold,(x+side*.842,y-2.12,.865),(.07,.041,.143))
  pipe(dark,(x+side*.15,y-(1.51 if not i else 1.12),1.1),(x+side*.65,y-(1.51 if not i else 1.12),1.14),.018)
for i in range(6):box(white,(-2.9-i*4.35,-4,.005),(.055,5.52,.01))
pipe(wood,(-20,-4.0,0),(-20,-4.0,9),.155)
for j in range(14):
 pipe(iron,(-20+1.2*j,-4.0,6+.021*(j-7)**2),(-20+1.2*(j+1),-4.0,6+.021*(j-6)**2),.025)
box(white,(-4,-9,.008),(.26,1.65,.012))
for k in [-1,1]:box(white,(-4+k*.31,-8.5,.009),(.22,.99,.012),k*.71)
for i in range(32):
 box(random.choice([white,wood,dark]),(random.uniform(-9,-6),random.uniform(-11,-9),.02),(.08,.14,.025),random.random()*pi)
lamp((-3,-10,7),(.78,.81,.86),710,3)
lamp((3,-3,5),(.51,.63,.71),280,2)
lamp((-17,-4,4),(.51,.58,.7),240,1.8)
lamp((-6,-9,3),(.72,.76,.81),80,2)
for x in [-15.4,-14.58,-13.76]:
 asset('metal_trash_can','metal_trash_can_rust',(x,-2,.46),(.66,.66,.92))
for j in range(3):
 box(cement,(-20+j*1.45,-4.0,.01),(1.45,1.46,.02))

place(base,7,26,pi/2)
base=origin()
box(brick,(-3.5,6,3.7),(1,12,7.4))
box(cement,(5.5,6,3.5),(5,12,7))
box(brick,(0,11.5,2),(6,.7,4))
for i in range(15):
 x=random.uniform(-23,14);h=random.uniform(6,11)
 box(cement,(x,19,h/2),(4,5,h))
 pipe(iron,(x,18,h),(x,18,h+random.uniform(1,3)),.38)
for i in range(-44,-3,3):
 box(cement,(i,.89,3.6),(.21,.27,7.2))
 box(glass,(i+1.46,.95,5.4),(2.6,.16,1.48))
 for j in range(7):box(iron,(i+.23+j*.41,.84,5.4),(.04,.07,1.52))
 box(iron,(i+1.45,.82,5.4),(2.65,.06,.05))
gate=[]
for sign in [-1,1]:
 for y in range(1,12,2):
  box(cement,(sign*2.95,y,3.5),(.18,.16,7))
  box(glass,(sign*2.94,y,4.55),(.19,1.68,1.05))
  for j in range(4):box(iron,(sign*2.81,y,4.15+.25*j),(.1,1.7,.05))
 box(cement,(sign*2.8,5.5,.085),(.5,11,.17))
 box(rust,(sign*1,11,1.44),(1.97,.14,2.88))
 for z in [.12,1.43,2.81]:box(iron,(sign,10.9,z),(2,.08,.1))
 for j in [0,1]:pipe(iron,(0,10.85,1.44),(sign*1.94,10.85,.1+j*2.65),.047)
 box(iron,(sign*1.99,10.88,1.45),(.11,.12,2.9))
 old=set(s.objects)
 asset('modular_chainlink_fence','modular_chainlink_fence_door_gate',(sign*2.28,0,1.13),(1.5,.08,2.25))
 for x in [1.54,2.98]:pipe(iron,(sign*x,0,0),(sign*x,0,2.35),.065)
 gate.extend(ob for ob in set(s.objects)-old if not ob.hide_render)
box(iron,(0,10.84,1.44),(.09,.12,2.9));box(gold,(0,10.73,1.35),(.19,.13,.22))
for i in range(3):
 asset('modular_industrial_pipes_01','modular_industrial_pipes_01_pipe02',(-2.75,1.6,1.15+2*i),(.19,.19,2))
 pipe(iron,(-2.73,0,2.3+i*.12),(-2.73,11,2.3+i*.12),.037)
for y in [3.8,4.54]:
 asset('metal_trash_can','metal_trash_can_rust',(-2.23,y,.48),(.68,.68,.96))
 asset('metal_trash_can','metal_trash_can_rust_lid',(-2.23,y,.98),(.71,.71,.12))
box(rust,(-2.76,5.5,1.63),(.2,.61,.73))
asset('street_lamp_01',None,(2.22,9.56,2.07),(.78,.44,4.14))
box(amber,(1.92,9.48,3.86),(.49,.32,.1))
lamp((1.66,9.05,3.54),(1,.57,.26),260,.48)
lamp((-1.5,3,4),(.51,.57,.65),230,1.7)
pallet(-2.36,5.18,.11,1.26)
for y in [4.3,8.3]:
 asset('industrial_wall_lamp',None,(-2.8,y,3),(.39,.2,.52),pi/2)
lamp((-2.02,4.1,2.05),(.48,.65,.61),72,.38)
for i in range(40):
 x=random.uniform(-2.1,2.1);y=random.uniform(2,10)
 box(random.choice([wood,dark,white]),(x,y,.012),(.045,.086,.018),random.random()*pi)

place(base,0,38)
def cam(name,p,target,lens):
 b.ops.object.camera_add(location=p)
 o=b.context.object;o.name=name;o.rotation_euler=(Vector(target)-Vector(p)).to_track_quat('-Z','Y').to_euler();o.data.lens=lens
 return o

# Service road and separation from the parking bays
for i in range(3,10):
 y=4+i*2.1
 box(brick,(7,y,.32),(.29,2.1,.64))
 box(cement,(7,y-1.05,.365),(.37,.33,.73))
 box(cement,(7,y,.665),(.38,2.05,.055))
for i in range(5):
 y=29+i*2
 box(brick,(7,y,.4),(.34,2,.8))
 box(cement,(7,y-1,.42),(.42,.32,.84))
 pipe(iron,(7,y-1,0),(7,y-1,2.6),.055)
# Pavement with expansion joints, inset storm drains and dropped entrances.
grit=random.Random(313)
slabs=[material("Laje",(.158*t,.151*t,.147*t),.96) for t in [.81,.93,1,1.08]]
edge=material("Guia",(.232,.222,.215),.85)
gutter=material("Sarjeta",(.027,.026,.024),.87)
def strip(x,start,end,width,side):
 count=round((end-start)/1.22); step=(end-start)/count
 for k in range(count):
  y=start+(k+.5)*step
  box(grit.choice(slabs),(x+side*width/2,y,.041),(width-.015,step-.023,.082),0,.012)
  box(edge,(x,y,.046),(.13,step-.016,.092),0,.012)
  box(gutter,(x-side*.167,y,.008),(.21,step,.016))
  if k%6==3:
   for j in range(9):box(iron,(x-side*.17,y-.24+.06*j,.023),(.17,.026,.025))
  for j in range(4):
   box(grit.choice([iron,dark,wood,edge]),(x-side*grit.uniform(.11,.49),y+grit.uniform(-.52,.52),.023),(.063,.082,.029),grit.random()*pi)
strip(-3.25,-3.55,2.5,1.73,-1)
strip(-3.25,26.5,35,1.73,-1)
strip(5.12,6.25,24.35,1.74,1)
strip(5.12,28.6,33,1.74,1)
for k in range(7):
 x=6.37+(k+.5)*1.31
 box(grit.choice(slabs),(x,5.62,.041),(1.29,1.25,.082),0,.012)
 box(edge,(x,5,.046),(1.29,.13,.092),0,.012)
 box(gutter,(x,4.84,.008),(1.31,.20,.016))
for k in range(2):box(slabs[2],(7.99,6.62+k*.75,.04),(2.22,.73,.08))
def bend(lo,hi,z,mat):
 pts=[]
 for j in range(17):
  t=pi*j/32
  for r in [lo,hi]:pts.append((6.37-r*math.cos(t),6.25-r*math.sin(t),z))
 me=b.data.meshes.new("Esquina")
 me.from_pydata(pts,[],[(i,i+1,i+3,i+2)for i in range(0,32,2)])
 me.materials.append(mat);o=b.data.objects.new('Raio da guia',me);s.collection.objects.link(o)
 o.modifiers.new('Altura','SOLIDIFY').thickness=z
bend(.001,1.19,.082,slabs[2]);bend(1.19,1.315,.092,edge);bend(1.315,1.51,.016,gutter)
# Curve the dashed centerline tangent to both streets.
radius=4.8
for start in [.85,4.88]:
 verts=[]
 for j in range(17):
  angle=(start+1.88*j/16)/radius
  for r in (radius-.042,radius+.042):
   verts.append((.32+radius-r*math.sin(angle),radius-r*math.cos(angle),.01))
 mesh=b.data.meshes.new("Curva")
 mesh.from_pydata(verts,[],[(k,k+2,k+3,k+1) for k in range(0,32,2)])
 mesh.materials.append(white)
 s.collection.objects.link(b.data.objects.new("Faixa curva",mesh))
for y in range(9,34,4):
 box(white,(.32,y,.005),(.079,1.75,.01))
for x in range(8,45,4):box(white,(x,0,.005),(1.95,.083,.01))
for x in [3.8,5.55]:
 box(brick,(x,37.9,.88),(1.74,.3,1.76))
for i in range(9):
 x=3.7+i*2.2
 box(cement,(x,29.6,2.6),(2.2,.4,5.2)) if x>=8 else None
 if x>=8:
  box(rust,(x,29.31,4.5),(2.2,.45,.6))
  box(glass,(x,29.35,2.9),(1.92,.17,1.15))
  box(iron,(x,29.18,2.88),(.04,.09,1.23))
for x,y in [(5.85,5.88),(5.85,33.5),(-3.5,12.4)]:
 asset('street_lamp_01',None,(x,y,2.62),(.96,.55,5.24))
 box(amber,(x-.32,y,5),(.5,.35,.11))
 lamp((x-.4,y,4.74),(.86,.62,.35),150,.35)
for x,y in [(-3.2,2)]:
 asset('metal_trash_can','metal_trash_can_rust',(x,y,.5),(.72,.72,1.0))
for y in [7.5,17.5]:
 pipe(iron,(-4.6,y,0),(-4.6,y,6.4),.14)
for i in range(3):
 for j in range(24):
  def wire(k):return (5.96,5.88+k*1.15,6.5+.22*i-.009*k*(24-k))
  pipe(iron,wire(j),wire(j+1),.021)
for y in [5.88,33.5]:pipe(wood,(6.04,y,0),(6.04,y,7.8),.118)
for i in range(20):
 x=random.uniform(-14,26);h=random.uniform(4,10)
 box(brick,(x,55,h*.5),(3,5,h))
for y in [0,9,20,31,40]:lamp((1,y,7),(.48,.59,.75),280,2)
for x in [8,15,22]:lamp((x,-1,6),(.65,.69,.82),310,2.1)
for i in range(95):
 x=random.uniform(-3,4);y=random.uniform(0,36)
 box(random.choice([white,iron,wood]),(x,y,.015),(.12,.064,.023),random.random()*pi)
box(cement,(11,36,3.5),(10,12,7))
box(cement,(23,32,3),(16,5,6))
for i in range(6):
 box(cement,(36,i*6,3.3),(3,6,6.6))
for i in range(4):
 box(white,(9.6-i,26.45,.016),(.65,.09,.03))
for a in [-1,1]:box(white,(6.4,26.45+a*.27,.02),(.12,.78,.02),a*.79)
lamp((4,26,4),(.5,.65,.66),140,.52)
lamp((1,44.3,4),(.82,.49,.25),130,.75)
lamp((.6,-2.5,5.3),(.55,.69,.87),650,2.4)
# Continue the sidewalk and the industrial frontage past the bend.

box(brick,(4,-14.4,3.2),(23,1.6,6.4))
for x in range(-5,16,3):
 box(iron,(x,-13.5,2.9),(.19,.18,5.8))
 box(glass,(x+1.45,-13.55,3.8),(2.5,.1,1.3))
for x in (1,9,14):
 lamp((x,-5.7,4),(.53,.64,.72),170,1.2)
 box(white,(x,-13.4,4.7),(.7,.3,.15))
import numpy as np
def colisao(code):
 before=origin()
 root=Path('assets/enviados').resolve()
 file=root/'destroyed_bus.glb' if code=='bus' else next(root.glob('crashed*.glb'))
 b.ops.import_scene.gltf(filepath=str(file))
 b.context.view_layer.update()
 objs=[o for o in set(s.objects)-before if o.type=='MESH']
 matrices=[o.matrix_world.copy() for o in objs]
 if code=='car':
  pts=np.array([M@v.co for o,M in zip(objs,matrices) for v in o.data.vertices])
  yaw=min(np.linspace(0,pi,361),key=lambda a:np.ptp(pts[:,0]*math.cos(a)+pts[:,1]*math.sin(a)))
  R=Matrix.Rotation(-yaw,4,'Z')
  locs=np.array([R@Vector(p) for p in pts])
  mid=(locs.min(0)+locs.max(0))/2;mid[2]=locs[:,2].min()
  S=Matrix.Diagonal([*list(np.array([1.88,4.24,1.49])/np.ptp(locs,axis=0)),1])
  T=S@Matrix.Translation(-Vector(mid))@R
 for o,M in zip(objs,matrices):
  o.data=o.data.copy();o.parent=None;o.matrix_world=Matrix.Identity(4);o.name='Impacto_'+code
  if code=='bus':
   o.data.transform(Matrix.Translation((1,-8.48,.41))@Matrix.Rotation(-.47,4,'Z')@Matrix.Diagonal((.98,.83,.82,1))@Matrix.Translation((.3,0,0))@M)
  else:
   o.data.transform(T@M)
   for v in o.data.vertices:
    x,y,z=v.co
    crush=max(0,min(1,(-y-.84)/1.28))
    z+=crush*(.22*math.sin(9*y+1.2*x)+.21)*min(1,z*1.6)
    y+=crush*(.75+.09*x)
    x+=crush*.075*math.sin(11*z+4*y)
    v.co=(x,y,z)
   o.data.transform(Matrix.Translation((.1,-4.98,.08))@Matrix.Rotation(-.47,4,'Z'))
  o.data.update()
colisao('bus')
colisao('car')
lamp((1,-6.0,5.1),(.63,.65,.77),315,1.7)
lamp((.2,-4.45,4.1),(.5,.58,.74),282,1.25)
for j in range(19):
 x=-4.18+1.19*j
 box(slabs[j%4],(x,-4.64,.048),(1.17,2.02,.096))
 box(edge,(x,-3.58,.048),(1.17,.12,.096))
 box(gutter,(x,-3.42,.009),(1.18,.18,.018))
rng=random.Random(102)
for i in range(34):
 a=rng.uniform(-3.65,3.6);d=rng.uniform(-5.6,-3.7)
 box(rng.choice([iron,glass,dark,chrome]),(a,d,.027),(rng.uniform(.04,.22),.06,.04),rng.random()*pi)

b.context.view_layer.update()
import bmesh
# Two independent impact zones in street coordinates.
rng=random.Random(159)
for o in list(s.objects):
 if o.type!='MESH':continue
 if o.location.y < -13 and o.location.y > -15:
  b.data.objects.remove(o,do_unlink=True)
 elif o.name.startswith('Impacto_car'):
  o.location.x-=.185;o.location.y-=.365
 elif o.name.startswith('Impacto_bus'):
  # Crease the actual panels, trim and wheel arch around the car's nose.
  bm=bmesh.new();bm.from_mesh(o.data)
  for i in range(5):
   edges=[]
   for e in bm.edges:
    a=e.verts[0].co;d=e.verts[1].co
    if max(a.z,d.z)<.22 or min(a.z,d.z)>2.72 or min(a.y,d.y)>-4.5 or max(a.y,d.y)<-8.6 or min(a.x,d.x)>2.4 or max(a.x,d.x)<-3.8:continue
    if e.calc_length()>.155:edges.append(e)
   if not edges:break
   bmesh.ops.subdivide_edges(bm,edges=edges,cuts=1,use_grid_fill=True)
  for v in bm.verts:
   p=v.co
   p.x-=1.58;p.y+=.802
   x,y,z=p
   u=.892*(x+.58)-.453*(y+7.678)+.69
   n=.453*(x+.58)+.892*(y+7.678)
   dist=math.sqrt((u/1.56)**2+((z-.99)/1.19)**2)
   if n>.18 and dist<1.23:
    q=max(0,1-dist**2)**2
    fold=math.exp(-((dist-.76)*7)**2)
    crush=(.59*q-.095*fold+.088*math.sin(u*12+z*5)*max(0,1-dist))*min(1,(n-.18)*1.8)
    p.x-=.453*crush;p.y-=.892*crush;p.z+=q*.08-.11*fold*math.sin(6*u+z)
   if x< -4.45:
    p.x+=.24*(-4.45-x)*(1+.42*math.sin(9*z));p.z+=.05*math.sin(11*y)*(-4.45-x)
  bm.normal_update();bm.to_mesh(o.data);bm.free();o.data.update()
# Cut an irregular opening right through the warehouse wall.
wall=next(o for o in s.objects if abs(o.location.x+5.28)<.02 and abs(o.location.y+7.025)<.04 and o.type=='MESH')
clay=[material('Miolo',c,.93)for c in [(.27,.097,.052),(.39,.16,.09),(.18,.068,.03),(.33,.115,.052)]]
ash=material('Argamassa',(.23,.20,.18),.95)
soot=material('Fuligem',(.012,.009,.008),.93)
def breach():
 points=[(-7.86,-.3),(-7.86,2.36),(-7.43,2.36),(-7.43,3.18),(-6.83,3.18),(-6.83,3.56),(-6.11,3.56),(-6.11,3.84),(-5.27,3.84),(-5.27,3.57),(-4.74,3.57),(-4.74,3.13),(-4.07,3.13),(-4.07,2.72),(-3.73,2.72),(-3.73,2.11),(-3.37,2.11),(-3.37,1.45),(-3.01,1.45),(-3.01,-.3)]
 n=len(points);me=b.data.meshes.new('Recorte')
 me.from_pydata([(x,y,z)for x in (-6,-4.5)for y,z in points],[],[tuple(range(n)),tuple(reversed(range(n,2*n)))]+[(i,n+i,n+(i+1)%n,(i+1)%n)for i in range(n)])
 cut=b.data.objects.new('Recorte',me);s.collection.objects.link(cut)
 b.context.view_layer.update()
 m=wall.modifiers.new('Ruptura','BOOLEAN');m.operation='DIFFERENCE';m.object=cut
 b.context.view_layer.objects.active=wall;b.ops.object.modifier_apply(modifier=m.name)
 b.data.objects.remove(cut,do_unlink=True)
 box(soot,(-6.45,-5.5,1.95),(.2,6,4.8))
 for i in range(1,19):
  y,z=points[i]
  box(rng.choice(clay),(-5.06,y,z),(.41,.39,.18),rng.uniform(-.39,.39),.012).rotation_euler.x=rng.uniform(-.32,.32)
 for y,z in [(-3.35,1.64),(-3.98,3.12),(-4.7,3.5),(-3.09,.91)]:
  for j in range(7):
   n=y+rng.uniform(.09,.26);h=z+rng.uniform(-.095,.19)
   pipe(soot,(-4.989,y,z),(-4.989,n,h),.021-j*.0027)
   y,z=n,h
breach()
for i in range(185):
 t=rng.random()**.5;ang=rng.uniform(-pi,pi)
 x=-4.64+1.92*t*math.cos(ang);y=-3.94+1.78*t*math.sin(ang)
 if x< -5.1 or y< -4.76:continue
 h=(1-t)*1.55
 size=rng.uniform(.76,1.34)
 o=box(rng.choice(clay+[ash]),(x,y,.13+h*rng.uniform(.65,1.08)),(.43*size,.21*size,.162*size),ang,.014)
 o.rotation_euler.x=rng.uniform(-.78,.78);o.rotation_euler.y=rng.uniform(-.5,.5)
for i in range(96):
 x=rng.uniform(-4.85,-1.95);y=rng.uniform(-4.74,-1.75)
 r=rng.uniform(.055,.19)
 o=box(rng.choice(clay+[ash]),(x,y,(.106 if x< -3.25 or y< -3.55 else 0)+r*.32),(r*1.45,r,.59*r),rng.random()*pi,.008)
 o.rotation_euler.x=rng.uniform(-.4,.4)
lamp((-3.29,-3.24,3.5),(.92,.67,.47),222,.78)
lamp((1.1,-4.8,2.79),(.54,.68,.85),102,.52)

# World-space weathering follows the folded panels across separate bus parts.
def weather_bus(mat):
 t=mat.node_tree
 def node(kind):return t.nodes.new('ShaderNode'+kind)
 def feed(sock,val):
  if isinstance(val,b.types.NodeSocket):t.links.new(val,sock)
  else:sock.default_value=val
 def op(kind,x,y):
  q=node('Math');q.operation=kind;feed(q.inputs[0],x);feed(q.inputs[1],y);return q.outputs[0]
 def mix(a,c,f,mode):
  q=node('MixRGB');q.blend_type=mode
  for k,v in enumerate([f,a,c]):feed(q.inputs[k],v)
  return q.outputs[0]
 pos=node('NewGeometry').outputs['Position']
 xyz=node('SeparateXYZ');feed(xyz.inputs[0],pos);z=xyz.outputs[2]
 def noise(scale,stretch):
  v=node('VectorMath');v.operation='MULTIPLY';feed(v.inputs[0],pos);feed(v.inputs[1],(1,1,stretch))
  q=node('TexNoise');feed(q.inputs[0],v.outputs[0]);q.inputs['Scale'].default_value=scale;q.inputs['Detail'].default_value=5
  return q.outputs[0]
 low=op('MAXIMUM',0,op('SUBTRACT',1.4,z))
 sill=op('MAXIMUM',0,op('SUBTRACT',1,op('MULTIPLY',6,op('ABSOLUTE',op('SUBTRACT',z,1.89),0))))
 dirt=op('ADD',op('MULTIPLY',.62,noise(2,.65)),op('MULTIPLY',.52,low))
 patches=op('ADD',op('MULTIPLY',.64,noise(1.9,.85)),op('MULTIPLY',.36,noise(10,.27)))
 patches=op('ADD',patches,op('ADD',op('MULTIPLY',.075,low),op('MULTIPLY',.088,sill)))
 rust=op('MULTIPLY',14,op('SUBTRACT',patches,.575))
 bs=next(n for n in t.nodes if n.type=='BSDF_PRINCIPLED')
 base=bs.inputs['Base Color'];old=base.links[0].from_socket
 grime=mix(old,(.28,.19,.125,1),dirt,'MULTIPLY')
 oxide=mix((.038,.008,.003,1),(.33,.075,.013,1),noise(6,.8),'MIX')
 feed(base,mix(grime,oxide,rust,'MIX'))
for mat in {m for o in s.objects if o.name.startswith('Impacto_bus') for m in o.data.materials if m.name.startswith('metal')}:
 weather_bus(mat)

# Sidewalk modules continue on both sides of the lowered vehicle entrance.
for obj in list(s.objects):
 if obj.type=='MESH' and 6.36<obj.location.x<15.6 and 4.9<obj.location.y<7.2 and obj.location.z<.09 and obj.location.z>0:
  b.data.objects.remove(obj,do_unlink=True)
for start,end in [(6.37,13.2),(18.8,42.0)]:
 count=round((end-start)/1.22);pitch=(end-start)/count
 for j in range(count):
  x=start+pitch*(j+.5)
  box(slabs[(2*j+j//3)%4],(x,5.88,.041),(pitch-.022,1.74,.082),0,.012)
  box(edge,(x,5,.046),(pitch-.016,.13,.092),0,.012)
  box(gutter,(x,4.84,.008),(pitch,.2,.016))
# Weathered engine bay and doors on the same sedan used for the battery.
paint35=next(o.data.materials[0] for o in s.objects if o.type=='MESH' and o.data.materials and o.data.materials[0].name.startswith('Pintura') and abs(o.location.y-21)<.05 and abs(o.location.x-10.5)<.05)
box(dark,(12.03,21,1.102),(1.06,1.53,.075))
box(iron,(11.98,21.16,1.195),(.62,.68,.19),0,.045)
for j in range(5):box(chrome,(11.8+.08*j,21.15,1.302),(.027,.53,.018))
box(dark,(12.14,20.51,1.245),(.47,.34,.25),0,.018)
box(rust,(12.28,20.42,1.38),(.08,.08,.045))
for side in [-1,1]:
 x=10.98;y=21+side*1.21
 box(paint35,(x,y,.81),(1.14,.1,.57),-side*.66,.035)
 for z in [1.11,1.58]:box(iron,(x,y,z),(1.14,.063,.046),-side*.66)
 for sign in [-1,1]:box(iron,(x+sign*.43,y-side*sign*.33,1.34),(.058,.063,.49))
 box(chrome,(x-.25,y+side*.24,.99),(.19,.06,.04),-side*.66)
for v in [11.7,15.9,21]:
 for sign in [-1,1]:
  for u in [9.12,11.88]:
   pipe(iron,(u,v+sign*.98,.36),(u,v+sign*.994,.36),.14)
   pipe(chrome,(u,v+sign*.994,.36),(u,v+sign*1.01,.36),.055)
lamp((13.1,20.2,4.2),(.65,.73,.82),345,1.7)
lamp((13.8,12,5.2),(.66,.73,.86),390,2.1)
# Reuse the avenue's original driveway marking and scatter layout.
for obj in list(s.objects):
 p=obj.location
 if obj.type!='MESH' or not 0<p.z<.018:continue
 if 15.45<p.x<16.4 and 21.5<p.y<22.5:p.y-=13.45
 elif 16.97<p.x<19.05 and 14.96<p.y<17.05:p.y-=10.7;p.x-=1.36

# Point the entry arrow into the lot, aligning its tip with the open aisle.
for obj in list(s.objects):
 p=obj.location
 if obj.type!='MESH':continue
 if 15.45<p.x<16.4 and 8<p.y<9 and 0<p.z<.012:
  p.x,p.y=16.55+p.y-8.55,8.15-(p.x-16)
  obj.rotation_euler.z-=1.57079632679
 if 15.99<p.x<18.01 and 16.99<p.y<20.01 and abs(p.z-.02)<.001:
  p.x-=.5;p.y-=13.5

cams=[cam('Patio',(28,6,5.45),(12,16.4,1.15),25),
 cam('Esquina',(17,-12,7.7),(1,.1,1.1),34),
 cam('Rua',(6.47, -7.6, 6.55),(-1.57, 12, 1.12),38),
 cam('Doca',(6.32, 6, 5.4),(-1.06, 21.5, 1.16),30),
 cam('Grade',(5.15,19.5,5.6),(-.65,32.2,1.15),23),
 cam('Portao',(0, 28.2, 4.45),(0, 42, 1.12),28),cam('Entrada',(24,-11,7),(13,6,1),23),cam('Acesso',(19,25.8,4.3),(5,26,1),24),cam('Vagas',(10,12,15),(11,17,0),21)]
cams=cams[1:6]+[cam('Passagem',(11.6, 25.85, 4.25),(5.25, 26.5, 1.08),24),cam('Lateral',(6.87, 14, 5.48),(4.51, 14, 1.0),20),cam('Curva',(23, -10, 7.7),(5, -2.55, 1.6),31)]
cams+=[cam('Deposito',(-13.82,15,4.53),(-8.85,15,1.55),15),cam('Portas',(4.56,10.7,3.88),(-4.7,14.85,2.32),18)]
cams.append(cam('Impacto',(-1.7,6.75,5.15),(-.35,-5.4,1.12),26))
cams.append(cam('Escada',(5.48,37.28,3.55),(-3.1,34.72,1.04),22))
cams.append(cam('Beco',(-2.42,39.15,3.75),(.15,46.8,1.34),21))
s.frame_end=len(cams)
for i,o in enumerate(cams):s.timeline_markers.new(o.name,frame=i+1).camera=o
s.frame_set(1);s.camera=cams[0];b.context.view_layer.update()
with open('mat.lua','w') as f:
 f.write('local views={\n')
 for j,o in enumerate(cams):
  m=o.calc_matrix_camera(b.context.evaluated_depsgraph_get(),x=480,y=270)@o.matrix_world.inverted()@Matrix.Translation((44,80,0))
  f.write('{m={'+','.join('{'+','.join(str(x)for x in row)+'}'for row in m)+'}},\n')
 f.write('}\n')
if os.getenv('SAVE'):

 for im in list(b.data.images):
  if im.source=='FILE' and not im.packed_file and not im.has_data and not Path(b.path.abspath(im.filepath)).exists():b.data.images.remove(im)
 b.ops.file.pack_all();b.ops.wm.save_as_mainfile(filepath=str(Path('RuaServico.blend').resolve()))
for i,o in enumerate(cams):
 s.frame_set(i+1);s.camera=o;s.render.filepath=str(Path(o.name+'.png').resolve());b.ops.render.render(write_still=True)
# Export camera-space depth at the same resolution as the PC scenery.
with open('depth.lua','w') as out:
 out.write('local depthRua={\n')
 for o in cams:
  dg=b.context.evaluated_depsgraph_get()
  origin=o.matrix_world.translation
  basis=o.matrix_world.to_3x3()
  z=o.data.lens/36*480
  depths=[]
  for j in range(68):
   for i in range(120):
    v=basis@Vector(((4*i+2-240)/z,(135-(j+.5)*270/68)/z,-1))
    hit,p,n,ix,obj,tr=s.ray_cast(dg,origin,v)
    dist=(p-origin).dot(basis@Vector((0,0,-1))) if hit and (not len(obj.data.materials) or obj.data.materials[0]!=floor) else 100
    depths.append(min(255,max(0,round(dist*8))))
  out.write('"'+''.join('\\%03d'%x for x in depths)+'",\n')
 out.write('}\n')
