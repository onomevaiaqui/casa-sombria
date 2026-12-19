// Project one pavement grid onto the existing indexed outdoor backgrounds.
// Keep their illumination, driveways and occluding geometry.
const fs=require('fs'),{unpack}=require('./fundo.cjs')
const paths=require('./vias.json')
const curves=paths.map((p,i)=>{
 const k=i<2?0:1,a=p.slice().sort((a,b)=>a[k]-b[k]),table=[]
 for(let j=1;j<a.length;j++){
  const u=a[j-1],v=a[j]
  for(let t=Math.round(u[k]*100);t<=Math.round(v[k]*100);t++)table[t]=u[1-k]+(v[1-k]-u[1-k])*(t/100-u[k])/(v[k]-u[k])
 }
 return table
})
module.exports=function(dir,put,pal){
 const colors=pal.map(c=>[c&31,c>>5&31,c>>10])
 const grey=Array.from({length:32},(_,l)=>{
 let best=1e9,id=0
 colors.forEach(([r,g,b],i)=>{const v=(r-l)**2+(g-l)**2+(b-l-.45)**2;if(v<best){best=v;id=i}})
 return id})
 const lines=fs.readFileSync('cidade.txt','utf8').trim().split('\n')
 let count=0
 for(let j=0;j<lines.length;j+=5){
 const [,num,prefix,depth]=lines[j].split('\t'),n=Number(num)
 if([133,143,141,117,80].includes(n))continue
 const [a,b,,c]=lines.slice(j+1,j+5).map(l=>l.split('\t').slice(1).map(Number))
 const data=[]
 for(let y=0;y<270;y++)for(let x=0;x<480;x++){
  const u=(x+.5)/240-1,v=1-(y+.5)/135
  const m=a[0]-u*c[0],q=a[1]-u*c[1],r=b[0]-v*c[0],s=b[1]-v*c[1]
  const h=u*c[3]-a[3]+.08*(u*c[2]-a[2]),l=v*c[3]-b[3]+.08*(v*c[2]-b[2])
  const det=m*s-q*r,X=(h*s-q*l)/det,Y=(m*l-h*r)/det,w=c[0]*X+c[1]*Y+c[2]*.08+c[3]
  if(w<.4||w>24||!isFinite(w))continue
  let t=Y,d=0
  if(n>144){if(Y< -22||Y>23)continue;d=Math.abs(X)-3.12}
  else if(Y< -72.8){
   if((X> -3.1&&X<3.1||X>31&&X<39)&&Y> -79)continue
   if(X> -30.8&&X< -25.2&&Y> -79)continue
   const axis=curves[X>18?1:0][Math.round(X*100)]
   d=Math.abs(Y-axis)-4.05;t=X
  }else{
   const axis=curves[X>17?3:2][Math.round(Y*100)]
   d=Math.abs(X-axis)-3.34
  }
  if(!(d>=0&&d<1.67))continue
  const cell=Math.floor(t/1.22),joint=Math.abs(t/1.22-Math.round(t/1.22))*1.22
  const shade=d<.055?-2.2:d<.155?1.25:joint<.022? -1.6:((cell*17%5+5)%5-2)*.21
  data.push([y*480+x,Math.floor(y*68/270)*120+(x>>2),w,shade])
 }
 if(!data.length)continue
 let found=false
 for(const state of ['0','1','0g823','1g823']){
  let p=prefix+state+'_',file=dir+'/'+depth+state+'.lua'
  if(!fs.existsSync(file)||!fs.existsSync(dir+'/'+p+'0'))continue
  let z=unpack(fs.readFileSync(file,'utf8'))
  if(z.length!==8160)continue
  const out=[0,1,2].map(i=>fs.readFileSync(dir+'/'+p+i))
  let changes=0
  for(const [i,k,w,shade] of data){
   if(z[k]!==255&&Math.abs(z[k]/10-w)>.28+w*.035)continue
   const buf=out[Math.floor(i/43200)],ix=i%43200
   const [r,g,b]=colors[buf[ix]],level=(r+g+b)/3
   if(level<2||level>16||Math.max(r,g,b)-Math.min(r,g,b)>3)continue
   const l=Math.max(1,Math.min(16,Math.round(level*.82+1+shade)))
   if(grey[l]!==buf[ix]){buf[ix]=grey[l];changes++}
  }
  if(changes>20){found=true;out.forEach((v,i)=>put(p+i,v))}
 }
 if(found)count++
 }
 console.log('Calçadas',count)
}
