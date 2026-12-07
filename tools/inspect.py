import plistlib, os, struct, json, glob

APP = r"C:\Users\Shadow\Documents\Default Project\larp-revolut\work\Payload\Revolut.app"


def load_plist(p):
    with open(p, "rb") as f:
        return plistlib.load(f)


info = load_plist(os.path.join(APP, "Info.plist"))
keep = [
    "CFBundleIdentifier",
    "CFBundleName",
    "CFBundleDisplayName",
    "CFBundleExecutable",
    "CFBundleShortVersionString",
    "CFBundleVersion",
    "MinimumOSVersion",
    "LSApplicationCategoryType",
    "NSAppTransportSecurity",
    "UILaunchStoryboardName",
    "CFBundleURLTypes",
    "UIBackgroundModes",
    "NSFaceIDUsageDescription",
    "UIRequiredDeviceCapabilities",
]
print("=== Info.plist ===")
for k in keep:
    if k in info:
        v = info[k]
        if k == "CFBundleURLTypes":
            v = [{kk: vv for kk, vv in d.items()} for d in v]
        print(f"{k}: {json.dumps(v, default=str)[:800]}")
print("\nall keys:", len(info))

print("\n=== structure (top 2 levels) ===")
for e in sorted(os.listdir(APP)):
    p = os.path.join(APP, e)
    print(
        ("D" if os.path.isdir(p) else "F"),
        e,
        os.path.getsize(p) if os.path.isfile(p) else "",
    )

fw = os.path.join(APP, "Frameworks")
if os.path.isdir(fw):
    print("\n=== Frameworks ===")
    for e in sorted(os.listdir(fw)):
        print(" ", e)


def macho_info(path):
    with open(path, "rb") as f:
        data = f.read(4096)
        if len(data) < 32:
            return None
        magic = struct.unpack(">I", data[:4])[0]
        res = {"magic": hex(magic)}
        if magic in (0xCAFEBABE, 0xBEBAFECA):
            res["fat"] = True
            n = struct.unpack(">I", data[4:8])[0]
            res["archs"] = n
        elif magic in (0xFEEDFACF, 0xCFFAEDFE, 0xFEEDFACE, 0xCEFAEDFE):
            res["fat"] = False
        return res


exe = os.path.join(APP, info.get("CFBundleExecutable", "Revolut"))
print("\n=== main binary ===", exe, os.path.getsize(exe))
print(macho_info(exe))


# parse fat archs + encryption info
def parse_all(path):
    with open(path, "rb") as f:
        d = f.read()
    magic = struct.unpack(">I", d[:4])[0]
    out = []

    def slice_info(off):
        m = struct.unpack("<I", d[off : off + 4])[0]
        is64 = m == 0xFEEDFACF
        if not is64:
            return {"macho": "32bit"}
        ncmds, sizeofcmds = struct.unpack("<II", d[off + 16 : off + 24])
        p = off + 32
        info = {
            "is64": True,
            "cryptid": None,
            "cputype": struct.unpack("<i", d[off + 4 : off + 8])[0],
            "ncmds": ncmds,
        }
        for _ in range(ncmds):
            cmd, cmdsize = struct.unpack("<II", d[p : p + 8])
            if cmd == 0x2C:  # LC_ENCRYPTION_INFO_64
                cryptoff, cryptsize, cryptid, pad = struct.unpack(
                    "<IIII", d[p + 8 : p + 24]
                )
                info["cryptid"] = cryptid
                info["cryptoff"] = cryptoff
                info["cryptsize"] = cryptsize
            p += cmdsize
        return info

    if magic in (0xCAFEBABE, 0xBEBAFECA):
        n = struct.unpack(">I", d[4:8])[0]
        for i in range(n):
            base = 8 + i * 20
            cputype, cpusub, offset, size, align = struct.unpack(
                ">iiIII", d[base : base + 20]
            )
            si = slice_info(offset)
            si["offset"] = offset
            si["size"] = size
            si["cputype_fat"] = cputype
            out.append(si)
    else:
        out.append(slice_info(0))
    return out


print("\n=== encryption ===")
for s in parse_all(exe):
    print(s)

print("\n=== dylibs (LC_LOAD_DYLIB) ===")


def dylibs(path, limit=80):
    with open(path, "rb") as f:
        d = f.read()
    magic = struct.unpack(">I", d[:4])[0]
    offs = []
    if magic in (0xCAFEBABE, 0xBEBAFECA):
        n = struct.unpack(">I", d[4:8])[0]
        for i in range(n):
            offs.append(struct.unpack(">I", d[8 + i * 20 + 8 : 8 + i * 20 + 12])[0])
    else:
        offs = [0]
    names = []
    for off in offs:
        if struct.unpack("<I", d[off : off + 4])[0] != 0xFEEDFACF:
            continue
        ncmds = struct.unpack("<I", d[off + 16 : off + 20])[0]
        p = off + 32
        for _ in range(ncmds):
            cmd, cmdsize = struct.unpack("<II", d[p : p + 8])
            if cmd in (0xC, 0x8000001F, 0x18, 0x1F):
                nameoff = struct.unpack("<I", d[p + 8 : p + 12])[0]
                end = d.index(b"\0", p + nameoff)
                names.append(d[p + nameoff : end].decode("utf-8", "replace"))
            p += cmdsize
    return sorted(set(names))


dl = dylibs(exe)
print(len(dl), "unique")
for n in dl:
    if any(
        k in n.lower()
        for k in [
            "revolut",
            "network",
            "alamofire",
            "grpc",
            "protobuf",
            "security",
            "crypto",
            "sqlite",
            "hermes",
            "react",
            "flutter",
            "firebase",
            "sentry",
            "adjust",
            "braze",
        ]
    ):
        print(" *", n)
