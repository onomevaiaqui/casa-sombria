const vm=require('vm'),fs=require('fs'),assert=require('assert')
const dir='../../work/outputs/Previa-Cenario-16.40/'
let play,last,seq=[]
const node=()=>({gain:{},playbackRate:{},frequency:{},Q:{},connect(){},start(){seq.push(this.buffer)}})
const w={AudioContext:class{resume(){}decodeAudioData(x){return x}createBufferSource(){return node()}createGain(){return node()}createBiquadFilter(){return node()}}}
const c=vm.createContext({window:w,performance,fetch:async url=>({ok:fs.existsSync(dir+url),arrayBuffer:async()=>url}),document:{createElement:()=>({style:{}}),body:{appendChild(){}},getElementById:()=>({addEventListener:(k,fn)=>play=fn})}})
vm.runInContext(fs.readFileSync(dir+'audio624.js','utf8'),c)
;(async()=>{await play();assert(w.audio624.ready,JSON.stringify(w.audio624.errors));for(let n of ['madeira','terra','grama','asfalto','calcada','concreto','metal','escada','cascalho','azulejo']){
seq=[];for(let j=0;j<10;j++)w.step292Event('STEP292|'+n)
assert(seq.length===10&&seq.every((s,i)=>s.includes('steps48/')&&s!==seq[i-1]));console.log(n,seq[0])
}})()
