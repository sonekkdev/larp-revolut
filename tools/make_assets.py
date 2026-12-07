import os, json, shutil, struct, zlib
from PIL import Image

ROOT = r"C:\Users\Shadow\Documents\Default Project\larp-revolut"
APP = os.path.join(ROOT, "work", "Payload", "Revolut.app")
RES = os.path.join(ROOT, "app", "Resources")
ICONSET = os.path.join(RES, "Assets.xcassets", "AppIcon.appiconset")
COLORSET = os.path.join(RES, "Assets.xcassets", "LaunchBackground.colorset")
FONTS = os.path.join(RES, "Fonts")

os.makedirs(ICONSET, exist_ok=True)
os.makedirs(COLORSET, exist_ok=True)
os.makedirs(FONTS, exist_ok=True)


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


src = decode_cgbi(os.path.join(APP, "AppIcon-Production60x60@2x.png"))
flat = Image.new("RGB", src.size, (0, 0, 0))
flat.paste(src.convert("RGB"), mask=src.split()[3])


def save(size, name):
    out = flat.resize((size, size), Image.LANCZOS)
    out.save(os.path.join(ICONSET, name), "PNG")
    print(name, out.size)


save(120, "icon-120.png")
save(180, "icon-180.png")
save(1024, "icon-1024.png")

contents = {
    "images": [
        {"filename": "icon-120.png", "idiom": "iphone", "scale": "2x", "size": "60x60"},
        {"filename": "icon-180.png", "idiom": "iphone", "scale": "3x", "size": "60x60"},
        {
            "filename": "icon-1024.png",
            "idiom": "ios-marketing",
            "scale": "1x",
            "size": "1024x1024",
        },
    ],
    "info": {"author": "xcode", "version": 1},
}
with open(os.path.join(ICONSET, "Contents.json"), "w") as f:
    json.dump(contents, f, indent=2)

colors = {
    "colors": [
        {
            "idiom": "universal",
            "color": {
                "color-space": "srgb",
                "components": {
                    "red": "0.000",
                    "green": "0.000",
                    "blue": "0.000",
                    "alpha": "1.000",
                },
            },
        }
    ],
    "info": {"author": "xcode", "version": 1},
}
with open(os.path.join(COLORSET, "Contents.json"), "w") as f:
    json.dump(colors, f, indent=2)

with open(os.path.join(RES, "Assets.xcassets", "Contents.json"), "w") as f:
    json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)

font_src = os.path.join(APP, "RevolutUIKitAtom.bundle")
for name in [
    "AeonikProRevolut-Black.otf",
    "AeonikProRevolut-Medium.otf",
    "Inter-Regular.otf",
    "Inter-Medium.otf",
    "Inter-Bold.otf",
    "Inter-ExtraBold.otf",
]:
    shutil.copyfile(os.path.join(font_src, name), os.path.join(FONTS, name))
    print("font", name)

print("done")
