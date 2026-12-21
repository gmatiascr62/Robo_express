"""Barrio Residencial: missions 11-25 built with the house kit.

python3 tools/design/residencial.py data/missions
Prints the layout of each house and stops if any check fails.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from house_kit import House, best_loot, write  # noqa: E402

OUT = sys.argv[1] if len(sys.argv) > 1 else "data/missions"
ITEMS = json.load(open(os.path.join(os.path.dirname(__file__), "../../data/items.json")))["items"]


def bottom_fill(top, bottom):
    """Give the last bottom room whatever width is left."""
    total = sum(r[2] + 1 for r in top)
    used = sum(r[2] + 1 for r in bottom[:-1])
    last = list(bottom[-1])
    last[2] = total - used - 1
    assert last[2] >= 4, f"last bottom room too narrow: {last}"
    return bottom[:-1] + [tuple(last)]


def mission(num, title, desc, time, hints, house, items, owners, objectives, dogs=(), cameras=(), events=None):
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
        "id": "m%02d" % (10 + num), "neighborhood": "residencial", "number": num,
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
M = []

# ---------------------------------------------------------------- 11
top = [("bed1", "bedroom", 8), ("living", "living", 12), ("kitchen", "kitchen", 8)]
h = House(top, bottom_fill(top, [("garage", "garage", 12), ("entry", "entry", 2), ("bath", "bath", 5), ("office", "office", 0)])).furnish()
M.append(mission(1, "Bienvenido al Residencial",
    "Casas más grandes, dueños más atentos. Chela guarda un lingote de oro en la oficina y Copito, su perro, ladra desde el garaje.",
    130, ["En el Residencial las casas son más grandes: planificá el camino antes de entrar.",
          "Copito ladra si te ve: no pases por la puerta del garaje cuando mira.",
          "¡Tenés el lingote! Volvé a la entrada."], h,
    [("gold_bar", [("office", "desk"), ("office", (1, 2))]), ("vase", [("living", "plant"), ("living", (-2, 1))]),
     ("jewelry_box", [("bed1", "nightstand"), ("bed1", "dresser")]), ("perfume", [("bath", "bathtub")]),
     ("guitar", [("garage", "bench")]), ("phone", [("kitchen", "counter")])],
    [("chela", [("watch_tv", "living", "tv", [10, 14]), ("snack", "kitchen", "counter", [4, 6]),
                ("wait", "bed1", "dresser", [5, 7]), ("walk", "hall", (16, 1), [1, 2]), ("wait", "office", "desk", [5, 7])])],
    {"main": {"type": "steal_item", "item": "gold_bar"}, "secondary": [LOOT(2500), ND]},
    dogs=[("ladrador", "Copito", [("garage", (1, 1), "right", [2, 4]), ("garage", (-3, 2), "left", [2, 4])])]))

# ---------------------------------------------------------------- 12
top = [("bed1", "bedroom", 7), ("bath", "bath", 4), ("living", "living", 13), ("kitchen", "kitchen", 7)]
h = House(top, bottom_fill(top, [("office", "office", 9), ("entry", "entry", 2), ("garage", "garage", 10), ("bed2", "bedroom", 0)]),
          side_doors=[("living", "kitchen")]).furnish()
M.append(mission(2, "La mudanza",
    "¡Lucía y Javier se mudaron al Residencial! Entre cajas y visitas, la escultura nueva del living es tuya si nadie te ve.",
    130, ["Son dos y a veces viene una visita: mirá bien antes de cruzar el pasillo.",
          "La escultura ocupa 3 espacios y tarda en robarse.",
          "¡Tenés la escultura! Salí antes de que vuelvan."], h,
    [("sculpture", [("living", "sofa"), ("living", (1, 2))]), ("vase", [("bed2", "wardrobe"), ("bed2", (2, 1))]),
     ("jewelry_box", [("bed1", "nightstand")]), ("camera", [("office", "desk")]),
     ("guitar", [("garage", "bench")]), ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("lucia", [("watch_tv", "living", "tv", [10, 14]), ("snack", "kitchen", "counter", [4, 6]),
                ("wait", "bed1", "bed", [5, 7]), ("walk", "hall", (8, 1), [1, 2])]),
     ("javier", [("wait", "garage", "bench", [8, 12]), ("wait", "office", "desk", [6, 9]),
                 ("wait", "bed2", "dresser", [4, 6]), ("walk", "hall", (28, 1), [1, 2])])],
    {"main": {"type": "steal_item", "item": "sculpture"}, "secondary": [LOOT(3000), {"type": "hide_undetected"}]},
    events=ev(h, 1, ["visitor", "phone"])))

# ---------------------------------------------------------------- 13
top = [("bed1", "bedroom", 9), ("dining", "dining", 12), ("kitchen", "kitchen", 8)]
h = House(top, bottom_fill(top, [("bath", "bath", 5), ("laundry", "laundry", 7), ("entry", "entry", 2), ("living", "living", 0)]),
          side_doors=[("dining", "kitchen")]).furnish()
M.append(mission(3, "Noche de póker",
    "Tano, Chela y Mauro juegan al póker en el comedor. Mientras discuten quién hace trampa, el diamante del dormitorio espera.",
    140, ["Tres jugadores: casi siempre están en la mesa, pero se levantan a buscar comida.",
          "Desde el comedor ven el pasillo de arriba: pasá cuando estén distraídos.",
          "¡Tenés el diamante! Que no te vean salir."], h,
    [("diamond", [("bed1", "wardrobe"), ("bed1", "nightstand")]), ("jewelry_box", [("bed1", "dresser")]),
     ("vase", [("dining", "cabinet")]), ("console", [("living", "tv")]), ("perfume", [("bath", "bathtub")]),
     ("piggy_bank", [("laundry", "washer")]), ("phone", [("kitchen", "counter")])],
    [("tano", [("wait", "dining", "table", [14, 18]), ("snack", "kitchen", "counter", [4, 6]), ("wait", "bath", "toilet", [3, 4])]),
     ("chela", [("wait", "dining", (2, 3), [12, 16]), ("watch_tv", "living", "tv", [6, 8]), ("walk", "hall", (6, 1), [1, 2])]),
     ("mauro", [("wait", "dining", (-2, 3), [16, 20]), ("snack", "kitchen", "fridge", [3, 5]), ("walk", "hall", (24, 0), [1, 2])])],
    {"main": {"type": "steal_item", "item": "diamond"}, "secondary": [LOOT(3200), ND]}))

# ---------------------------------------------------------------- 14
top = [("kitchen", "kitchen", 8), ("living", "living", 12), ("bed1", "bedroom", 9)]
h = House(top, bottom_fill(top, [("garage", "garage", 10), ("bath", "bath", 4), ("entry", "entry", 2), ("study", "study", 0)]),
          side_doors=[("kitchen", "living")]).furnish()
M.append(mission(4, "Dos perros, un problema",
    "Carlos se mudó con Siesta, que duerme en el pasillo, y Bocha, que ladra por todo. Robá el jarrón del estudio sin que ninguno abra la boca.",
    130, ["Siesta duerme en el pasillo: pasá caminando despacio.",
          "Bocha camina por el living y ladra si te ve.",
          "¡Tenés el jarrón! Volvé despacito."], h,
    [("vase", [("study", "desk"), ("study", (1, 1))]), ("gold_bar", [("bed1", "nightstand")]),
     ("tv", [("living", "tv")]), ("guitar", [("garage", "bench")]), ("jewelry_box", [("bed1", "wardrobe")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("carlos", [("watch_tv", "living", "tv", [10, 14]), ("wait", "study", "desk", [5, 7]),
                 ("snack", "kitchen", "counter", [4, 6]), ("wait", "bed1", "bed", [5, 7])])],
    {"main": {"type": "steal_item", "item": "vase"}, "secondary": [{"type": "dog_silent"}, LOOT(2800)]},
    dogs=[("dormilon", "Siesta", [("hall", (20, 0), "left", [1, 1])]),
          ("ladrador", "Bocha", [("living", (1, 2), "right", [2, 4]), ("living", (-2, 2), "left", [2, 4])])]))

# ---------------------------------------------------------------- 15
top = [("gallery", "gallery", 10), ("living", "living", 10), ("bed1", "bedroom", 8)]
h = House(top, bottom_fill(top, [("kitchen", "kitchen", 8), ("entry", "entry", 2), ("bath", "bath", 4), ("office", "office", 0)])).furnish()
M.append(mission(5, "Sonría, lo estamos filmando",
    "Elena se mudó al Residencial y llenó la casa de cámaras. La joya especial está en la galería, bajo la mirada de dos de ellas.",
    140, ["Las cámaras se ponen amarillas antes de dar la alarma: salí del cono a tiempo.",
          "Si suena la alarma, Elena va a mirar: escondete.",
          "¡Tenés la joya! Cuidado con la cámara del pasillo."], h,
    [("special_jewel", [("gallery", "vitrine"), ("gallery", "pedestal")]), ("sculpture", [("gallery", (1, 3))]),
     ("gold_bar", [("bed1", "nightstand")]), ("tv", [("living", "tv")]), ("camera", [("office", "desk")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("elena", [("watch_tv", "living", "tv", [10, 14]), ("wait", "gallery", "vitrine", [5, 7]),
                ("snack", "kitchen", "counter", [4, 6]), ("wait", "bed1", "bed", [6, 8]), ("walk", "hall", (14, 1), [1, 2])])],
    {"main": {"type": "steal_item", "item": "special_jewel"}, "secondary": [{"type": "no_alarm"}, LOOT(3500)]},
    cameras=[h.camera("gallery", "tl", 70), h.camera("gallery", "br", 60), h.hall_camera("right", 30), h.camera("office", "br", 50)]))

# ---------------------------------------------------------------- 16
top = [("bed1", "bedroom", 8), ("bath", "bath", 4), ("living", "living", 12), ("bed2", "bedroom", 8)]
h = House(top, bottom_fill(top, [("kitchen", "kitchen", 9), ("dining", "dining", 10), ("entry", "entry", 2), ("study", "study", 0)])).furnish()
M.append(mission(6, "Apagón",
    "Esta noche se corta la luz dos veces en la casa de Javier y Nico. A oscuras ven menos... y vos también tenés que apurarte.",
    130, ["Cuando se corta la luz los dueños ven mucho menos: aprovechá.",
          "Nico tiene auriculares; Javier no: cuidado con hacer ruido cerca de él.",
          "¡Tenés el cuadro! Salí antes de que vuelva la luz."], h,
    [("painting", [("study", "desk"), ("dining", "cabinet")]), ("gold_bar", [("bed2", "nightstand")]),
     ("jewelry_box", [("bed1", "nightstand")]), ("vase", [("living", "plant")]), ("perfume", [("bath", "bathtub")]),
     ("phone", [("kitchen", "counter")]), ("console", [("living", "tv")])],
    [("javier", [("wait", "study", "desk", [8, 10]), ("snack", "kitchen", "counter", [4, 6]),
                 ("wait", "bed1", "bed", [5, 7]), ("walk", "hall", (20, 1), [1, 2])]),
     ("nico", [("watch_tv", "living", "tv", [12, 16]), ("wait", "dining", "table", [5, 7]), ("wait", "bed2", "dresser", [5, 7])])],
    {"main": {"type": "steal_item", "item": "painting"}, "secondary": [ND, LOOT(3000)]},
    events=ev(h, 2, ["power_cut", "phone", "alarm_clock"])))

# ---------------------------------------------------------------- 17
top = [("living", "living", 11), ("kitchen", "kitchen", 7), ("bed1", "bedroom", 10)]
h = House(top, bottom_fill(top, [("laundry", "laundry", 7), ("entry", "entry", 2), ("bath", "bath", 5), ("bed2", "bedroom", 0)]),
          side_doors=[("living", "kitchen")]).furnish()
M.append(mission(7, "La abuela insomne",
    "La abuela Nilda duerme la siesta con un ojo abierto: cualquier ruido la despierta. Y Pelusa, su perrita, duerme a los pies de la cama.",
    130, ["Nilda se despierta con poco ruido: caminá siempre en silencio cerca de ella.",
          "Pelusa duerme en el dormitorio: si se despierta, despierta a la abuela.",
          "¡Tenés el joyero! Salí de puntitas."], h,
    [("jewelry_box", [("bed1", "dresser"), ("bed1", "wardrobe")]), ("gold_bar", [("bed2", "nightstand")]),
     ("vase", [("living", "plant")]), ("tv", [("living", "tv")]), ("perfume", [("bath", "bathtub")]),
     ("piggy_bank", [("laundry", "washer")]), ("phone", [("kitchen", "counter")])],
    [("nilda", [("sleep", "bed1", "bed", [24, 32]), ("snack", "kitchen", "counter", [5, 7]),
                ("watch_tv", "living", "tv", [8, 10]), ("walk", "hall", (10, 1), [1, 2])])],
    {"main": {"type": "steal_item", "item": "jewelry_box"}, "secondary": [{"type": "dog_silent"}, ND]},
    dogs=[("dormilon", "Pelusa", [("bed1", (-3, 3), "left", [1, 1])])]))

# ---------------------------------------------------------------- 18
top = [("bed1", "bedroom", 9), ("living", "living", 12), ("kitchen", "kitchen", 8)]
h = House(top, bottom_fill(top, [("gym", "gym", 9), ("bath", "bath", 4), ("entry", "entry", 2), ("garage", "garage", 0)])).furnish()
M.append(mission(8, "Guardianes",
    "Beatriz se mudó y trajo dos guardianes: Trueno, que persigue, y Chispa, que ladra. El lingote está en el dormitorio.",
    140, ["Trueno te persigue y te frena; Chispa avisa a Beatriz con ladridos.",
          "Beatriz revisa los escondites: cambiá de lugar seguido.",
          "¡Tenés el lingote! No dejes que Trueno te alcance."], h,
    [("gold_bar", [("bed1", "nightstand"), ("bed1", "dresser")]), ("diamond", [("bed1", "wardrobe")]),
     ("trophy", [("gym", "bench")]), ("tv", [("living", "tv")]), ("guitar", [("garage", "bench")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("beatriz", [("watch_tv", "living", "tv", [10, 14]), ("wait", "garage", "bench", [5, 7]),
                  ("snack", "kitchen", "counter", [4, 6]), ("wait", "bed1", "bed", [4, 6]), ("walk", "hall", (15, 1), [1, 2])])],
    {"main": {"type": "steal_item", "item": "gold_bar"}, "secondary": [{"type": "not_pinned"}, LOOT(3500)]},
    dogs=[("perseguidor", "Trueno", [("hall", (20, 0), "right", [2, 4]), ("hall", (30, 1), "left", [2, 4])]),
          ("ladrador", "Chispa", [("garage", (1, 1), "right", [3, 5]), ("garage", (-2, 1), "left", [3, 5])])]))

# ---------------------------------------------------------------- 19
top = [("gallery", "gallery", 12), ("bath", "bath", 4), ("gallery2", "gallery", 12)]
h = House(top, bottom_fill(top, [("living", "living", 11), ("entry", "entry", 2), ("kitchen", "kitchen", 7), ("bed1", "bedroom", 0)]),
          top_h=5, bottom_h=5).furnish()
M.append(mission(9, "El coleccionista",
    "Carlos colecciona esculturas en dos galerías vigiladas. La mejor está en la galería del este. Él pasa el día admirándolas.",
    150, ["Cada galería tiene su cámara: esperá a que mire para otro lado.",
          "Carlos visita sus galerías seguido: escondete en los roperos.",
          "¡Tenés la escultura! Salí sin hacer sonar la alarma."], h,
    [("sculpture", [("gallery2", "vitrine"), ("gallery2", "pedestal")]), ("painting", [("gallery", "vitrine")]),
     ("vase", [("gallery", "pedestal")]), ("gold_bar", [("bed1", "nightstand")]), ("tv", [("living", "tv")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("carlos", [("wait", "gallery2", "vitrine", [6, 8]), ("watch_tv", "living", "tv", [10, 12]),
                 ("wait", "gallery", "vitrine", [6, 8]), ("snack", "kitchen", "counter", [4, 6]), ("walk", "hall", (17, 0), [1, 2])])],
    {"main": {"type": "steal_item", "item": "sculpture"}, "secondary": [{"type": "no_alarm"}, {"type": "hide_undetected"}]},
    cameras=[h.camera("gallery", "tr", 60), h.camera("gallery2", "tl", 60)]))

# ---------------------------------------------------------------- 20
top = [("bed1", "bedroom", 8), ("living", "living", 14), ("dining", "dining", 10)]
h = House(top, bottom_fill(top, [("kitchen", "kitchen", 9), ("entry", "entry", 2), ("playroom", "playroom", 9), ("bed2", "bedroom", 0)]),
          side_doors=[("living", "dining")], arches=("living",)).furnish()
M.append(mission(10, "Fiesta sorpresa",
    "Lucía organiza una fiesta sorpresa: invitados que van y vienen, el timbre que no para. Nadie va a notar que falta la consola... ¿no?",
    150, ["Hay tres personas y llegan visitas: el pasillo es peligroso.",
          "Cuando suena el timbre todos miran la puerta: ese es tu momento.",
          "¡Tenés la consola! Mezclate... digo, escapá."], h,
    [("console", [("playroom", "sofa"), ("living", "tv")]), ("camera", [("dining", "cabinet")]),
     ("gold_bar", [("bed2", "nightstand")]), ("jewelry_box", [("bed1", "nightstand")]), ("vase", [("dining", "table")]),
     ("tv", [("living", "plant")]), ("phone", [("kitchen", "counter")])],
    [("lucia", [("wait", "dining", "table", [10, 14]), ("snack", "kitchen", "counter", [4, 6]), ("watch_tv", "living", "tv", [6, 8])]),
     ("tano", [("watch_tv", "living", "sofa", [12, 16]), ("wait", "dining", "cabinet", [5, 7]), ("walk", "hall", (20, 1), [1, 2])]),
     ("chela", [("wait", "playroom", (1, 2), [6, 8]), ("wait", "living", "plant", [8, 10]), ("snack", "kitchen", "fridge", [3, 5])])],
    {"main": {"type": "steal_item", "item": "console"}, "secondary": [LOOT(3500), ND]},
    events=ev(h, 2, ["visitor", "phone", "owner_relocate"])))

# ---------------------------------------------------------------- 21
top = [("gym", "gym", 11), ("living", "living", 11), ("bed1", "bedroom", 8)]
h = House(top, bottom_fill(top, [("bath", "bath", 5), ("kitchen", "kitchen", 8), ("entry", "entry", 2), ("garage", "garage", 0)])).furnish()
M.append(mission(11, "El deportista",
    "Mauro corre más rápido que nadie y Rayo, su perro, también. Su trofeo de maratón está en el gimnasio.",
    140, ["Mauro corre muy rápido: si te ve, escondete enseguida.",
          "Rayo patrulla el pasillo y te persigue.",
          "¡Tenés el trofeo! Ahora la carrera es tuya."], h,
    [("trophy", [("gym", "bench"), ("gym", (-3, 2))]), ("gold_bar", [("bed1", "nightstand")]),
     ("tv", [("living", "tv")]), ("guitar", [("garage", "bench")]), ("diamond", [("bed1", "wardrobe")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("mauro", [("wait", "gym", "bench", [10, 14]), ("snack", "kitchen", "counter", [4, 6]),
                ("watch_tv", "living", "tv", [8, 10]), ("wait", "garage", "bench", [5, 7])])],
    {"main": {"type": "steal_item", "item": "trophy"}, "secondary": [{"type": "not_pinned"}, LOOT(3000)]},
    dogs=[("perseguidor", "Rayo", [("hall", (14, 0), "right", [2, 4]), ("hall", (28, 1), "left", [2, 4])])]))

# ---------------------------------------------------------------- 22
top = [("bed1", "bedroom", 9), ("office", "office", 9), ("living", "living", 12)]
h = House(top, bottom_fill(top, [("kitchen", "kitchen", 8), ("entry", "entry", 2), ("bath", "bath", 4), ("gallery", "gallery", 0)])).furnish()
M.append(mission(12, "El vigilador",
    "Los dueños están de viaje, pero dejaron un vigilador que recorre la casa sin parar y revisa cada escondite. Y dos cámaras.",
    150, ["El vigilador camina todo el tiempo: estudiá su recorrido.",
          "Revisa los escondites: no te quedes mucho en el mismo.",
          "¡Tenés el diamante! Que no te vea en el pasillo."], h,
    [("diamond", [("office", "desk"), ("bed1", "dresser")]), ("sculpture", [("gallery", "vitrine")]),
     ("gold_bar", [("bed1", "nightstand")]), ("vase", [("living", "plant")]), ("tv", [("living", "tv")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("vigilador", [("walk", "hall", (3, 1), [2, 3]), ("wait", "bed1", "bed", [3, 4]), ("wait", "office", "desk", [3, 4]),
                    ("wait", "living", "tv", [3, 4]), ("walk", "hall", (30, 0), [2, 3]), ("wait", "gallery", "vitrine", [3, 4]),
                    ("wait", "kitchen", "counter", [3, 4])])],
    {"main": {"type": "steal_item", "item": "diamond"}, "secondary": [{"type": "no_alarm"}, ND]},
    cameras=[h.camera("office", "tr", 60), h.hall_camera("left", 30)]))

# ---------------------------------------------------------------- 23
top = [("living", "living", 12), ("office", "office", 8), ("bed1", "bedroom", 9)]
h = House(top, bottom_fill(top, [("garage", "garage", 11), ("entry", "entry", 2), ("kitchen", "kitchen", 8), ("bath", "bath", 0)])).furnish()
M.append(mission(13, "La veterinaria",
    "La doctora Paz cuida tres perros en su casa: uno duerme, otro ladra y otro corre. El lingote de oro está en su consultorio.",
    150, ["Tres perros distintos: identificá cuál es cuál antes de moverte.",
          "El que duerme está en el pasillo; el que ladra, en el garaje; el que corre, en el living.",
          "¡Tenés el lingote! Volvé sin despertar a nadie."], h,
    [("gold_bar", [("office", "desk"), ("office", "wardrobe")]), ("vase", [("living", "plant")]),
     ("jewelry_box", [("bed1", "nightstand")]), ("tv", [("living", "tv")]), ("guitar", [("garage", "bench")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("dra_paz", [("wait", "office", "desk", [10, 14]), ("snack", "kitchen", "counter", [4, 6]),
                  ("watch_tv", "living", "tv", [8, 10]), ("wait", "bed1", "bed", [5, 7])])],
    {"main": {"type": "steal_item", "item": "gold_bar"}, "secondary": [{"type": "dog_silent"}, {"type": "not_pinned"}]},
    dogs=[("dormilon", "Lola", [("hall", (17, 0), "left", [1, 1])]),
          ("ladrador", "Toto", [("garage", (1, 1), "right", [3, 5]), ("garage", (-2, 2), "left", [3, 5])]),
          ("perseguidor", "Rex", [("living", (1, 2), "right", [3, 5]), ("living", (-2, 3), "left", [3, 5])])]))

# ---------------------------------------------------------------- 24
top = [("bed1", "bedroom", 9), ("gallery", "gallery", 11), ("living", "living", 11)]
h = House(top, bottom_fill(top, [("dining", "dining", 10), ("bath", "bath", 4), ("entry", "entry", 2), ("kitchen", "kitchen", 0)]),
          side_doors=[("gallery", "living")]).furnish()
M.append(mission(14, "Alarma doble",
    "Tano y Chela instalaron tres cámaras y tienen a Huracán suelto en la galería. El cuadro vale una fortuna.",
    150, ["Tres cámaras y un perro que persigue: si suena la alarma vienen los dos.",
          "Esperá a que la cámara de la galería gire antes de robar.",
          "¡Tenés el cuadro! Salí sin que Huracán te frene."], h,
    [("painting", [("gallery", "vitrine"), ("gallery", "pedestal")]), ("sculpture", [("gallery", "wardrobe")]),
     ("gold_bar", [("bed1", "nightstand")]), ("vase", [("dining", "cabinet")]), ("tv", [("living", "tv")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("tano", [("watch_tv", "living", "tv", [12, 16]), ("snack", "kitchen", "counter", [4, 6]), ("wait", "dining", "table", [6, 8])]),
     ("chela", [("wait", "bed1", "bed", [8, 10]), ("wait", "gallery", "vitrine", [5, 7]), ("wait", "dining", "cabinet", [5, 7]),
                ("walk", "hall", (8, 1), [1, 2])])],
    {"main": {"type": "steal_item", "item": "painting"}, "secondary": [{"type": "no_alarm"}, LOOT(4000)]},
    dogs=[("perseguidor", "Huracán", [("gallery", (1, 3), "right", [3, 5]), ("gallery", (-3, 3), "left", [3, 5])])],
    cameras=[h.camera("gallery", "tl", 70), h.camera("bed1", "tr", 50), h.hall_camera("right", 30)],
    events=ev(h, 1, EV_ALL)))

# ---------------------------------------------------------------- 25
top = [("bed1", "bedroom", 9), ("gallery", "gallery", 11), ("living", "living", 12), ("office", "office", 8)]
h = House(top, bottom_fill(top, [("kitchen", "kitchen", 9), ("dining", "dining", 10), ("entry", "entry", 2), ("bath", "bath", 4), ("bed2", "bedroom", 0)]),
          top_h=5, bottom_h=5, side_doors=[("gallery", "living")]).furnish()
M.append(mission(15, "La casa del intendente",
    "El intendente tiene una estatua de sí mismo en su galería. Un vigilador, dos perros, cámaras... El golpe más grande del Residencial.",
    180, ["El vigilador y el intendente revisan escondites: movete seguido.",
          "Bruno ladra desde la cocina y Tango persigue en el pasillo.",
          "¡La estatua es tuya! El Barrio Exclusivo te espera."], h,
    [("sculpture", [("gallery", "vitrine"), ("gallery", "pedestal")]), ("gold_bar", [("office", "desk")]),
     ("diamond", [("bed1", "nightstand")]), ("painting", [("living", "plant")]), ("vase", [("dining", "cabinet")]),
     ("jewelry_box", [("bed2", "nightstand")]), ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("intendente", [("watch_tv", "living", "tv", [12, 16]), ("wait", "office", "desk", [8, 10]),
                     ("wait", "gallery", "vitrine", [5, 7]), ("snack", "kitchen", "counter", [4, 6])]),
     ("vigilador", [("walk", "hall", (3, 1), [2, 3]), ("wait", "bed1", "bed", [3, 4]), ("walk", "hall", (40, 0), [2, 3]),
                    ("wait", "bed2", "wardrobe", [3, 4]), ("wait", "dining", "table", [3, 4])])],
    {"main": {"type": "steal_item", "item": "sculpture"}, "secondary": [LOOT(4500), ND]},
    dogs=[("ladrador", "Bruno", [("kitchen", (1, 2), "right", [3, 5]), ("kitchen", (-2, 2), "left", [3, 5])]),
          ("perseguidor", "Tango", [("hall", (12, 0), "right", [2, 4]), ("hall", (30, 1), "left", [2, 4])])],
    cameras=[h.camera("gallery", "tl", 70), h.camera("office", "tr", 50), h.hall_camera("left", 30)],
    events=ev(h, 2, EV_ALL)))

failed = False
for m, problems in M:
    print(f"== {m['id']} {m['title']}  {len(m['layout'][0])}x{len(m['layout'])}")
    if problems:
        failed = True
        for p in problems:
            print("   !!", p)
if failed:
    sys.exit(1)
for m, _ in M:
    write(os.path.join(OUT, m["id"] + ".json"), m)
print("ok:", len(M), "misiones")
