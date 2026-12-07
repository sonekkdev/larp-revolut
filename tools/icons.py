import os, json, struct, zlib
from PIL import Image

ROOT = r"C:\Users\Shadow\Documents\Default Project\larp-revolut"
SRC = os.path.join(
    ROOT, "work", "Payload", "Revolut.app", "AppIcon-Production60x60@2x.png"
)
ICONSET = os.path.join(
    ROOT, "app", "Resources", "Assets.xcassets", "AppIcon.appiconset"
)


def decode_cgbi(path):
    data = open(path, "rb").read()
    pos = 8
    idat = b""
    w = h = 0
    while pos < len(data):
        length = int.from_bytes(data[pos : pos + 4], "big")
        ctype = data[pos + 4 : pos + 8]
        chunk = data[pos + 8 : pos + 8 + length]
        pos += 12 + length
        if ctype == b"IHDR":
            w, h = struct.unpack(">II", chunk[:8])
        elif ctype == b"IDAT":
            idat += chunk
        elif ctype == b"IEND":
            break

    raw = zlib.decompress(idat, -15)
    bpp = 4
    stride = w * bpp
    out = bytearray()
    prev = bytearray(stride)
    p = 0
    for _ in range(h):
        f = raw[p]
        p += 1
        line = bytearray(raw[p : p + stride])
        p += stride
        if f == 1:
            for i in range(bpp, stride):
                line[i] = (line[i] + line[i - bpp]) & 0xFF
        elif f == 2:
            for i in range(stride):
                line[i] = (line[i] + prev[i]) & 0xFF
        elif f == 3:
            for i in range(stride):
                a = line[i - bpp] if i >= bpp else 0
                line[i] = (line[i] + ((a + prev[i]) >> 1)) & 0xFF
        elif f == 4:
            for i in range(stride):
                a = line[i - bpp] if i >= bpp else 0
                b = prev[i]
                c = prev[i - bpp] if i >= bpp else 0
                pa = abs(b - c)
                pb = abs(a - c)
                pc = abs(a + b - 2 * c)
                pr = a if (pa <= pb and pa <= pc) else (b if pb <= pc else c)
                line[i] = (line[i] + pr) & 0xFF
        out += line
        prev = line

    img = Image.frombytes("RGBA", (w, h), bytes(out))
    r, g, b, a = img.split()
    return Image.merge("RGBA", (b, g, r, a))


src = decode_cgbi(SRC)
flat = Image.new("RGB", src.size, (0, 0, 0))
flat.paste(src.convert("RGB"), mask=src.split()[3])

slots = [
    ("icon-40.png", 40, "iphone", "2x", "20x20"),
    ("icon-60.png", 60, "iphone", "3x", "20x20"),
    ("icon-58.png", 58, "iphone", "2x", "29x29"),
    ("icon-87.png", 87, "iphone", "3x", "29x29"),
    ("icon-80.png", 80, "iphone", "2x", "40x40"),
    ("icon-120b.png", 120, "iphone", "3x", "40x40"),
    ("icon-120.png", 120, "iphone", "2x", "60x60"),
    ("icon-180.png", 180, "iphone", "3x", "60x60"),
    ("icon-1024.png", 1024, "ios-marketing", "1x", "1024x1024"),
]

images = []
for name, size, idiom, scale, slot in slots:
    img = flat.resize((size, size), Image.LANCZOS)
    img.save(os.path.join(ICONSET, name), "PNG")
    images.append({"filename": name, "idiom": idiom, "scale": scale, "size": slot})
    print(name, size)

with open(os.path.join(ICONSET, "Contents.json"), "w") as f:
    json.dump(
        {"images": images, "info": {"author": "xcode", "version": 1}}, f, indent=2
    )

print("icon set updated")
