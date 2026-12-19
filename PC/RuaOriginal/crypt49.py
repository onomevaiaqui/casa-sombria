from info49 import D,glb
import bpy as b,math,os
from mathutils import Vector, Matrix
b.ops.wm.read_factory_settings(use_empty=True)
b.ops.import_scene.gltf(filepath=str(glb))
s=b.context.scene
def bounds(o):
 v=[o.matrix_world@Vector(x)for x in o.bound_box]
 return [tuple(round(f(j),3)for j in zip(*v))for f in [min,max]]
s.frame_set(1)
for o in s.objects:
 if o.type=='MESH':print(o.name,o.parent.name,bounds(o))
 if o.animation_data and o.animation_data.action:print(o.name,o.animation_data.action.frame_range[:])
root=b.data.objects["Empty"];root.delta_scale=(.1,.1,.1);b.context.view_layer.update()
s.render.engine='CYCLES';s.cycles.samples=4;s.render.resolution_x=480;s.render.resolution_y=270;s.render.resolution_percentage=100
s.world=b.data.worlds.new('Studio');s.world.color=(.055,.053,.049)
def aim(o,pos):o.rotation_euler=(Vector(pos)-o.location).to_track_quat('-Z','Y').to_euler()
for loc,energy,size,color in [((-.65,-1.5,1.1),82,1.2,(1,.81,.58)),((1,-1,.1),28,1.1,(.57,.73,1)),((.1,.9,1.2),78,.8,(1,.76,.45))]:
 b.ops.object.light_add(type='AREA',location=loc);l=b.context.object;l.data.energy=energy;l.data.size=size;l.data.color=color;aim(l,(0,0,0))
b.ops.object.camera_add(location=(0,-3,0));cam=b.context.object;aim(cam,(0,0,0));s.camera=cam;cam.data.type='ORTHO';cam.data.ortho_scale=1.9
def render(n):
 s.render.filepath=os.path.abspath(n+'.png');b.ops.render.render(write_still=True)
if __name__=='__main__':
 render('Cry49')
