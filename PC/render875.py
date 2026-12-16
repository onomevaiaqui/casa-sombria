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
pass
from mathutils.bvhtree import BVHTree
boxes=json.loads((D/'collisions.json').read_text());source=(R/'work/build-interior823.py').read_text(encoding='utf-8');source=source.replace('inside=(.20<x<10.5','inside=(-1.0<x<10.5');exec(source[source.index('def walk('):source.index('leaves=')]);bv=tree()
import shutil
leaves=[o for o in s.objects if o.name.startswith('folha vidro')];closed={o:o.matrix_world.copy()for o in leaves}
for state in range(5):
 for ob in leaves:
  lower='A'in ob.name;h=Vector((10.7,11.85 if lower else 14.05,0));ob.matrix_world=Matrix.Translation(h)@Matrix.Rotation((-1 if lower else 1)*math.pi/2*state/4,4,'Z')@Matrix.Translation(-h)@closed[ob]
 pass
 for c in cams:
  i=cams.index(c)+1
  if i!=3:continue
  if state and i in [1,2,3,5,6,9,10]:
   for ext in ['.png','.depth']:shutil.copyfile(O/(c['name']+'_0'+ext),O/(c['name']+'_'+str(state)+ext))
   continue
  cam.matrix_world=Matrix(c['view']).inverted();p=Matrix(c['m'])@Matrix(c['view']).inverted();cam.data.lens=p[0][0]*18;bpy.context.view_layer.update();s.render.filepath=str(O/(c['name']+'_'+str(state)+'.png'));bpy.ops.render.render(write_still=True);print('DONE829',c['name'],state,flush=True)
  inv=p.inverted();v=Matrix(c['view']);raw=bytearray()
  for yy in range(68):
   for xx in range(120):
    q=inv@Vector(((xx+.5)/120*2-1,1-(yy+.5)/68*2,-1,1));q/=q.w;ray=(cam.matrix_world.to_3x3()@Vector(q[:3])).normalized();hit=bv.ray_cast(cam.location,ray,100)[0];raw.append(max(1,min(255,round(-(v@hit).z*10)))if hit is not None else 255)
  (O/(c['name']+'_'+str(state)+'.depth')).write_bytes(raw)


