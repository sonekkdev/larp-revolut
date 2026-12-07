import pymupdf, os
from PIL import Image

ROOT = r"C:\Users\Shadow\Documents\Default Project\larp-revolut"
src = os.path.join(
    ROOT, "work", "assets", "uikit", "icn_24_logo_visa", "icn_24_logo_visa.pdf"
)
out = os.path.join(ROOT, "reference", "visa_big.png")

doc = pymupdf.open(src)
page = doc[0]
pix = page.get_pixmap(alpha=True, dpi=1200)
pix.save(out)

img = Image.open(out).convert("RGBA")
bbox = img.getbbox()
print("render", img.size, "bbox", bbox)
if bbox:
    img = img.crop(bbox)
img.save(os.path.join(ROOT, "reference", "visa_cropped.png"))
print("cropped", img.size, "ratio", round(img.size[0] / img.size[1], 2))
