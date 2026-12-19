from pathlib import Path
import json,struct
D=Path.home()/'Documents/Casa Sombria - Assets/Praça/Coreto'
glb=next((D/'source').rglob('*.glb'))
with open(glb,'rb') as f:
 f.seek(12);j=json.loads(f.read(struct.unpack('<I',f.read(4))[0]+4)[4:])
if __name__=='__main__':
 print(len(j['nodes']),len(j['meshes']),len(j.get('animations',[])))
 for i,n in enumerate(j['nodes'][:24]):print(i,n['name'],n.get('translation',[]),n.get('mesh'))
