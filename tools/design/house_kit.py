"""House kit: builds Robo Express mission houses from a list of rooms.

A house is a row of top rooms, a 2-tile hallway, and a row of bottom rooms
that includes the 2-tile entry corridor ending at the exit mat (E):

    ######################
    # top rooms (doors on their bottom wall, optional side doors)
    ##..####..#####..#####
    # hallway (2 rows)
    ###..###..##..########
    # bottom rooms (doors on their top wall) | entry corridor
    ############EE########

Furniture only goes along walls (plus an optional centre table in large
rooms) and never in front of a door, so every room stays connected.
`check()` verifies that with a flood fill before anything is written.
The output is the same JSON the game reads (data/missions/*.json).
"""
import json
import math

FLOOR = {
    "bedroom": "~", "living": ".", "kitchen": ",", "bath": ";", "office": "~",
    "garage": ".", "laundry": ",", "gym": ".", "dining": ".", "gallery": "~",
    "playroom": "~", "entry": ".", "study": "~",
}


class Room:
    def __init__(self, name, kind, x0, y0, w, h, top):
        self.name, self.kind = name, kind
        self.x0, self.y0, self.w, self.h, self.top = x0, y0, w, h, top
        self.back = y0 if top else y0 + h - 1      # wall-side row far from the door
        self.inward = 1 if top else -1             # direction from back wall into the room
        self.door_cols = []
        self.side_door_rows = {}                   # x of wall column -> rows
        self.anchors = {}                          # name -> (x, y, facing)
        self.furniture = []

    def cells(self):
        return [(x, y) for y in range(self.y0, self.y0 + self.h) for x in range(self.x0, self.x0 + self.w)]

    def row(self, depth):
        """Row `depth` tiles in from the back wall."""
        return self.back + depth * self.inward

    def facing_back(self):
        return "up" if self.top else "down"


