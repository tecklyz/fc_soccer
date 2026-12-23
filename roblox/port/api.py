"""Turns Roblox's public API list into a small Luau table: class -> properties, methods, events; and all enums."""
import json, sys
d = json.load(open(sys.argv[1]))
C = {c["Name"]: c for c in d["Classes"]}
out = ["return { classes = {"]
for n, c in C.items():
    kinds = {}
    k = c
    while k:
        for m in k["Members"]:
            t = m["MemberType"]
            v = {"Property": "p", "Function": "f", "Event": "e", "Callback": "c"}[t]
            if t == "Property":
                if "ReadOnly" in m.get("Tags", []) : v = "r"
                sec = m["Security"]; w = sec["Write"] if isinstance(sec, dict) else sec
                if w not in ("None",): v = "r"
                v += ":" + m["ValueType"]["Category"] + ":" + m["ValueType"]["Name"]
            elif (m["Security"] if isinstance(m["Security"], str) else "None") != "None": continue
            kinds.setdefault(m["Name"].replace('"', ''), v)
        k = C.get(k["Superclass"])
    creatable = "NotCreatable" not in c.get("Tags", [])
    out.append(f'["{n}"] = {{ {"true" if creatable else "false"}, {{ ' + ", ".join(f'["{a}"]="{b}"' for a, b in kinds.items()) + " } },")
out.append("}, enums = {")
for e in d["Enums"]:
    out.append(f'["{e["Name"]}"] = {{ ' + ", ".join(f'["{i["Name"]}"]={i["Value"]}' for i in e["Items"]) + " },")
out.append("} }")
open(sys.argv[2], "w").write("\n".join(out))
