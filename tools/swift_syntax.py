import glob, os
from tree_sitter import Language, Parser
import tree_sitter_swift as tss

lang = Language(tss.language())
parser = Parser(lang)

root = r"C:\Users\Shadow\Documents\Default Project\larp-revolut\app\Sources"
files = glob.glob(os.path.join(root, "**", "*.swift"), recursive=True)
problems = 0
for path in files:
    src = open(path, "rb").read()
    tree = parser.parse(src)

    def walk(node):
        if node.type == "ERROR" or node.is_missing:
            yield node
        for child in node.children:
            yield from walk(child)

    errs = list(walk(tree.root_node))
    if errs:
        problems += len(errs)
        print(f"\n{os.path.relpath(path, root)}: {len(errs)} issue(s)")
        for e in errs[:5]:
            line = e.start_point[0] + 1
            col = e.start_point[1] + 1
            snippet = src.split(b"\n")[line - 1][:160].decode("utf-8", "replace")
            print(f"  {line}:{col} {e.type} {e.is_missing} :: {snippet}")
    else:
        print(f"ok  {os.path.relpath(path, root)}")

print("\nfiles:", len(files), "problems:", problems)
