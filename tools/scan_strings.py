import re, glob, os

os.chdir(r"C:\Users\Shadow\Documents\Default Project\larp-revolut\app\Sources")
pat = re.compile(r'"([^"\\]*(?:\\.[^"\\]*)*)"')
skip_prefix = (
    "arrow",
    "person",
    "lock",
    "bell",
    "house",
    "chart",
    "creditcard",
    "question",
    "chevron",
    "snowflake",
    "wallet",
    "gearshape",
    "cart",
    "play",
    "car",
    "cup",
    "bag",
    "fork",
    "shippingbox",
    "music",
    "tram",
    "building",
    "paperplane",
    "simcard",
    "ticket",
    "bed",
    "airplane",
    "sparkles",
    "percent",
    "gift",
    "slider",
    "eye",
    "xmark",
    "plus",
    "minus",
    "checkmark",
    "info",
    "ellipsis",
    "Aeonik",
    "Inter",
    "com.",
    "d MMM",
    "$(",
    "AppIcon",
    "LaunchBackground",
    "PkgInfo",
)

seen = {}
for f in glob.glob("**/*.swift", recursive=True):
    s = open(f, encoding="utf-8").read()
    for m in pat.finditer(s):
        v = m.group(1)
        if not re.search("[A-Za-z]", v):
            continue
        if v.startswith(skip_prefix):
            continue
        if v.startswith("/") or v.startswith("http") or v.startswith("%"):
            continue
        if v in seen:
            continue
        seen[v] = f

for v, f in sorted(seen.items()):
    print(f"{f}: {v!r}")
