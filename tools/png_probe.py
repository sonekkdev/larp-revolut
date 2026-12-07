import struct, zlib
from PIL import Image

path = r"C:\Users\Shadow\Documents\Default Project\larp-revolut\work\Payload\Revolut.app\AppIcon-Production60x60@2x.png"
data = open(path, "rb").read()
print("sig", data[:8])
print("first chunks", data[8:40])
pos = 8
found = []
while pos < len(data):
    length = int.from_bytes(data[pos : pos + 4], "big")
    ctype = data[pos + 4 : pos + 8]
    found.append(ctype)
    pos += 12 + length
    if ctype == b"IEND":
        break
print(found[:10], "count", len(found))
