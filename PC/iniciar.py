from pathlib import Path
from http.server import SimpleHTTPRequestHandler,ThreadingHTTPServer
from functools import partial
import sys,webbrowser,threading,hashlib,json
base=Path(__file__).resolve().parent
root=Path(sys.argv[1]).resolve() if len(sys.argv)>1 and not sys.argv[1].startswith('--') else base
if (root/'outputs/Previa-Cenario-16.40').exists():root=root/'outputs/Previa-Cenario-16.40'
if not (root/'game.wasm').is_file():sys.exit('Indique a pasta extraida da copia jogavel PC 875.')
if '--verificar' in sys.argv:
 files=json.loads((base/'manifest.json').read_text())
 bad=[f for f,h in files.items() if not (root/f).is_file() or hashlib.sha256((root/f).read_bytes()).hexdigest()!=h]
 if bad:sys.exit('Diferencas: '+str(bad[:15]))
 print('OK',len(files));sys.exit()
address=('127.0.0.1',54931)
url='http://127.0.0.1:54931/index.html'+('?mode=market823&v=875' if '--mercado' in sys.argv else '')
server=ThreadingHTTPServer(address,partial(SimpleHTTPRequestHandler,directory=str(root)))
print(url,flush=True)
if '--sem-browser' not in sys.argv:threading.Timer(.6,webbrowser.open,args=(url,)).start()
try:server.serve_forever()
except KeyboardInterrupt:server.server_close()
