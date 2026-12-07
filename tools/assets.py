import os
from PIL import Image

APP = r"C:\Users\Shadow\Documents\Default Project\larp-revolut\work\Payload\Revolut.app"
OUT = r"C:\Users\Shadow\Documents\Default Project\larp-revolut\assets"

print("=== font files ===")
fonts = []
for root, dirs, files in os.walk(APP):
    for f in files:
        if f.lower().endswith((".ttf", ".otf")):
            p = os.path.join(root, f)
            fonts.append((f, p, os.path.getsize(p)))
for f, p, s in sorted(fonts):
    print(f"{f:45} {s:>9}  {os.path.relpath(p, APP)}")

print("\n=== icons ===")
os.makedirs(OUT, exist_ok=True)
for f in os.listdir(APP):
    if "AppIcon" in f and f.endswith(".png"):
        p = os.path.join(APP, f)
        try:
            im = Image.open(p)
            print(f, im.size, im.mode)
        except Exception as e:
            print(f, "ERR", e)

# copy brand fonts
want = [
    "AeonikProRevolut-Black.otf",
    "AeonikProRevolut-Medium.otf",
    "Inter-Regular.otf",
    "Inter-Medium.otf",
    "Inter-Bold.otf",
    "Inter-ExtraBold.otf",
]
fdest = os.path.join(OUT, "Fonts")
os.makedirs(fdest, exist_ok=True)
for f, p, s in fonts:
    if f in want:
        with open(p, "rb") as src, open(os.path.join(fdest, f), "wb") as dst:
            dst.write(src.read())
        print("copied", f)
