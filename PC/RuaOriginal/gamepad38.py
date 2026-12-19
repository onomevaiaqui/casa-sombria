"""Local preview. Only stream GameSir input to a same-origin, focused game."""
import os, select, struct, json, time
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit
HOST='127.0.0.1:54931'
def device():
 for node in Path('/sys/class/input').glob('js*'):
  try:
   if [(node/'device/id'/k).read_text().strip() for k in ('vendor','product')]==['3537','1093']:
    return os.open('/dev/input/'+node.name,os.O_RDONLY|os.O_NONBLOCK)
  except OSError:pass
class Preview(SimpleHTTPRequestHandler):
 def log_message(self,*args):pass
 def do_GET(self):
  if self.path!='/servico/gamesir':return super().do_GET()
  ref=urlsplit(self.headers.get('Referer',''))
  if (self.headers.get('Host')!=HOST or ref.netloc!=HOST or ref.path not in ('/servico.html','/rua.html')
      or self.headers.get('Sec-Fetch-Site')!='same-origin' or self.headers.get('Accept')!='text/event-stream'):
   return self.send_error(403)
  self.send_response(200)
  self.send_header('Content-Type','text/event-stream')
  self.send_header('Cache-Control','no-store')
  self.send_header('Cross-Origin-Resource-Policy','same-origin')
  self.end_headers()
  fd=None
  try:
   fd=device()
   if fd is None:
    self.wfile.write(b'retry: 1500\ndata: null\n\n');return
   buttons=[0]*15;axes=[0]*8
   while True:
    ready,_,_=select.select([fd,self.connection],[],[],.45)
    if self.connection in ready:return
    if fd in ready:
     buf=os.read(fd,4096)
     if not buf:return
     for _,value,kind,i in struct.iter_unpack('IhBB',buf):
      if kind&1 and i<len(buttons):buttons[i]=value
      if kind&2 and i<len(axes):axes[i]=round(value/32767,4)
    self.wfile.write(('data: '+json.dumps([buttons,axes])+'\n\n').encode())
  except OSError:pass
  finally:
   if fd is not None:os.close(fd)
if __name__=='__main__':
 os.chdir(Path(__file__).resolve().parent/'../../work/outputs/Previa-Cenario-16.40')
 ThreadingHTTPServer(('127.0.0.1',54931),Preview).serve_forever()
