"""Install only Android entries from the matching official Godot template archive."""
import io, json, sys, urllib.request, zipfile
from pathlib import Path
URL='https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz'
SIZE=1281349702
class RemoteZip(io.RawIOBase):
 def __init__(self): self.pos=0; self.url=URL; self.cache={}
 def readable(self): return True
 def seekable(self): return True
 def tell(self): return self.pos
 def seek(self,offset,whence=0):
  self.pos=offset if whence==0 else self.pos+offset if whence==1 else SIZE+offset
  return self.pos
 def read(self,n=-1):
  if n<0:n=SIZE-self.pos
  if n==0:return b''
  start=self.pos; end=min(SIZE-1,start+n-1)
  key=(start,end)
  if key not in self.cache:
   request=urllib.request.Request(self.url,headers={'Range':f'bytes={start}-{end}','User-Agent':'Godot-Android-Setup'})
   with urllib.request.urlopen(request,timeout=120) as response:
    if response.status!=206: raise RuntimeError('Official server does not support range downloads; use full archive instead')
    data=response.read()
   if len(data)!=end-start+1:raise RuntimeError('Incomplete range response')
   self.cache[key]=data
  data=self.cache[key]; self.pos+=len(data); return data
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
with zipfile.ZipFile(RemoteZip()) as archive:
 version=archive.read('templates/version.txt').decode().strip()
 if version!='4.7.2.stable':raise RuntimeError('Template version mismatch: '+version)
 print('Official archive version:',version,flush=True)
 for name in ['android_debug.apk','android_release.apk','android_source.zip']:
  info=archive.getinfo('templates/'+name)
  data=archive.read(info)
  (out/name).write_bytes(data)
  print(name,len(data),'bytes; ZIP CRC verified',flush=True)
(out/'version.txt').write_text(version)
