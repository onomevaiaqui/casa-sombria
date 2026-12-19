// CGVerse, Cryptex, CC BY 4.0. Re-lettered and animated for the inventory.
module.exports=function({put,cp}){
 const load=n=>cp.execFileSync('build/import',[n+'.png'])
 const frames=['Lock49','Unlock491','Unlock492','Unlock493','Unlock494','Open49'].map(load)
 const hist=new Map()
 for(const buf of frames)for(let j=0;j<buf.length;j+=3){
   const c=(buf[j]>>3)|((buf[j+1]>>3)<<5)|((buf[j+2]>>3)<<10)
   hist.set(c,(hist.get(c)||0)+1)
 }
 const colors=[...hist.keys()].sort((a,b)=>hist.get(b)-hist.get(a)).slice(0,224)
 const rgb=n=>[n&31,(n>>5)&31,n>>10]
 const map=new Map()
 function idx(buf,j){
   const c=(buf[j]>>3)|((buf[j+1]>>3)<<5)|((buf[j+2]>>3)<<10)
   if(!map.has(c)){
    const [r,g,b]=rgb(c);let best=Infinity,i=0
    colors.forEach((v,k)=>{let [x,y,z]=rgb(v),d=(r-x)**2+(g-y)**2+(b-z)**2;if(d<best){best=d;i=k}})
    map.set(c,i)
   }
   return map.get(c)
 }
 const dims={}
 function slice(name,buf,x,y,w,h){
  const tile=Buffer.alloc(w*h)
  for(let j=0;j<h;j++)for(let i=0;i<w;i++)tile[j*w+i]=idx(buf,3*((y+j)*480+x+i))
  dims[name]=[w,h];put(name,tile)
 }
 frames.forEach((b,i)=>{for(let j=0;j<3;j++)slice('item_cry49_'+i+'_'+j,b,0,j*90,480,90)})
 for(const c of 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'){
   const b=load('Dial49'+c)
   for(let i=0;i<5;i++)slice('item_dial49_'+(i+1)+c,b,121+42*i,68,42,134)
 }
 return {dims,colors}
}
