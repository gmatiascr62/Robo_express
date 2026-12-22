#!/usr/bin/env python3
"""Sets each campaign mission's time_limit from tests/tools/measure_times output.

new = max(60, 1.4 x full run with loot goal, 2.5 x direct run, 0.65 x old), rounded up to 5 s,
never above the old limit nor 180 s (the design document allows 60-180 s).
Usage: python3 tools/design/set_time_limits.py measure.jsonl [--write]
"""
import json, math, re, sys, pathlib

rows = {}
for line in open(sys.argv[1]):
    r = json.loads(line)
    rows[r["id"]] = r
write = "--write" in sys.argv
for mid in sorted(rows):
    r = rows[mid]
    path = pathlib.Path("data/missions/%s.json" % mid)
    text = path.read_text()
    old = int(json.loads(text)["time_limit"])
    full = r["full"] if r["fails"] == 0 else 0.0
    new = max(60.0, 1.4 * full, 2.5 * r["main"], 0.65 * old)
    new = min(old, 180, int(math.ceil(new / 5.0) * 5))
    print("%s  %3d -> %3d   (directo %.0f s, con botín %.0f s)" % (mid, old, new, r["main"], full))
    if write:
        path.write_text(re.sub(r'"time_limit": \d+', '"time_limit": %d' % new, text, count=1))
