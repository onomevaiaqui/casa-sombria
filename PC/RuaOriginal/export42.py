import bpy as b,numpy as np,base64
from pathlib import Path
source=Path.home()/'Documents/Casa Sombria - Assets/Personagens/Animações'
def fmt(v):return '{'+','.join('%.6f'%x for x in v)+'}'
out=[]
for name,file in [('stairs','Running Up Stairs')]:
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
  frames.append((a*2.04,{side:[point(side+n)*2.04 for n in ('UpLeg','Leg','Foot','ToeBase')] for side in ('Left','Right')}))
assert len(frames)==19
def unit(v):return v/np.linalg.norm(v)
def basis(v):
 z=unit(v);y=unit(np.cross(z,[1,0,0]))
 return np.stack([np.cross(y,z),y,z])
def smooth(t):
 t=np.clip(t,0,1)
 return t*t*(3-2*t)
weights=np.zeros((len(mesh.vertex_groups),408,1))
for v in mesh.data.vertices:
 for g in v.groups:weights[g.group,v.index]=g.weight
def pose(i,sign):
 # Use the original swing timing, replacing FBX travel with two game treads per cycle.
 a,bones=frames[i]
 stride=.36*1.852/1.8
 rise=sign*.92/6*1.852/1.8
 root=np.array([0,-i*.60/18,i*.55/18])
 p=a-root
 # Lower the pelvis slightly on landing when running down.
 p[:,2]-=.105 if sign<0 else .065
 result=p.copy()
 for side,(hip,knee,foot,toe) in bones.items():
  offset=0 if side=='Right' else 9
  t=(i-offset+4)%18-4
  # Planted through toe-off, then a single swing to the next tread.
  u=smooth((t-3)/11)
  target=foot-root
  # Retain the actual swing arc between contacts.
  swing=np.sin(np.pi*u)
  target[1]+=(1-.65*swing)*((-.145+t*stride/9-2*stride*u)-(toe-root)[1])
  target[2]+=rise*(2*u-t/9)+.012+(.139 if sign>0 else .092)*swing-(toe-root)[2]
  hip=hip-root;knee=knee-root;foot=foot-root
  for pt in (hip,knee,foot):pt[2]-=.105 if sign<0 else .065
  l1=np.linalg.norm(knee-hip);l2=np.linalg.norm(foot-knee)
  axis=unit(target-hip);dist=min(np.linalg.norm(target-hip),l1+l2-.0001)
  target=hip+axis*dist
  forward=unit(knee-hip-unit(foot-hip)*((knee-hip)@unit(foot-hip)));bend=unit(forward-axis*(forward@axis))
  d=(dist**2+l1*l1-l2*l2)/(2*dist)
  joint=hip+axis*d+bend*np.sqrt(max(0,l1*l1-d*d))
  for group,base,end,newbase,newend in [('UpLeg',hip,knee,hip,joint),('Leg',knee,foot,joint,target),('Foot',foot,foot+[0,0,1],target,target+[0,0,1]),('ToeBase',foot,foot+[0,0,1],target,target+[0,0,1])]:
   w=weights[mesh.vertex_groups['mixamorig:'+side+group].index]
   result+=w*((p-base)@basis(end-base).T@basis(newend-newbase)+newbase-p)
 return result[:,[0,2,1]]
for key,sign in [('stairsUp',1),('stairsDown',-1)]:
 a=np.stack([pose(i,sign) for i in range(19)])
 a[-1]=a[0]
 lo=a.min((0,1));span=a.max((0,1))-lo
 data=base64.b64encode(np.rint((a-lo)*255/span).astype('uint8').tobytes()).decode()
 out.append("G.%s={count=19,fps=30,low=%s,span=%s,data=decode('%s')}"%(key,fmt(lo),fmt(span),data))
 print(key,lo,span)
Path('stairs41.lua').write_text(chr(10).join(out)+chr(10))
