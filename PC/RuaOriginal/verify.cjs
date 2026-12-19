const fs=require('fs'),vm=require('vm'),assert=require('assert')
const dir='../../work/outputs/Previa-Cenario-16.40/'
const scripts=html=>[...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(x=>x[1])
const offline=scripts(fs.readFileSync('Jogar.html','utf8'))
const main=scripts(fs.readFileSync(dir+'servico.html','utf8'))[0]
assert.equal(offline[1],main)
const data={Response,DecompressionStream,Uint8Array,atob}
vm.createContext(data);vm.runInContext(offline[0],data)
async function test(){
 const w=await data.fetch('game.wasm')
 assert(WebAssembly.validate(await w.arrayBuffer()))
 let n=0
 const fields={disabled:true,addEventListener(){},classList:{contains(){return false},add(){}},focus(){}}
 const ctx={...data,location:{search:''},console,URLSearchParams,window:{addEventListener(){}},document:{getElementById(){return fields}},canvas:undefined,localStorage:{getItem(){}},addRunDependency(){},removeRunDependency(){},setTimeout:fn=>fn(),FS:{mkdir(){},writeFile(file,b){
  if(file.endsWith('review_config.lua'))assert(b.includes('mode="rua"')&&b.includes('test=true'))
  if(typeof b==='string')return
  let name=file.split('/').at(-1)
  assert(fs.readFileSync(dir+(fs.existsSync(dir+'servico/'+name)?'servico/':'')+name).equals(b),name)
  n++
 }}}
 delete ctx.canvas;fields.getContext=()=>null
 vm.createContext(ctx)
 vm.runInContext(main,ctx);vm.runInContext(offline.find(s=>s.includes('function streetStart(')),ctx)
 await new Promise((done,reject)=>{
 ctx.Module.ccall=()=>assert.equal(n,5297)
 ctx.Module.pauseMainLoop=()=>{}
 ctx.Module.resumeMainLoop=done
 ctx.failed=reject
 ctx.Module.preRun[0]()
 })
 console.log('OK',n,'files, mode=rua, auto-start, wasm')
}
test().catch(e=>{console.error(e.message,e.stack?.slice(-400));process.exitCode=1})
