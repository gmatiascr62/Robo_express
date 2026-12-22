"""Shared helpers to describe missions with the house kit (see residencial.py)."""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from house_kit import House, best_loot, write  # noqa: E402,F401

ITEMS = json.load(open(os.path.join(os.path.dirname(__file__), "../../data/items.json")))["items"]


def bottom_fill(top, bottom):
    """Give the last bottom room whatever width is left."""
    total = sum(r[2] + 1 for r in top)
    used = sum(r[2] + 1 for r in bottom[:-1])
    last = list(bottom[-1])
    last[2] = total - used - 1
    assert last[2] >= 4, f"last bottom room too narrow: {last}"
    return bottom[:-1] + [tuple(last)]


def build_mission(hood, id_offset, num, title, desc, time, hints, house, items, owners, objectives, dogs=(), cameras=(), events=None):
    h = house
    points = []
    out_items = []
    for iid, places in items:
        spots = [h.point(room, where) for room, where in places]
        points += [(iid, s) for s in spots]
        out_items.append({"id": iid, "spots": spots})
    out_owners = []
    for oid, steps in owners:
        routine = []
        for action, room, where, dur in steps:
            if room == "hall":
                at, facing = h.hall(where[0], where[1]), "down"
            else:
                at, facing = h.point(room, where), h.facing(room, where)
            points.append((f"{oid}:{action}", at))
            routine.append({"action": action, "at": at, "facing": facing, "duration": dur})
        out_owners.append({"id": oid, "routine": routine})
    out_dogs = []
    for kind, name, steps in dogs:
        routine = []
        for room, where, facing, dur in steps:
            at = h.hall(where[0], where[1]) if room == "hall" else h.point(room, where)
            points.append((name, at))
            routine.append({"at": at, "facing": facing, "duration": dur})
        out_dogs.append({"type": kind, "name": name, "routine": routine})
    start = h.start()
    points.append(("start", start))
    problems = h.check(points)
    main = objectives["main"]["item"]
    for o in objectives["secondary"]:
        if o["type"] == "loot_value":
            best = best_loot(ITEMS, [i for i, _ in items])
            if best < o["value"] or ITEMS[main]["value"] >= o["value"]:
                problems.append(f"loot target {o['value']} (best {best}, main {ITEMS[main]['value']})")
    if not any(i == main for i, _ in items):
        problems.append("main item missing")
    m = {
        "id": "m%02d" % (id_offset + num), "neighborhood": hood, "number": num,
        "title": title, "description": desc, "time_limit": time, "hints": hints,
        "layout": h.layout(), "player_start": start, "furniture": h.furniture, "doors": h.doors,
        "items": out_items, "owners": out_owners,
    }
    if out_dogs:
        m["dogs"] = out_dogs
    if cameras:
        m["cameras"] = list(cameras)
        m["alarm_lights"] = [h.hall(2, 0), h.hall(h.W - 4, 0)]
    m["events"] = events or {"count": [0, 0], "pool": []}
    m["objectives"] = objectives
    return m, problems


def ev(h, count, pool, living="living", bedroom="bed1"):
    pts = {"phone": h.point(living, "center"), "visitor": h.hall(h.entry.x0, 1)}
    if bedroom in h.rooms:
        pts["alarm_clock"] = h.point(bedroom, "center")
    return {"count": [count, count], "pool": pool, "points": pts}


EV_ALL = ["phone", "visitor", "alarm_clock", "power_cut", "owner_relocate"]
LOOT = lambda v: {"type": "loot_value", "value": v}  # noqa: E731
ND = {"type": "not_discovered"}


def finish(missions, out):
    """Print each mission; write them all only if none has a problem."""
    failed = False
    for m, problems in missions:
        print(f"== {m['id']} {m['title']}  {len(m['layout'][0])}x{len(m['layout'])}")
        for p in problems:
            failed = True
            print("   !!", p)
    if failed:
        sys.exit(1)
    for m, _ in missions:
        write(os.path.join(out, m["id"] + ".json"), m)
    print("ok:", len(missions), "misiones")
