const {JSDOM}=require('jsdom'),fs=require('fs'),vm=require('vm'),assert=require('assert')
const dir='../../work/outputs/Previa-Cenario-16.40/'
const html=fs.readFileSync(dir+'servico.html','utf8')
function test(s){
 const dom=new JSDOM(s,{url:'https://example.invalid/',runScripts:'outside-only'})
 const w=dom.window
 Object.assign(w,{structuredClone,requestAnimationFrame:()=>0,fetch:async()=>new Response('')})
 try{
 for(const script of w.document.scripts){
 const file=script.getAttribute('src')?.split('?')[0]
 if(file==='game.js') continue
 new vm.Script(file?fs.readFileSync(dir+file,'utf8'):script.textContent).runInContext(dom.getInternalVMContext())
 }
 assert.equal(typeof w.streetStart,'function')
 }finally{w.close()}
}
assert.throws(()=>test(html.replace('()=>streetStart()','streetStart')),/streetStart is not defined/)
test(html)
console.log('OK script order')
