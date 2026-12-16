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
s.eevee.taa_render_samples=3;s.render.resolution_percentage=50
for i in specs:
 c=cams[i-1];cam.matrix_world=Matrix(c['view']).inverted();cam.data.lens=specs[i][2];s.render.filepath=str(O/f'{i}.png');bpy.ops.render.render(write_still=True)












