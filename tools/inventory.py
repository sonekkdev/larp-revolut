import os, glob, plistlib, json

APP = r"C:\Users\Shadow\Documents\Default Project\larp-revolut\work\Payload\Revolut.app"

# fonts
print("=== fonts ===")
for root, dirs, files in os.walk(APP):
    for f in files:
        if f.lower().endswith((".ttf", ".otf", ".ttc")):
            p = os.path.join(root, f)
            print(f, os.path.getsize(p))
    if root.count(os.sep) - APP.count(os.sep) > 2:
        dirs[:] = []

print("\n=== UIApplicationSceneManifest / launch / misc keys ===")
with open(os.path.join(APP, "Info.plist"), "rb") as f:
    info = plistlib.load(f)
for k in sorted(info):
    if k.startswith("UI") or k.startswith("NS"):
        v = info[k]
        s = json.dumps(v, default=str)
        print(f"{k}: {s[:400]}")

print("\n=== security.plist ===")
with open(os.path.join(APP, "security.plist"), "rb") as f:
    print(f.read().decode("utf-8", "replace")[:2000])

print("\n=== GoogleService-Info domain ===")
with open(os.path.join(APP, "GoogleService-Info.plist"), "rb") as f:
    g = plistlib.load(f)
print(
    {k: g[k] for k in ("API_KEY", "PROJECT_ID", "BUNDLE_ID", "GCM_SENDER_ID") if k in g}
)

# look for fonts referenced in Info.plist UIAppFonts
print("\nUIAppFonts:", info.get("UIAppFonts"))