class House:
    def __init__(self, top, bottom, top_h=5, bottom_h=4, side_doors=(), arches=()):
        """top/bottom: lists of (name, kind, width[, door_offset]). bottom must contain kind "entry"."""
        self.W = 1 + sum(r[2] + 1 for r in top)
        assert self.W == 1 + sum(r[2] + 1 for r in bottom), "top and bottom widths differ"
        self.top_h, self.bottom_h = top_h, bottom_h
        H = top_h + bottom_h + 7
        self.H = H
        g = [["#"] * self.W for _ in range(H)]
        self.rooms = {}
        self.doors = []
        hall_y = top_h + 2
        self.hall_rows = (hall_y, hall_y + 1)
        for yy in self.hall_rows:
            for x in range(1, self.W - 1):
                g[yy][x] = "."
        x = 1
        for spec in top:
            name, kind, w = spec[:3]
            r = Room(name, kind, x, 1, w, top_h, True)
            for (cx, cy) in r.cells():
                g[cy][cx] = FLOOR[kind]
            off = spec[3] if len(spec) > 3 else (w - 2) // 2
            r.door_cols = [x + off, x + off + 1]
            for cx in r.door_cols:
                g[top_h + 1][cx] = "."
            if name not in arches:
                self.doors.append({"rect": [x + off, top_h + 1, 2, 1]})
            self.rooms[name] = r
            x += w + 1
        x = 1
        by = hall_y + 3
        for spec in bottom:
            name, kind, w = spec[:3]
            r = Room(name, kind, x, by, w, bottom_h, False)
            for (cx, cy) in r.cells():
                g[cy][cx] = FLOOR[kind]
            if kind == "entry":
                assert w == 2
                r.door_cols = [x, x + 1]
                for cx in r.door_cols:
                    g[hall_y + 2][cx] = "."
                    g[by + bottom_h][cx] = "E"
                self.entry = r
            else:
                off = spec[3] if len(spec) > 3 else (w - 2) // 2
                r.door_cols = [x + off, x + off + 1]
                for cx in r.door_cols:
                    g[hall_y + 2][cx] = "."
                self.doors.append({"rect": [x + off, hall_y + 2, 2, 1]})
            self.rooms[name] = r
            x += w + 1
        # Side doors between neighbouring top rooms: (left_room, right_room).
        for a, b in side_doors:
            ra, rb = self.rooms[a], self.rooms[b]
            wall_x = ra.x0 + ra.w
            assert wall_x + 1 == rb.x0
            rows = [2, 3]
            for yy in rows:
                g[yy][wall_x] = "."
            ra.side_door_rows[wall_x] = rows
            rb.side_door_rows[wall_x] = rows
            self.doors.append({"rect": [wall_x, 2, 1, 2]})
        self.grid = g
        self.furniture = []
        self.blocked = set()

    # ---------- furniture ----------
    def _forbidden(self, r):
        """Cells that must stay free: two tiles in front of each door and beside side doors."""
        f = set()
        for cx in r.door_cols:
            for d in (0, 1):
                f.add((cx, r.row(r.h - 1 - d)))
        for wx, rows in r.side_door_rows.items():
            for yy in rows:
                f.add((wx - 1, yy))
                f.add((wx + 1, yy))
        return f

    def place(self, r, kind, x, depth, w, d=1, hide=False, anchor=None):
        """Place a piece whose back edge is `depth` tiles from the back wall."""
        ys = sorted(r.row(depth + i) for i in range(d))
        rect = [x, ys[0], w, d]
        cells = [(cx, cy) for cy in range(ys[0], ys[0] + d) for cx in range(x, x + w)]
        room_cells = set(r.cells())
        if any(c not in room_cells or c in self.blocked or c in self._forbidden(r) for c in cells):
            return False
        piece = {"type": kind, "rect": rect}
        if hide:
            piece["hide"] = True
        self.furniture.append(piece)
        r.furniture.append(piece)
        self.blocked.update(cells)
        if anchor:
            # Standing spot in front of the piece, facing it.
            fx = x + w / 2.0
            front_row = r.row(depth + d)
            fy = front_row + (0.4 if r.top else 0.6)
            r.anchors[anchor] = (round(fx, 1), round(fy, 1), r.facing_back())
        return True

    def try_place(self, r, kind, w, d=1, depth=0, hide=False, anchor=None, prefer="left"):
        xs = list(range(r.x0, r.x0 + r.w - w + 1))
        if prefer == "right":
            xs.reverse()
        elif prefer == "center":
            mid = r.x0 + (r.w - w) / 2.0
            xs.sort(key=lambda v: abs(v - mid))
        for x in xs:
            if self.place(r, kind, x, depth, w, d, hide, anchor):
                return True
        return False

    def furnish(self):
        for r in self.rooms.values():
            FURNISH[r.kind](self, r)
        return self

    # ---------- points ----------
    def free(self, x, y):
        return self.grid[y][x] != "#" and (x, y) not in self.blocked

    def point(self, room, where):
        """A standing point: anchor name, 'center', 'door', or (dx, depth) offsets."""
        r = self.rooms[room] if isinstance(room, str) else room
        if isinstance(where, str):
            if where in r.anchors:
                return list(r.anchors[where][:2])
            if where == "center":
                return self._nearest_free(r, r.x0 + r.w / 2.0, r.y0 + r.h / 2.0)
            if where == "door":
                return [r.door_cols[0] + 1.0, r.row(r.h - 1) + 0.5]
            raise KeyError(f"{r.name} has no anchor {where}: {list(r.anchors)}")
        dx, depth = where
        x = r.x0 + dx if dx >= 0 else r.x0 + r.w + dx
        return self._nearest_free(r, x + 0.5, r.row(depth) + 0.5)

    def facing(self, room, where):
        r = self.rooms[room]
        if isinstance(where, str) and where in r.anchors:
            return r.anchors[where][2]
        return r.facing_back()

    def _nearest_free(self, r, fx, fy):
        best = None
        for (cx, cy) in r.cells():
            if not self.free(cx, cy):
                continue
            dist = (cx + 0.5 - fx) ** 2 + (cy + 0.5 - fy) ** 2
            if best is None or dist < best[0]:
                best = (dist, cx, cy)
        return [best[1] + 0.5, best[2] + 0.5]

    def hall(self, x, row=0):
        return [x + 0.5, self.hall_rows[row] + 0.6]

    def start(self):
        e = self.entry
        return [e.x0 + 1.0, e.y0 + 1.0]

    def camera(self, room, corner, sweep=60, speed=25, rng=380, fov=45):
        r = self.rooms[room]
        left = corner[1] == "l"
        upper = corner[0] == "t"
        x = r.x0 + 0.4 if left else r.x0 + r.w - 0.4
        y = r.y0 + 0.4 if upper else r.y0 + r.h - 0.4
        if not self.free(int(x), int(y)):
            # Corner taken by furniture: use the nearest free tile, still close to the wall.
            fx, fy = self._nearest_free(r, x, y)
            x = int(fx) + (0.4 if left else 0.6)
            y = int(fy) + (0.4 if upper else 0.6)
        cx, cy = r.x0 + r.w / 2.0, r.y0 + r.h / 2.0
        ang = round(math.degrees(math.atan2(cy - y, cx - x)))
        return {"at": [round(x, 1), round(y, 1)], "facing": ang, "sweep": sweep, "speed": speed, "range": rng, "fov": fov}

    def hall_camera(self, side, sweep=40, speed=25, rng=420, fov=45):
        y = self.hall_rows[0] + 0.5
        if side == "left":
            return {"at": [1.5, y], "facing": 0, "sweep": sweep, "speed": speed, "range": rng, "fov": fov}
        return {"at": [self.W - 1.5, y], "facing": 180, "sweep": sweep, "speed": speed, "range": rng, "fov": fov}

    def layout(self):
        return ["".join(row) for row in self.grid]

    # ---------- validation ----------
    def check(self, points):
        """Flood fill from the start: every point must be reachable; hides >= 2."""
        start = tuple(int(v) for v in self.start())
        seen, todo = {start}, [start]
        while todo:
            x, y = todo.pop()
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if 0 <= ny < self.H and 0 <= nx < self.W and (nx, ny) not in seen and self.free(nx, ny):
                    seen.add((nx, ny))
                    todo.append((nx, ny))
        problems = []
        for label, p in points:
            c = (int(p[0]), int(p[1]))
            if c not in seen:
                problems.append(f"unreachable {label} {p}")
        for r in self.rooms.values():
            for c in r.cells():
                if self.free(*c) and c not in seen:
                    problems.append(f"room {r.name} has a cut-off tile {c}")
                    break
        hides = sum(1 for f in self.furniture if f.get("hide"))
        if hides < 2:
            problems.append("fewer than two hiding spots")
        return problems


