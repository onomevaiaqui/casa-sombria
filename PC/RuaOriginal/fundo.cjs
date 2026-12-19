// Use the same 3D parking scene in all views. Retain the shop and trailer plates.
const fs=require('fs')
function unpack(s){
 const a=s.match(/\\\d{3}/g).map(x=>Number(x.slice(1))),out=[]
 for(let j=0;j<a.length;j+=2)for(let k=0;k<a[j];k++)out.push(a[j+1])
 return out
}
function packed(z){
 let a='return "'
 const byte=v=>'\\'+String(v).padStart(3,'0')
 for(let i=0;i<z.length;){let j=i+1;while(j<z.length&&z[j]===z[i]&&j-i<255)j++
 a+=byte(j-i)+byte(z[i]);i=j}
 return a+'"\n'
}
module.exports=function(n,pixels,dir,put,pal){
 const base={80:'370_world_80_',133:'388_bar_133_',143:'872_market_143_',141:'812_battery_',117:'370_world_117_'}[n]
 const z=fs.readFileSync('z'+n+'.depth','utf8').match(/\\\d{3}/g).map(v=>Number(v.slice(1)))
 // Preserve the approved indexed parking plates, including their depth buffers.
 const limits={
  133:[[64,116,135],[68,109,141],[77,105,144],[89,104,147],[117,103,155],[129,100,156],[153,97,145],[155,97,130],[170,95,134],[180,102,133],[191,94,128],[196,92,116],[213,89,119],[231,92,114],[233,99,110]],
  143:[[228,78,96],[232,69,100],[239,66,101],[257,65,106],[277,65,109],[299,65,104],[302,64,96],[319,62,98],[335,63,92],[337,64,83],[359,63,86],[373,65,85],[378,71,79]],
  80:[[294,101,112],[299,93,115],[312,91,117],[334,92,122],[350,90,122],[355,90,118],[358,91,112],[369,89,113],[381,93,110],[383,93,105],[398,91,109],[411,94,106],[413,97,104]]
 }[n]
 function scene(x,y){
  if(n===141)return false
  if(limits && x>=limits[0][0] && x<=limits.at(-1)[0]){
   const j=limits.findIndex(v=>v[0]>=x),a=limits[Math.max(0,j-1)],b=limits[j],f=(x-a[0])/(b[0]-a[0]||1)
   if(y>=a[1]-1+(b[1]-a[1])*f && y<=a[2]+1+(b[2]-a[2])*f)return false
  }
  if(n===133){
   const shop=(x>=374 && y>=75-.26*(x-391) && y<=163+.144*(x-374) && (x>=391 || y>=75+(391-x)*1.78))
   const trailer=x>=307 && x<=369 && y>=80+.08*Math.abs(x-334) && y<=110+(x-307)*.11 && x+Math.min(y-100,0)*.45>=307
   return !(shop || trailer)
  }
  if(n===80)return x>125+y*.074
  if(n===143)return !(x>=466 && y>=63 && y<=88 && x+Math.min(y-80,0)*.38>=466)
  return true
 }
 for(const state of ['0','1','0g823','1g823']){
  const key=base+state,depth='qd'+key+'.lua'
  if(!fs.existsSync(dir+'/q'+key+'_0'))continue
  for(let t=0;t<3;t++){
   const name='q'+key+'_'+t,out=fs.readFileSync(dir+'/'+name)
   for(let k=0;k<43200;k++){
    const x=k%480,y=Math.floor(k/480)+t*90
    if(scene(x,y))out[k]=pixels[k+t*43200]

   }
   put(name,out)
  }
  if(n===141){put(depth,fs.readFileSync(dir+'/'+depth));continue}
  if(fs.existsSync(dir+'/'+depth)){
   let orig=unpack(fs.readFileSync(dir+'/'+depth,'utf8'))
   if(orig.length!==8160||z.length!==8160)throw Error(depth)
   put(depth,packed(z.map((v,i)=>scene(i%120*4+2,Math.floor(i/120)*4+2)?v:orig[i])))
  }
 }
}
module.exports.unpack=unpack
