const fs=require('fs'),z=require('zlib'),path=require('path');
const dir=path.resolve('../../work/outputs/Previa-Cenario-16.40');
const load=n=>fs.readFileSync(path.join(dir,n)),text=n=>load(n).toString()
let html=text('servico.html').replace('src="audio624.js"','src="audio624.js?v=748"')
const files=JSON.parse(html.match(/const files=(\[.*?\]);/)[1])
const chunks=[]
let a=[],lengths=[],size=0
function flush(){
 if(!a.length)return
 const b=z.gzipSync(Buffer.concat(a),{level:2})
 const name='servico/cart'+chunks.length+'.bin'
 fs.writeFileSync(path.join(dir,name),b)
 chunks.push({name,lengths})
 a=[];lengths=[];size=0
}
for(const f of files){
 const b=load(fs.existsSync(path.join(dir,'servico',f))?'servico/'+f:f)
 a.push(b);lengths.push(b.length);size+=b.length
 if(size>6000000)flush()
}
flush()
const loader= `(async()=>{
 let completed=0;
 for(const part of ${JSON.stringify(chunks)}){
  const response=await fetch(part.name,{cache:'no-store'});
  if(!response.ok)throw Error(part.name);
  const stream=response.body.pipeThrough(new DecompressionStream('gzip'));
  const data=new Uint8Array(await new Response(stream).arrayBuffer());
  let offset=0;
  for(const count of part.lengths){
   FS.writeFile('/loaded_game/'+files[completed++],data.subarray(offset,offset+count));
   offset+=count;
  }
  if(offset!==data.length)throw Error('Pacote incompleto');
  status.textContent='Carregando o estacionamento… '+Math.floor(completed*100/files.length)+'%';
 }
})().then(()=>{`
html=html.replace('controls729.js?v=732','controls729.js?v=744').replace("console.log(...args);", "console.log(...args);if(args.join(' ').includes('RUA_ERROR|'))failed(args.join(' ').split('RUA_ERROR|').pop());").replace(/let completed=0;[\s\S]*?\}\}\)\)\.then\(\(\)=>\{/,()=>loader)
.replace(/<title>.*?<\/title>/,'<title>A Última Entrega — Mercado Kennedy</title>')
.replace(/<h2>.*?<\/h2>/,'<h2>Mercado Kennedy · Rua de serviço</h2>')
.replace(/<p class="hint">.*?<\/p>/,'<p class="hint">Use os atalhos abaixo para testar o estacionamento ou a rua de serviço.</p>')
.replace(/<footer>.*?<button id="fullscreen"/,'<footer><a href=?entry=golpe>Golpe</a><a href=?entry=rastejo>Rastejo</a><a href=?entry=patio>Estacionamento</a><a href=?entry=trailer>Trailer</a><a href=?entry=bateria>Capô</a><a href=?entry=avenida>Avenida</a><a href=?entry=esquina>Esquina</a><a href=?entry=escada>Escada</a><a href=?entry=deposito03>Depósito 03</a><a href=?entry=painel05>Quadro 05</a><a href=?entry=portao>Portão</a><button type="button" id="joystick38">Conectar controle</button><button id="fullscreen"')
.replace(/<div style="text-align:center;padding:10px;.*?<script src="ambient623.js">/,'<script src="ambient623.js">')
.replace(/document.title='A Última Entrega.*?play.disabled=false;/, "status.textContent='Entrando no estacionamento…';play.disabled=false;streetStart();")
.replace('function streetStart(){if(!play.disabled)',"function streetStart(){if(!play.disabled&&!document.getElementById('intro').classList.contains('hidden'))")
.replace("function failed(error){","function failed(error){document.getElementById('intro').classList.remove('hidden');")
.replace('const originalGameGetContext=',"window.addEventListener('error',e=>{if(e.message)failed(e.message)});const originalGameGetContext=")
.replace('play.addEventListener(\'click\',()=>{document.getElementById(\'intro\').classList.add(\'hidden\');Module.resumeMainLoop();canvas.focus()});',`play.addEventListener('click',()=>streetStart());
function enableGameSound(){if(!play.disabled){play.click();window.removeEventListener('keydown',enableGameSound,true);window.removeEventListener('pointerdown',enableGameSound,true)}}
window.addEventListener('keydown',enableGameSound,true);window.addEventListener('pointerdown',enableGameSound,true);`)
if(!html.includes('DecompressionStream')||!html.includes('false;streetStart()'))throw Error('loader')
fs.writeFileSync(path.join(dir,'servico.html'),html)
const data={}
for(const f of [...chunks.map(c=>c.name),'game.wasm',...fs.readdirSync(path.join(dir,'music'),{recursive:true}).filter(n=>/\.(ogg|wav|mp3)$/i.test(n)).map(n=>'music/'+n)])data[f]=load(f).toString('base64')
const bridge=`<script>
const localFiles=${JSON.stringify(data)};
async function fetch(url){
 const code=localFiles[url]
 if(!code)return new Response(null,{status:404})
 const bytes=Uint8Array.fromBase64?Uint8Array.fromBase64(code):Uint8Array.from(atob(code),c=>c.charCodeAt(0))
 return new Response(bytes,{headers:{'Content-Type':url==='game.wasm'?'application/wasm':'application/octet-stream'}})
}
</script>`
html=html.replace('<script src="game.js" async></script>','').replace('</body>','<script src="game.js"></script></body>')
.replace(/<script src="([^"?]+)(?:\?[^"]*)?"><\/script>/g,(_,n)=>'<script>\n'+text(n).replaceAll('</script','<\\/script')+'\n</script>')
.replaceAll('game-pixel731.ttf','data:font/ttf;base64,'+load('game-pixel731.ttf').toString('base64'))
.replace('</head>',()=>bridge+'</head>')
fs.writeFileSync('Jogar.html',html)
console.log(chunks.length,'pacotes',files.length,'arquivos',html.length)
