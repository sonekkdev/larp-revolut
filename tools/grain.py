import os, json, random
from PIL import Image

RES = r"C:\Users\Shadow\Documents\Default Project\larp-revolut\app\Resources\Assets.xcassets"
SET = os.path.join(RES, "HeroGrain.imageset")
os.makedirs(SET, exist_ok=True)

random.seed(7)
size = 160
img = Image.new("RGBA", (size, size))
px = []
for _ in range(size * size):
    v = max(0, min(255, int(random.gauss(128, 46))))
    a = random.randint(4, 18)
    px.append((v, v, v, a))
img.putdata(px)
img.save(os.path.join(SET, "grain.png"), "PNG")

contents = {
    "images": [{"filename": "grain.png", "idiom": "universal", "scale": "1x"}],
    "info": {"author": "xcode", "version": 1},
}
with open(os.path.join(SET, "Contents.json"), "w") as f:
    json.dump(contents, f, indent=2)

print("grain", os.path.getsize(os.path.join(SET, "grain.png")))
