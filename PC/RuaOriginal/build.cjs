const fs = require('fs'),
  cp = require('child_process'),
  path = require('path');
const dir = path.resolve('../../work/outputs/Previa-Cenario-16.40');
const read = (n) => fs.readFileSync(n, 'utf8');
const src = (n) => read(path.join(dir, n));
const put = (n, data) => fs.writeFileSync('build/' + n, data);
if (!read("depth.lua").trim().endsWith("}") || read("depth.lua").length<326410) throw Error("Render incompleto");
const inputs = ['Esquina','Rua','Doca','Grade','Portao','Passagem','Lateral','Curva','Deposito','Portas','Impacto','Escada','Beco',...Array.from({length:13},(_,i)=>'Armazem'+(14+i)),'Novo133','Novo143','Novo141','Novo117','Novo80'].map((n) =>
  cp.execFileSync('build/import', [n + '.png']),
);
// Match the market's cool pavement before mapping the plates to its palette.
const bayer=[0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5];
for(const b of inputs) for(let n=0;n<480*270;n++){
 const i=n*3,r=b[i],g=b[i+1],blue=b[i+2],l=.29*r+.59*g+.12*blue;
 const grain=(bayer[n%4+4*(Math.floor(n/480)%4)]-7.5)*.72;
 const ambient=Math.min(1,l/29)*Math.max(0,1-l/115);
 const level=.84*l+ambient*11+grain+3;
 const sat=.32+.24*Math.min(1,Math.abs(r-blue)/38);
 const clamp=x=>Math.max(0,Math.min(255,Math.round(x)));
 b[i]=clamp(level+(r-l)*sat-.05*l);
 b[i+1]=clamp(level+(g-l)*sat+.017*l);
 b[i+2]=clamp(level+(blue-l)*sat+.072*l+ambient*2);
}
const count = new Map();
function rgb(c) {
  return [c & 31, (c >> 5) & 31, c >> 10];
}
function color(b, i) {
  return (b[i] >> 3) | ((b[i + 1] >> 3) << 5) | ((b[i + 2] >> 3) << 10);
}
for (const b of inputs)
  for (let i = 0; i < b.length; i += 3) {
    const c = color(b, i);
    count.set(c, 1 + (count.get(c) || 0));
  }
const pal=src('street196.lua').match(/local palette=\{([^}]+)\}/)[1].match(/\d+/g).map(Number);
let indices = new Map();
for (const c of count.keys()) {
  let best = Infinity;
  pal.forEach((p, i) => {
    const a = rgb(c),
      d = rgb(p).reduce((v, x, j) => v + (x - a[j]) ** 2, 0);
    if (d < best) {
      best = d;
      indices.set(c, i);
    }
  });
}
for (const [i, b] of inputs.entries()) {
  const pixels = Buffer.alloc(480 * 270);
  for (let n = 0; n < pixels.length; n++)
    pixels[n] = indices.get(color(b, n * 3));
  if(i>=26){ require('./fundo.cjs')([133,143,141,117,80][i-26],pixels,dir,put,pal);continue; }
  for (let t = 0; t < 3; t++)
    put(
      'rua_servico_'+(i+1)+'_'+t,
      pixels.subarray(t * 43200, (t + 1) * 43200),
    );
}
require('./passeio.cjs')(dir,put,pal)
const art49=require('./assets49.cjs')({put,cp});
const additions = fs.readdirSync('build').filter(n=>n.startsWith('rua_servico_'));
const manifest49=Object.entries(art49.dims).map(([n,[w,h]])=>'1 '+(w*h)+' '+n+' '+JSON.stringify({type:'bitmap',width:w,height:h})+'\r\n').join('')
put('lupi_manifest.txt',src('lupi_manifest.txt')+manifest49+additions.map(n=>'1 43200 '+n+' {"type":"bitmap","width":480,"height":90}\r\n').join(''));
put(
  'yard39.lua',
  src('yard39.lua').replace(
    /return Y\s*$/,
    read('mat.lua')+read('depth.lua')+read('rua.lua') + '\nreturn Y\n',
  ),
);
put(
  'game.lua',
  src('game.lua').replace("dialogue:notify('Falha ao exibir a rua: '..tostring(err));return", "print('RUA_ERROR|'..tostring(err));dialogue:notify('Falha ao exibir a rua: '..tostring(err));return").replace(
    "cfg.mode=='parking143'then streetMode=true;ensureStreet().enterFront39(-32.8,-76.4,2.1)",
    "cfg.mode=='rua'then streetMode=true;local starts={trailer={-23.65,-55.35,math.pi},bateria={-31.03,-58.7,-math.pi/2},vagas={-29,-65,-math.pi/2},carro={-44.15,-83.8,math.pi/2},impacto={-45.7,-81.2,0},rampa={-47.48,-43,0},escada={-47.48,-43,0},entrada={-37.8,-55.6,math.pi/2},acesso={-38.9,-48,0},porta={-47.48,-65,-math.pi/2},dentro={-52,-65,math.pi/2},abaixado={-48.45,-65,-math.pi/2},poste={-34.5,-72,math.pi},passeio={-37.5,-75.5,math.pi},curva={-36,-81.7,-math.pi/2},esquina={-43,-81.5,math.pi},calcada={-42,-84.15,math.pi},mercado={-28,-62,math.pi},passagem={-37.5,-53.5,math.pi/2},avenida={-32,-80,-math.pi/2},rua={-44,-78,math.pi},doca={-44,-60,math.pi},beco={-44,-33.5,math.pi},portao={-44,-40,math.pi}};local st=starts[cfg.entry] or {-32.8,-76.4,2.1};ensureStreet().enterFront39(st[1],st[2],st[3])",
  ),
);
additions.push(...Object.keys(art49.dims));
require('./motion37.cjs')({src,put,read,art49})
require('./pad39.cjs')({src,put,read})
const files = fs.readdirSync('build').filter((n) => n !== 'import');
fs.mkdirSync(dir + '/servico', { recursive: true });
for (const f of files) fs.copyFileSync('build/' + f, dir + '/servico/' + f);
fs.writeFileSync(
  dir + '/servico.html',
  src('index.html').replace('const files=[','const files=['+additions.map(n=>JSON.stringify(n)).join(',')+',')
    .replace(
      'const q=new URLSearchParams(location.search);',
      "const q=new URLSearchParams(location.search);if(q.get('entry')!=='campanha'){q.set('mode','rua');q.set('skipIntro','1');}",
    )
    .replace(
      'await fetch(name,',
      'await fetch(' +
        JSON.stringify(files) +
        ".includes(name)?'servico/'+name:name,",
    ),
);
require('./launch.cjs');
