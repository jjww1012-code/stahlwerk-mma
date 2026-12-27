import struct,json,sys,numpy as np
from compression import zstd
def P(path):
    b=open(path,'rb').read(); raw=zstd.decompress(b[4:]); n=struct.unpack('<I',raw[:4])[0]; m=json.loads(raw[4:4+n]); s=m['_s']; o=4+n
    return m,(lambda k: raw[o+s[k][0]:o+s[k][0]+s[k][1]])
