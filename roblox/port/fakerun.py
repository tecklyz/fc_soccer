"""Puts the whole Roblox project and the stand-in into one file, so the luau command can run it."""
import json, pathlib, sys
R = pathlib.Path(__file__).parent.parent
api, test, target = map(pathlib.Path, sys.argv[1:4])
lib = (R / "port/fakeroblox.luau").read_text().replace("API_TABLE", "(function()\n" + api.read_text() + "\nend)()", 1)
p = ["do\n" + lib + "\nend"]
def add(path, name):
    if path.is_dir():
        for f in sorted(path.iterdir()):
            add(f, name + "/" + f.name.split(".")[0])
    elif path.suffix == ".luau":
        kind = path.name.split(".")[1]
        p.append(f"local o = FAKE.module({json.dumps(name)}, function(script, req) local require = req or require\n{path.read_text()}\nend)" if kind == "luau" else
                 f"local before = FAKE.{kind}\nFAKE.{kind} = {{ FAKE.module({json.dumps(name)}), function(script)\nlocal require = FAKE.{kind}Require or require\nif before then before[2](before[1]) end\n{path.read_text()}\nend }}")
        p[-1] = "do " + p[-1] + " end"
def walk(node, name):
    if "$path" in node: add(R / node["$path"], name)
    for k, v in node.items():
        if k[0] != "$": walk(v, (name + "/" if name else "") + k)
walk(json.loads((R / "fc.project.json").read_text())["tree"], "")
p.append(test.read_text())
target.write_text("\n".join(p))
