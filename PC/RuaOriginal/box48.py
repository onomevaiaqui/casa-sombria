from pathlib import Path
import bpy as b,numpy as np
from mathutils import Vector
D=Path.home()/'Documents/Casa Sombria - Assets/Mercado Kennedy/Depósito 03'
def box48():
 b.ops.import_scene.fbx(filepath=str(D/'FuseBox/source/Fuse_Box.fbx'))
 o=next(p for p in b.context.selected_objects if p.type=='MESH')
 o.data.transform(o.matrix_world);o.parent=None;o.matrix_world=__import__('mathutils').Matrix.Identity(4)
 m=b.data.materials.new('Caixa48');m.use_nodes=True
 bs=m.node_tree.nodes['Principled BSDF']
 for slot,suf in [('Base Color','BaseColor'),('Metallic','Metallic'),('Roughness','Roughness')]:
  t=m.node_tree.nodes.new('ShaderNodeTexImage');t.image=b.data.images.load(str(next((D/'FuseBox/textures').glob('*'+suf+'.png'))));t.image.pack()
  if suf!='BaseColor':t.image.colorspace_settings.name='Non-Color'
  m.node_tree.links.new(t.outputs[0],bs.inputs[slot])
 o.data.materials.clear();o.data.materials.append(m)
 b.ops.object.select_all(action='DESELECT');o.select_set(True);b.context.view_layer.objects.active=o
 b.ops.object.mode_set(mode='EDIT');b.ops.mesh.select_all(action='SELECT');b.ops.mesh.separate(type='LOOSE');b.ops.object.mode_set(mode='OBJECT')
 return list(b.context.selected_objects)
if __name__=='__main__':
 b.ops.wm.read_factory_settings(use_empty=True)
 objs=box48()
 for i,o in enumerate(objs):
  v=np.array([v.co[:] for v in o.data.vertices])
  print(i,len(v),((v.min(0)+v.max(0))/2).round(2),(v.max(0)-v.min(0)).round(2))
 s=b.context.scene;s.render.engine='CYCLES';s.cycles.samples=4;s.render.resolution_x=480;s.render.resolution_y=360;s.render.resolution_percentage=100
 for sign in [-1,1]:
  b.ops.object.light_add(type='AREA', location=(-7,-14+sign*6,34));l=b.context.object;l.data.energy=750;l.data.size=5
  b.ops.object.camera_add(location=(-6.75,-14+sign*10,32));s.camera=b.context.object;s.camera.data.lens=38
  for p in [l,s.camera]:p.rotation_euler=(Vector((-6.75,-13.8,32.1))-p.location).to_track_quat('-Z','Y').to_euler()
  s.render.filepath=__import__('os').path.abspath('box'+str(sign)+'.png');b.ops.render.render(write_still=True)