# ---------- room templates ----------
def _bedroom(h, r):
    h.try_place(r, "bed", 2, 3 if r.h >= 4 else 2, hide=True, anchor="bed")
    h.try_place(r, "nightstand", 1, anchor="nightstand")
    h.try_place(r, "wardrobe", 2, hide=True, prefer="right", anchor="wardrobe")
    if r.w >= 8:
        h.try_place(r, "dresser", 2, prefer="center", anchor="dresser")


def _living(h, r):
    h.try_place(r, "tv_stand", 3, prefer="center", anchor="tv")
    if not h.try_place(r, "sofa", 4, depth=3, prefer="center", anchor="sofa"):
        h.try_place(r, "sofa", 3, depth=3, prefer="center", anchor="sofa")
    h.try_place(r, "plant", 1, anchor="plant")
    h.try_place(r, "plant", 1, prefer="right")
    if r.w >= 10:
        h.try_place(r, "wardrobe", 2, prefer="right", hide=True, anchor="wardrobe")


def _kitchen(h, r):
    h.try_place(r, "counter", max(3, r.w - 3), anchor="counter")
    h.try_place(r, "fridge", 1, 2, prefer="right", anchor="fridge")
    if r.w >= 6 and r.h >= 4:
        h.try_place(r, "table", 2, depth=2, prefer="center", anchor="table")


def _bath(h, r):
    h.try_place(r, "toilet", 1, prefer="right", anchor="toilet")
    h.try_place(r, "bathtub", 2, anchor="bathtub")


def _office(h, r):
    h.try_place(r, "table", 3, prefer="center", anchor="desk")
    h.try_place(r, "wardrobe", 2, hide=True, prefer="right", anchor="wardrobe")
    h.try_place(r, "plant", 1)


def _garage(h, r):
    h.try_place(r, "table", 3, anchor="bench")
    h.try_place(r, "wardrobe", 2, hide=True, prefer="right", anchor="shelf")
    h.try_place(r, "shoe_rack", 1, 2, prefer="center")


def _laundry(h, r):
    h.try_place(r, "counter", 3, anchor="washer")
    h.try_place(r, "wardrobe", 2, hide=True, prefer="right", anchor="wardrobe")


def _gym(h, r):
    h.try_place(r, "table", 2, anchor="bench")
    h.try_place(r, "shoe_rack", 1, 2, prefer="right")
    h.try_place(r, "plant", 1, prefer="center")


def _dining(h, r):
    h.try_place(r, "dresser", 3, prefer="right", anchor="cabinet")
    h.try_place(r, "table", min(4, r.w - 4), depth=2 if r.h >= 4 else 1, prefer="center", anchor="table")
    h.try_place(r, "plant", 1)


def _gallery(h, r):
    h.try_place(r, "dresser", 3, prefer="center", anchor="vitrine")
    h.try_place(r, "table", 2, depth=2 if r.h >= 4 else 1, prefer="left", anchor="pedestal")
    h.try_place(r, "wardrobe", 2, hide=True, prefer="right", anchor="wardrobe")
    h.try_place(r, "plant", 1)


def _playroom(h, r):
    h.try_place(r, "sofa", 3, anchor="sofa")
    h.try_place(r, "wardrobe", 2, hide=True, prefer="right", anchor="toybox")


def _entry(h, r):
    pass


FURNISH = {
    "bedroom": _bedroom, "living": _living, "kitchen": _kitchen, "bath": _bath, "office": _office,
    "study": _office, "garage": _garage, "laundry": _laundry, "gym": _gym, "dining": _dining,
    "gallery": _gallery, "playroom": _playroom, "entry": _entry,
}


def best_loot(items_db, item_ids, slots=10):
    best = [0] * (slots + 1)
    for iid in item_ids:
        it = items_db[iid]
        for cap in range(slots, it["slots"] - 1, -1):
            best[cap] = max(best[cap], best[cap - it["slots"]] + it["value"])
    return best[slots]


def write(path, mission):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(mission, f, ensure_ascii=False, indent="\t")
        f.write("\n")
