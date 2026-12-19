import bpy as b,numpy as np,base64
from pathlib import Path
source=Path.home()/'Documents/Casa Sombria - Assets/Personagens/Animações'
def fmt(v):return '{'+','.join('%.6f'%x for x in v)+'}'
out=[]
for name,file in [('downward','Standing Melee Attack Downward'),('crawl','Low Crawl')]:
 b.ops.wm.read_factory_settings(use_empty=True)
 s=b.context.scene;s.render.fps=30
 b.ops.import_scene.fbx(filepath=str(source/(file+'.fbx')))
 mesh=next(o for o in s.objects if o.type=='MESH')
 arm=b.data.objects['Armature']
 assert len(mesh.data.vertices)==408 and tuple(mesh.data.polygons[0].vertices)==(83,230,212)
 frames=[];sockets=[]
 for i in range(1,int(arm.animation_data.action.frame_range[1])+1):
  s.frame_set(i)
  obj=mesh.evaluated_get(b.context.evaluated_depsgraph_get())
  a=np.array([obj.matrix_world@v.co for v in obj.data.vertices])
  def point(n):return np.array(arm.matrix_world@arm.pose.bones['mixamorig:'+n].head)
  root=point('Hips');offset=np.array([root[0] if name=='crawl' else 0,0,a[:,2].min()])
  p=(a-offset)[:,[0,2,1]]*2.04
  frames.append(p)
  if name=='downward':
   wrist=point('RightHand');index=point('RightHandIndex1')
   grip=((index*.8+wrist*.2-offset)*2.04)[[0,2,1]]
   def unit(v):return v/np.linalg.norm(v)
   shaft=unit((index-wrist)[[0,2,1]])
   side=unit(np.cross((point('RightHandThumb2')-wrist)[[0,2,1]],shaft))
   sockets.append(fmt(np.concatenate([grip,shaft,side,np.cross(shaft,side)])))
 a=np.stack(frames)
 if name=='crawl':
  a[-1]=a[0]
 lo=a.min((0,1));span=a.max((0,1))-lo
 data=base64.b64encode(np.rint((a-lo)*255/span).astype('uint8').tobytes()).decode()
 out.append("G.%s={count=%d,fps=30,low=%s,span=%s,data=decode('%s')}"%(name,len(a),fmt(lo),fmt(span),data))
 if sockets:out.append('palmSockets819.downward={'+','.join(sockets)+'}')
 print(name,len(a),lo,span)
Path('motion37.lua').write_text('\n'.join(out)+'\n')
