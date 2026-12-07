import os, json, shutil

ROOT = r"C:\Users\Shadow\Documents\Default Project\larp-revolut"
RES = os.path.join(ROOT, "app", "Resources", "Assets.xcassets")


def imageset(name, entries, properties=None):
    folder = os.path.join(RES, name + ".imageset")
    os.makedirs(folder, exist_ok=True)
    for filename, src in entries:
        shutil.copyfile(src, os.path.join(folder, filename))
    contents = {
        "images": [
            {"filename": filename, "idiom": "universal", "scale": "1x"}
            for filename, _ in entries
        ],
        "info": {"author": "xcode", "version": 1},
    }
    if properties:
        contents["properties"] = properties
    with open(os.path.join(folder, "Contents.json"), "w") as f:
        json.dump(contents, f, indent=2)
    print("added", name)


imageset(
    "RevolutWordmark",
    [
        (
            "wordmark.pdf",
            os.path.join(
                ROOT,
                "work",
                "assets",
                "main",
                "splash-logo-v2",
                "revolut_logo_white.pdf",
            ),
        )
    ],
    {"preserves-vector-representation": True, "template-rendering-intent": "original"},
)

imageset(
    "VisaWordmark",
    [("visa.png", os.path.join(ROOT, "reference", "visa_cropped.png"))],
    {"template-rendering-intent": "template"},
)

imageset(
    "Contactless",
    [
        (
            "contactless.svg",
            os.path.join(
                ROOT,
                "work",
                "assets",
                "uikit",
                "icn_16_contactless",
                "icn_16_contactless.svg",
            ),
        )
    ],
    {"preserves-vector-representation": True, "template-rendering-intent": "template"},
)

imageset(
    "FrozenLayer",
    [
        (
            "frozen.png",
            os.path.join(
                ROOT, "work", "assets", "uikit", "frozen_layer", "frozen_layer.png"
            ),
        )
    ],
)

print("done")
