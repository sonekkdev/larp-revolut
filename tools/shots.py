import urllib.request, os

bases = [
    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/02/f8/86/02f88684-6d14-e73d-8e6a-b00becc04454/Screen_1_1206x2622.jpg",
    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/ce/25/30/ce253053-1b5f-26e4-6cdc-32fcaa0e9303/Screen_2_1206x2622.jpg",
    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/ab/aa/1e/abaa1ed9-827a-c56f-0b01-b23e457971b6/Screen_3_1206x2622.jpg",
    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/44/d3/30/44d3309e-4835-3f37-5cf7-85221d6c9064/Screen_4_1206x2622.jpg",
    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/27/56/ce/2756ce2d-a9c1-9e88-0cf4-cb485745b3f0/Screen_5_1206x2622.jpg",
    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource221/v4/05/8a/8c/058a8c43-b7d6-7afd-4cf9-9fe54d1974ca/Screen_6_1206x2622.jpg",
    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/e5/a3/91/e5a39125-d8a2-7250-d7fd-82efb76e9275/Screen_7_1206x2622.jpg",
    "https://is1-ssl.mzstatic.com/image/thumb/PurpleSource211/v4/2a/9f/89/2a9f899f-84f3-daf6-f6fd-b2f13c8a916a/Screen_8_1206x2622.jpg",
]
out = r"C:\Users\Shadow\Documents\Default Project\larp-revolut\reference"
os.makedirs(out, exist_ok=True)
for i, base in enumerate(bases, 1):
    dest = os.path.join(out, f"shot{i}.jpg")
    req = urllib.request.Request(
        base + "/1206x2622bb.jpg", headers={"User-Agent": "Mozilla/5.0"}
    )
    with urllib.request.urlopen(req, timeout=60) as r, open(dest, "wb") as f:
        f.write(r.read())
    print(dest, os.path.getsize(dest))
