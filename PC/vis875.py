import bpy,json,math,sys
from pathlib import Path
from mathutils import Matrix,Vector
R=Path.cwd();O=R/'outputs/Mercado-Cameras-875';D=R/'outputs/Mercado-Interior-823';s=bpy.context.scene;cam=s.camera;cams=json.loads((D/'cameras.json').read_text())
exec(Path('work/roof875.py').read_text())
specs={
1:((2.48,10.6,5.0),(2.39,8.0,.7),17.5),
2:((8.35,11.2,4.15),(4.12,11.1,.79),21),
3:((8.15,11.25,4.95),(4.12,13.1,.79),19),
9:((8.35,15.1,4.15),(4.12,15.05,.79),21),
10:((-.18,7.1,4.45),(-.1,12.0,.75),19),
5:((6.05,16.2,3.85),(2.35,17.95,.8),21),
14:((3.05,16.05,4.1),(7.15,18.05,.75),18),
4:((8.25,8.85,4.55),(8.9,12.55,.7),21),
11:((8.55,18.45,4.45),(8.35,15.05,.75),21),
12:((8.6,12.15,4.55),(8.55,8.85,.75),19),
6:((9.5,6.4,3.95),(5.7,4.85,.8),19)}
for i,(pos,target,lens) in specs.items():
 cam.location=pos;cam.rotation_euler=(Vector(target)-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.lens=lens;bpy.context.view_layer.update();v=cam.matrix_world.inverted();p=cam.calc_matrix_camera(bpy.context.evaluated_depsgraph_get(),x=960,y=540);cams[i-1].update(pos=list(pos),view=[list(r)for r in v],m=[list(r)for r in p@v],anchor=target[:2])
(O/'cameras.json').write_text(json.dumps(cams))
from mathutils.bvhtree import BVHTree
boxes=json.loads((D/'collisions.json').read_text());source=(R/'work/build-interior823.py').read_text(encoding='utf-8');source=source.replace('inside=(.20<x<10.5','inside=(-1.0<x<10.5');exec(source[source.index('def walk('):source.index('leaves=')]);bv=tree()
for i in specs:
 c=cams[i-1]
 c['grid']={'x0':-1.0,'y0':0.,'step':.1,'w':120,'h':205}
 v=Matrix(c['view']);p=Matrix(c['m']);origin=Vector(c['pos']);g=c['grid'];raw=bytearray((g['w']*g['h']+7)//8);partial=bytearray(len(raw))
 for iy in range(g['h']):
  for ix in range(g['w']):
   x=g['x0']+ix*g['step'];y=g['y0']+iy*g['step']
   # Sample visibility independently of collision-cell rounding.
   framed=True
   for z in [0,1.8]:
    q=p@Vector((x,y,z,1));q.w=q.w if abs(q.w)>.00001 else .00001;sx=(q.x/q.w+1)*240;sy=(1-q.y/q.w)*135
    if q.w<=.15 or not(7<sx<473 and 17<sy<262):framed=False
   if not framed:continue
   seen=0;head=False
   for z in [.7,1.35,1.78]:
    ray=Vector((x,y,z))-origin
    if bv.ray_cast(origin,ray.normalized(),ray.length-.08)[0]is None:
     seen+=1
     if z==1.78:head=True
   if head:n=iy*g['w']+ix;partial[n//8]|=1<<(n%8)
   if seen>=2:n=iy*g['w']+ix;raw[n//8]|=1<<(n%8)
 c['visHex']=raw.hex();c['partialVisHex']=partial.hex()
(O/'cameras.json').write_text(json.dumps(cams,indent=2));print('CAMERAS831')
