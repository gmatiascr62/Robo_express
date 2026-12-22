import json, sys
for mid in sys.argv[2:]:
    m = json.load(open(f"{sys.argv[1]}/{mid}.json"))
    g = [list(r) for r in m["layout"]]
    H, W = len(g), len(g[0])
    furn = {}
    for f in m["furniture"]:
        x, y, w, h = f["rect"]
        for yy in range(y, y+h):
            for xx in range(x, x+w):
                if g[yy][xx] == '#': print(mid, "FURN ON WALL", f)
                if (xx,yy) in furn: print(mid, "FURN OVERLAP", f)
                furn[(xx,yy)] = f
                g[yy][xx] = f["type"][0].upper() if not f.get("hide") else 'H'
    probs = []
    for d in m["doors"]:
        x, y, w, h = d["rect"]
        cells = [(xx,yy) for yy in range(y,y+h) for xx in range(x,x+w)]
        for (xx,yy) in cells:
            if m["layout"][yy][xx] == '#': probs.append(("DOOR ON WALL", d))
            g[yy][xx] = '+'
        horiz = w >= h and h == 1
        for (xx,yy) in cells:
            for (ax,ay) in ([(xx,yy-1),(xx,yy+1)] if horiz else [(xx-1,yy),(xx+1,yy)]):
                if (ax,ay) in furn: probs.append(("DOOR BLOCKED", d, (ax,ay), furn[(ax,ay)]["type"]))
    def mark(pt, ch, what):
        x, y = int(pt[0]), int(pt[1])
        if m["layout"][y][x] == '#' or (x,y) in furn: probs.append(("POINT BLOCKED", what, pt))
        g[y][x] = ch
    for it in m["items"]:
        for s in it["spots"]: mark(s, '*', it["id"])
    for o in m["owners"]:
        for st in o["routine"]: mark(st["at"], 'O', o["id"])
    for d in m.get("dogs", []):
        for st in d["routine"]: mark(st["at"], 'd', d["name"])
    for c in m.get("cameras", []): mark(c["at"], 'C', "camera")
    mark(m["player_start"], 'P', "start")
    print(f"== {mid} {W}x{H}")
    for r in g: print(''.join(r))
    for p in probs: print("  !!", p)
