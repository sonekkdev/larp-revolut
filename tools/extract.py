import zipfile, os, sys

ipa = r"C:\Users\Shadow\Downloads\com.revolut.revolut_10.146_und3fined.ipa"
dest = r"C:\Users\Shadow\Documents\Default Project\larp-revolut\work"
os.makedirs(dest, exist_ok=True)
with zipfile.ZipFile(ipa) as z:
    names = z.namelist()
    print("entries:", len(names))
    print("top:", sorted({n.split("/")[0] for n in names}))
    print(
        "payload:",
        sorted(
            {
                n.split("/")[1]
                for n in names
                if n.startswith("Payload/") and n.count("/") > 1
            }
        ),
    )
    z.extractall(dest)
print("extracted ->", dest)
