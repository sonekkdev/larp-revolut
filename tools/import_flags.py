import os, json, shutil

ROOT = r"C:\Users\Shadow\Documents\Default Project\larp-revolut"
SRC = os.path.join(ROOT, "work", "assets", "uikit")
RES = os.path.join(ROOT, "app", "Resources", "Assets.xcassets")

for code, name in [
    ("pl", "FlagPL"),
    ("eu", "FlagEU"),
    ("us", "FlagUS"),
    ("gb", "FlagGB"),
]:
    folder = os.path.join(RES, name + ".imageset")
    os.makedirs(folder, exist_ok=True)
    entries = []
    for scale in ("2x", "3x"):
        src = os.path.join(SRC, f"flag_{code}", f"flag_{code}@{scale}.png")
        dst = os.path.join(folder, f"flag_{code}@{scale}.png")
        shutil.copyfile(src, dst)
        entries.append(
            {
                "filename": f"flag_{code}@{scale}.png",
                "idiom": "universal",
                "scale": scale,
            }
        )
    with open(os.path.join(folder, "Contents.json"), "w") as f:
        json.dump(
            {"images": entries, "info": {"author": "xcode", "version": 1}}, f, indent=2
        )
    print("added", name)
