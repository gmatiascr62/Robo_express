"""Barrio Exclusivo: missions 26-50 built with the house kit.

python3 tools/design/exclusivo.py data/missions
Writes nothing if any check fails.
"""
import os
import sys
from functools import partial

sys.path.insert(0, os.path.dirname(__file__))
from house_kit import House  # noqa: E402
from mission_kit import EV_ALL, LOOT, ND, bottom_fill, build_mission, ev, finish  # noqa: E402

OUT = sys.argv[1] if len(sys.argv) > 1 else "data/missions"
mission = partial(build_mission, "exclusivo", 25)
NA = {"type": "no_alarm"}
DS = {"type": "dog_silent"}
NP = {"type": "not_pinned"}
HU = {"type": "hide_undetected"}
M = []


def main(item):
    return {"type": "steal_item", "item": item}


def mansion(top, bottom, top_h=6, bottom_h=5, side_doors=(), arches=()):
    return House(top, bottom_fill(top, bottom), top_h=top_h, bottom_h=bottom_h,
                 side_doors=side_doors, arches=arches).furnish()


# ---------------------------------------------------------------- 26
h = mansion([("bed1", "bedroom", 9), ("living", "living", 13), ("office", "office", 9), ("kitchen", "kitchen", 8)],
            [("garage", "garage", 12), ("entry", "entry", 2), ("bath", "bath", 5), ("dining", "dining", 11), ("bed2", "bedroom", 0)])
M.append(mission(1, "Bienvenido al Exclusivo",
    "Mansiones, cámaras y dueños que no se pierden nada. Don Alfonso guarda una corona en su oficina. Duque, su perro, ladra desde el garaje.",
    150, ["Las mansiones son enormes: mirá el mapa del pasillo antes de elegir puerta.",
          "La oficina tiene cámara: esperá que gire antes de entrar.",
          "¡Tenés la corona! Volvé a la entrada."], h,
    [("crown", [("office", "desk"), ("office", "wardrobe")]), ("jeweled_egg", [("bed1", "nightstand")]),
     ("violin", [("living", "plant")]), ("gold_bar", [("bed2", "nightstand")]), ("vase", [("dining", "cabinet")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("alfonso", [("watch_tv", "living", "tv", [24, 30]), ("snack", "kitchen", "counter", [4, 6]),
                  ("wait", "dining", "table", [5, 7]), ("wait", "office", "desk", [6, 8]), ("walk", "hall", (10, 1), [1, 2])])],
    {"main": main("crown"), "secondary": [LOOT(5000), ND]},
    dogs=[("ladrador", "Duque", [("garage", (1, 1), "right", [3, 5]), ("garage", (-3, 2), "left", [3, 5])])],
    cameras=[h.camera("office", "bl", 60, 25, 250), h.hall_camera("right", 30)]))

# ---------------------------------------------------------------- 27
h = mansion([("bed1", "bedroom", 10), ("living", "living", 14), ("kitchen", "kitchen", 9)],
            [("bath", "bath", 5), ("dining", "dining", 10), ("entry", "entry", 2), ("study", "study", 0)],
            side_doors=[("living", "kitchen")])
M.append(mission(2, "La diva",
    "Valentina ensaya a todo volumen en el living y casi no oye nada. El chef Gastón, en cambio, está atento en la cocina. El disco de oro está en el estudio.",
    150, ["Valentina canta fuerte: cerca de ella podés correr un poco.",
          "Gastón ve el pasillo desde la cocina: pasá cuando esté de espaldas.",
          "¡Tenés el disco de oro! A la salida."], h,
    [("gold_record", [("study", "desk"), ("study", "wardrobe")]), ("crown", [("bed1", "dresser")]),
     ("jeweled_egg", [("bed1", "nightstand")]), ("vase", [("dining", "cabinet")]), ("tv", [("living", "tv")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("valentina", [("wait", "living", "sofa", [16, 20]), ("wait", "bed1", "dresser", [6, 8]), ("wait", "study", "desk", [4, 6])]),
     ("gaston", [("snack", "kitchen", "counter", [12, 16]), ("wait", "dining", "table", [5, 7]), ("snack", "kitchen", "fridge", [6, 8])])],
    {"main": main("gold_record"), "secondary": [LOOT(5000), ND]}))

# ---------------------------------------------------------------- 28
h = mansion([("bed1", "bedroom", 10), ("gallery", "gallery", 11), ("living", "living", 12), ("bed2", "bedroom", 9)],
            [("kitchen", "kitchen", 9), ("laundry", "laundry", 7), ("entry", "entry", 2), ("bath", "bath", 5), ("office", "office", 0)])
M.append(mission(3, "El mayordomo",
    "Don Alfonso duerme la siesta, pero su mayordomo Ernesto recorre la mansión, revisa cada ropero y oye todo. El huevo enjoyado está en la galería.",
    160, ["Ernesto revisa los escondites: no te quedes siempre en el mismo.",
          "Ernesto oye muy bien: caminá despacio cuando esté cerca.",
          "¡Tenés el huevo! Salí sin que Ernesto te vea."], h,
    [("jeweled_egg", [("gallery", "vitrine"), ("gallery", "pedestal")]), ("crown", [("bed2", "nightstand")]),
     ("rare_stamp", [("office", "desk")]), ("violin", [("living", "plant")]), ("gold_bar", [("bed1", "dresser")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("alfonso", [("sleep", "bed2", "bed", [30, 40]), ("snack", "kitchen", "counter", [5, 7]), ("watch_tv", "living", "tv", [8, 10])]),
     ("ernesto", [("walk", "hall", (4, 1), [2, 3]), ("wait", "bed1", "wardrobe", [3, 4]), ("wait", "gallery", "wardrobe", [3, 4]),
                  ("wait", "living", "tv", [3, 4]), ("walk", "hall", (h.W - 6, 0), [2, 3]), ("wait", "office", "wardrobe", [3, 4]),
                  ("wait", "laundry", "washer", [3, 4])])],
    {"main": main("jeweled_egg"), "secondary": [HU, LOOT(5500)]}))

# ---------------------------------------------------------------- 29
h = mansion([("dining", "dining", 12), ("kitchen", "kitchen", 11), ("living", "living", 12)],
            [("bed1", "bedroom", 10), ("entry", "entry", 2), ("bath", "bath", 4), ("living2", "living", 0)],
            side_doors=[("dining", "kitchen")])
M.append(mission(4, "Cocina de autor",
    "Gastón no sale de su cocina y Pimienta, su perra, ladra a cualquiera que pase por el comedor. El violín antiguo está en la sala de música.",
    150, ["Gastón casi no sale de la cocina, pero ve el comedor por la puerta lateral.",
          "Pimienta ladra desde el comedor: no pases cuando te mira.",
          "¡Tenés el violín! A la salida, sin desafinar."], h,
    [("violin", [("living2", "sofa"), ("living2", "tv")]), ("crown", [("bed1", "nightstand")]),
     ("gold_record", [("living", "plant")]), ("vase", [("dining", "cabinet")]), ("jeweled_egg", [("bed1", "wardrobe")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("gaston", [("snack", "kitchen", "counter", [16, 20]), ("snack", "kitchen", "fridge", [8, 10]),
                 ("wait", "dining", "cabinet", [4, 6]), ("wait", "living2", "sofa", [4, 6])])],
    {"main": main("violin"), "secondary": [DS, LOOT(5000)]},
    dogs=[("ladrador", "Pimienta", [("dining", (1, 2), "right", [3, 5]), ("dining", (-2, 3), "left", [3, 5])])]))

# ---------------------------------------------------------------- 30
h = mansion([("bed1", "bedroom", 10), ("living", "living", 13), ("gym", "gym", 10), ("kitchen", "kitchen", 8)],
            [("office", "office", 10), ("bath", "bath", 5), ("entry", "entry", 2), ("dining", "dining", 10), ("bed2", "bedroom", 0)])
M.append(mission(5, "El guardaespaldas",
    "Valentina contrató a Gorila, un guardaespaldas rapidísimo que no deja de mirar. La corona de la diva está en su dormitorio.",
    160, ["Gorila corre más que vos: si te ve, escondete enseguida.",
          "Cuando Gorila entrena en el gimnasio, el pasillo de la izquierda queda libre.",
          "¡Tenés la corona! No dejes que Gorila te alcance."], h,
    [("crown", [("bed1", "dresser"), ("bed1", "nightstand")]), ("jeweled_egg", [("bed2", "nightstand")]),
     ("gold_record", [("living", "plant")]), ("trophy", [("gym", "bench")]), ("rare_stamp", [("office", "desk")]),
     ("vase", [("dining", "cabinet")]), ("perfume", [("bath", "bathtub")])],
    [("valentina", [("wait", "living", "sofa", [12, 16]), ("wait", "bed1", "dresser", [6, 8]), ("snack", "kitchen", "counter", [4, 6])]),
     ("gorila", [("wait", "gym", "bench", [10, 14]), ("walk", "hall", (6, 1), [2, 3]), ("wait", "dining", "table", [4, 6]),
                 ("walk", "hall", (h.W - 6, 0), [2, 3])])],
    {"main": main("crown"), "secondary": [ND, LOOT(5500)]}))

# ---------------------------------------------------------------- 31
h = mansion([("study", "study", 10), ("living", "living", 12), ("bed1", "bedroom", 11)],
            [("kitchen", "kitchen", 9), ("entry", "entry", 2), ("bath", "bath", 5), ("gallery", "gallery", 0)],
            side_doors=[("study", "living")])
M.append(mission(6, "La condesa",
    "La condesa Victoria colecciona estampillas. Tiene el oído fino, cámaras en el estudio y a Bizcocho, un perro dormilón, frente a su puerta.",
    150, ["Bizcocho duerme en el pasillo: pasá despacio.",
          "La cámara del estudio cubre el escritorio: esperá a que gire.",
          "¡Tenés la estampilla! Despacito hasta la salida."], h,
    [("rare_stamp", [("study", "desk"), ("study", "wardrobe")]), ("crown", [("bed1", "dresser")]),
     ("jeweled_egg", [("gallery", "vitrine")]), ("violin", [("living", "plant")]), ("gold_bar", [("bed1", "nightstand")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("condesa", [("watch_tv", "living", "tv", [12, 16]), ("wait", "gallery", "vitrine", [6, 8]),
                  ("snack", "kitchen", "counter", [4, 6]), ("wait", "bed1", "bed", [6, 8])])],
    {"main": main("rare_stamp"), "secondary": [NA, DS]},
    dogs=[("dormilon", "Bizcocho", [("hall", (6, 1), "right", [1, 1])])],
    cameras=[h.camera("study", "tr", 60), h.camera("gallery", "br", 60)]))

# ---------------------------------------------------------------- 32
h = mansion([("bed1", "bedroom", 10), ("dining", "dining", 14), ("living", "living", 12), ("kitchen", "kitchen", 8)],
            [("office", "office", 10), ("entry", "entry", 2), ("bath", "bath", 5), ("gallery", "gallery", 11), ("bed2", "bedroom", 0)],
            side_doors=[("dining", "living")])
M.append(mission(7, "Noche de gala",
    "Cena de gala: Don Alfonso, Valentina, la condesa y el chef Gastón. Llegan invitados y suena el teléfono. El diamante está en la galería.",
    170, ["Cuatro personas: casi siempre en el comedor, pero se mueven entre plato y plato.",
          "Cuando suena el timbre, todos miran la entrada.",
          "¡Tenés el diamante! Salí entre los invitados."], h,
    [("diamond", [("gallery", "vitrine"), ("gallery", "pedestal")]), ("crown", [("bed1", "dresser")]),
     ("jeweled_egg", [("bed2", "nightstand")]), ("rare_stamp", [("office", "desk")]), ("violin", [("living", "plant")]),
     ("vase", [("dining", "cabinet")]), ("perfume", [("bath", "bathtub")])],
    [("alfonso", [("wait", "dining", "table", [14, 18]), ("wait", "office", "desk", [5, 7]), ("walk", "hall", (12, 1), [1, 2])]),
     ("valentina", [("wait", "dining", (2, 3), [12, 16]), ("wait", "living", "sofa", [6, 8])]),
     ("condesa", [("wait", "dining", (-3, 3), [14, 18]), ("wait", "gallery", "vitrine", [5, 7])]),
     ("gaston", [("snack", "kitchen", "counter", [10, 14]), ("wait", "dining", "cabinet", [6, 8])])],
    {"main": main("diamond"), "secondary": [LOOT(6000), ND]},
    events=ev(h, 2, ["visitor", "phone", "owner_relocate"])))

# ---------------------------------------------------------------- 33
h = mansion([("gallery", "gallery", 12), ("living", "living", 11), ("gallery2", "gallery", 12)],
            [("office", "office", 10), ("entry", "entry", 2), ("bath", "bath", 4), ("bed1", "bedroom", 0)])
M.append(mission(8, "Museo privado",
    "Dos galerías, cuatro cámaras y Ernesto, el mayordomo, cuidando la colección. El huevo enjoyado está en la galería del este.",
    170, ["Cuatro cámaras: aprendé hacia dónde mira cada una antes de entrar.",
          "Si suena la alarma, Ernesto va directo al lugar.",
          "¡Tenés el huevo! Cuidado con la cámara del pasillo."], h,
    [("jeweled_egg", [("gallery2", "vitrine"), ("gallery2", "pedestal")]), ("sculpture", [("gallery", "vitrine")]),
     ("painting", [("gallery", "pedestal")]), ("crown", [("bed1", "nightstand")]), ("rare_stamp", [("office", "desk")]),
     ("perfume", [("bath", "bathtub")]), ("violin", [("living", "plant")])],
    [("ernesto", [("wait", "gallery2", "vitrine", [5, 7]), ("watch_tv", "living", "tv", [8, 10]),
                  ("wait", "gallery", "vitrine", [5, 7]), ("wait", "office", "desk", [5, 7]), ("walk", "hall", (20, 1), [1, 2])])],
    {"main": main("jeweled_egg"), "secondary": [NA, HU]},
    cameras=[h.camera("gallery", "tl", 60), h.camera("gallery2", "tr", 60), h.camera("gallery2", "bl", 50), h.hall_camera("left", 30)]))

# ---------------------------------------------------------------- 34
h = mansion([("bed1", "bedroom", 10), ("living", "living", 13), ("kitchen", "kitchen", 9)],
            [("garage", "garage", 11), ("entry", "entry", 2), ("bath", "bath", 4), ("living2", "living", 0)])
M.append(mission(9, "Perros de raza",
    "La condesa tiene tres perros de exposición: dos que persiguen y uno que ladra. El violín está en la sala de música.",
    160, ["Dos perros perseguidores: no te dejes acorralar en el pasillo.",
          "Coco, el que ladra, vive en el garaje.",
          "¡Tenés el violín! Corré hasta la salida."], h,
    [("violin", [("living2", "sofa"), ("living2", "plant")]), ("crown", [("bed1", "dresser")]),
     ("jeweled_egg", [("bed1", "nightstand")]), ("gold_record", [("living", "plant")]), ("guitar", [("garage", "bench")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("condesa", [("watch_tv", "living", "tv", [12, 16]), ("wait", "bed1", "bed", [6, 8]), ("snack", "kitchen", "counter", [4, 6])])],
    {"main": main("violin"), "secondary": [NP, LOOT(5500)]},
    dogs=[("perseguidor", "Duquesa", [("living", (1, 2), "right", [3, 5]), ("living", (-2, 3), "left", [3, 5])]),
          ("perseguidor", "Barón", [("hall", (h.W - 4, 1), "left", [3, 5]), ("hall", (h.W - 14, 0), "right", [3, 5])]),
          ("ladrador", "Coco", [("garage", (1, 1), "right", [3, 5]), ("garage", (-3, 2), "left", [3, 5])])]))

# ---------------------------------------------------------------- 35
h = mansion([("office", "office", 11), ("living", "living", 12), ("bed1", "bedroom", 10)],
            [("garage", "garage", 10), ("laundry", "laundry", 6), ("entry", "entry", 2), ("study", "study", 0)])
M.append(mission(10, "El inventor",
    "El profesor Bernardo inventa cosas que fallan: la luz se corta seguido. Cuando se corta, las cámaras se apagan. Robá el lingote del laboratorio.",
    150, ["Cuando se corta la luz, las cámaras se apagan y el profesor ve menos.",
          "El laboratorio (estudio) tiene dos cámaras.",
          "¡Tenés el lingote! Salí antes de que vuelva la luz."], h,
    [("gold_bar", [("study", "desk"), ("study", "wardrobe")]), ("crown", [("bed1", "dresser")]),
     ("rare_stamp", [("office", "desk")]), ("gold_record", [("living", "plant")]), ("jeweled_egg", [("bed1", "nightstand")]),
     ("guitar", [("garage", "bench")]), ("piggy_bank", [("laundry", "washer")])],
    [("profesor", [("wait", "study", "desk", [12, 16]), ("wait", "garage", "bench", [6, 8]), ("snack", "living", "tv", [5, 7]),
                   ("wait", "office", "desk", [6, 8])])],
    {"main": main("gold_bar"), "secondary": [NA, LOOT(5000)]},
    cameras=[h.camera("study", "tl", 60), h.camera("study", "br", 60), h.camera("office", "tr", 50)],
    events=ev(h, 2, ["power_cut", "power_cut", "alarm_clock"])))

# ---------------------------------------------------------------- 36
h = mansion([("bed1", "bedroom", 9), ("living", "living", 12), ("gallery", "gallery", 11), ("kitchen", "kitchen", 8)],
            [("office", "office", 10), ("entry", "entry", 2), ("bath", "bath", 5), ("dining", "dining", 10), ("bed2", "bedroom", 0)])
M.append(mission(11, "Corte total",
    "Tormenta en el barrio: la luz va y viene en la mansión de Alfonso y Valentina. La corona está en la galería, entre cámaras que se apagan.",
    160, ["Cada corte de luz es una oportunidad: tené el camino pensado.",
          "Con luz, las cámaras de la galería vuelven a funcionar.",
          "¡Tenés la corona! Salí antes del próximo relámpago."], h,
    [("crown", [("gallery", "vitrine"), ("gallery", "pedestal")]), ("jeweled_egg", [("bed2", "nightstand")]),
     ("diamond", [("bed1", "nightstand")]), ("rare_stamp", [("office", "desk")]), ("vase", [("dining", "cabinet")]),
     ("perfume", [("bath", "bathtub")]), ("violin", [("living", "plant")])],
    [("alfonso", [("watch_tv", "living", "tv", [10, 14]), ("wait", "office", "desk", [6, 8]), ("wait", "gallery", "vitrine", [4, 6])]),
     ("valentina", [("wait", "bed1", "dresser", [8, 10]), ("snack", "kitchen", "counter", [4, 6]), ("wait", "dining", "table", [6, 8])])],
    {"main": main("crown"), "secondary": [ND, LOOT(6000)]},
    cameras=[h.camera("gallery", "tl", 60), h.camera("gallery", "tr", 60)],
    events=ev(h, 3, ["power_cut", "power_cut", "phone", "alarm_clock"])))

# ---------------------------------------------------------------- 37
h = mansion([("bed1", "bedroom", 10), ("living", "living", 14), ("dining", "dining", 11), ("kitchen", "kitchen", 8)],
            [("playroom", "playroom", 10), ("entry", "entry", 2), ("bath", "bath", 5), ("gym", "gym", 9), ("bed2", "bedroom", 0)],
            side_doors=[("living", "dining")], arches=("living",))
M.append(mission(12, "Fiesta en la mansión",
    "Valentina festeja su cumpleaños: invitados, Gastón cocinando y Tornado II, un perro que persigue a los colados. El huevo enjoyado es el regalo.",
    170, ["Mucha gente y un perro perseguidor: elegí bien cuándo cruzar.",
          "Los timbrazos distraen a todos por unos segundos.",
          "¡Tenés el regalo! Escapá antes de que corten la torta."], h,
    [("jeweled_egg", [("dining", "cabinet"), ("dining", "table")]), ("crown", [("bed1", "dresser")]),
     ("gold_record", [("living", "plant")]), ("diamond", [("bed2", "nightstand")]), ("trophy", [("gym", "bench")]),
     ("console", [("playroom", "sofa")]), ("perfume", [("bath", "bathtub")])],
    [("valentina", [("wait", "living", "sofa", [12, 16]), ("wait", "dining", "table", [8, 10])]),
     ("gaston", [("snack", "kitchen", "counter", [12, 16]), ("wait", "dining", "cabinet", [5, 7])]),
     ("alfonso", [("wait", "playroom", "sofa", [8, 10]), ("watch_tv", "living", "tv", [8, 10]), ("walk", "hall", (20, 1), [1, 2])])],
    {"main": main("jeweled_egg"), "secondary": [LOOT(6500), NP]},
    dogs=[("perseguidor", "Tornado II", [("hall", (6, 0), "right", [3, 5]), ("hall", (18, 1), "left", [3, 5])])],
    events=ev(h, 2, ["visitor", "visitor", "phone"])))

# ---------------------------------------------------------------- 38
h = mansion([("gym", "gym", 12), ("gallery", "gallery", 12), ("bed1", "bedroom", 10)],
            [("living", "living", 12), ("entry", "entry", 2), ("bath", "bath", 5), ("kitchen", "kitchen", 0)])
M.append(mission(13, "Sala de trofeos",
    "Gorila, el guardaespaldas, también es campeón de boxeo. Su disco de oro de la canción de entrada está en la sala de trofeos, con dos cámaras.",
    150, ["Gorila entrena en el gimnasio, al lado de la sala de trofeos.",
          "Las cámaras de la galería giran lento: aprovechá cuando miran a la pared.",
          "¡Tenés el disco! No pelees: escapá."], h,
    [("gold_record", [("gallery", "vitrine"), ("gallery", "pedestal")]), ("trophy", [("gym", "bench")]),
     ("crown", [("bed1", "dresser")]), ("jeweled_egg", [("bed1", "nightstand")]), ("violin", [("living", "plant")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("gorila", [("wait", "gym", "bench", [12, 16]), ("wait", "gallery", "vitrine", [5, 7]), ("snack", "kitchen", "counter", [4, 6]),
                 ("watch_tv", "living", "tv", [6, 8])])],
    {"main": main("gold_record"), "secondary": [NA, LOOT(5500)]},
    cameras=[h.camera("gallery", "tl", 50, 20), h.camera("gallery", "tr", 50, 20)]))

# ---------------------------------------------------------------- 39
h = mansion([("bed1", "bedroom", 10), ("office", "office", 10), ("living", "living", 12), ("bed2", "bedroom", 9)],
            [("kitchen", "kitchen", 9), ("dining", "dining", 10), ("entry", "entry", 2), ("bath", "bath", 5), ("gallery", "gallery", 0)])
M.append(mission(14, "Doble vigilancia",
    "Ernesto y Gorila hacen rondas: uno por arriba, otro por abajo. Revisan roperos y no se cansan nunca. El diamante está en la oficina.",
    170, ["Dos que patrullan sin parar: mirá su recorrido desde un escondite.",
          "Ernesto revisa roperos; Gorila corre rápido.",
          "¡Tenés el diamante! Salí entre ronda y ronda."], h,
    [("diamond", [("office", "desk"), ("office", "wardrobe")]), ("crown", [("bed2", "dresser")]),
     ("jeweled_egg", [("gallery", "vitrine")]), ("rare_stamp", [("bed1", "nightstand")]), ("violin", [("living", "plant")]),
     ("vase", [("dining", "cabinet")]), ("perfume", [("bath", "bathtub")])],
    [("ernesto", [("walk", "hall", (3, 1), [2, 3]), ("wait", "bed1", "wardrobe", [3, 4]), ("wait", "office", "wardrobe", [3, 4]),
                  ("wait", "living", "wardrobe", [3, 4]), ("wait", "bed2", "wardrobe", [3, 4])]),
     ("gorila", [("wait", "kitchen", "counter", [4, 6]), ("wait", "dining", "table", [4, 6]),
                 ("walk", "hall", (h.W - 4, 0), [2, 3]), ("wait", "gallery", "wardrobe", [4, 6])])],
    {"main": main("diamond"), "secondary": [ND, LOOT(6000)]}))

# ---------------------------------------------------------------- 40
h = mansion([("bed1", "bedroom", 12), ("living", "living", 12), ("study", "study", 10)],
            [("kitchen", "kitchen", 9), ("entry", "entry", 2), ("bath", "bath", 5), ("bed2", "bedroom", 0)])
M.append(mission(15, "La herencia",
    "La condesa duerme con la corona de la familia en la mesa de luz. Tiene el sueño liviano y dos perros dormilones en el pasillo.",
    150, ["La condesa se despierta con poco ruido: caminá siempre despacio.",
          "Dos perros duermen en el pasillo: pasá lejos de ellos.",
          "¡Tenés la corona! Que nadie se despierte."], h,
    [("crown", [("bed1", "nightstand"), ("bed1", "dresser")]), ("jeweled_egg", [("study", "desk")]),
     ("rare_stamp", [("study", "wardrobe")]), ("violin", [("living", "plant")]), ("diamond", [("bed2", "nightstand")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("condesa", [("sleep", "bed1", "bed", [30, 40]), ("snack", "kitchen", "counter", [5, 7]), ("watch_tv", "living", "tv", [8, 10])])],
    {"main": main("crown"), "secondary": [DS, ND]},
    dogs=[("dormilon", "Nube", [("hall", (5, 1), "right", [1, 1])]), ("dormilon", "Algodón", [("hall", (h.W - 8, 0), "left", [1, 1])])]))

# ---------------------------------------------------------------- 41
h = mansion([("bed1", "bedroom", 10), ("living", "living", 15), ("kitchen", "kitchen", 9)],
            [("study", "study", 10), ("entry", "entry", 2), ("bath", "bath", 5), ("dining", "dining", 0)],
            side_doors=[("living", "kitchen")])
M.append(mission(16, "Concierto privado",
    "Valentina da un concierto en su living para invitados. Gastón sirve la cena y hay cámaras por todos lados. El violín está en el estudio.",
    160, ["Durante el concierto todos miran a Valentina, pero las cámaras no.",
          "El timbre suena cuando llega otro invitado: todos miran la puerta.",
          "¡Tenés el violín! Salí antes del bis."], h,
    [("violin", [("study", "desk"), ("study", "wardrobe")]), ("crown", [("bed1", "dresser")]),
     ("gold_record", [("living", "plant")]), ("jeweled_egg", [("bed1", "nightstand")]), ("vase", [("dining", "cabinet")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("valentina", [("wait", "living", "tv", [14, 18]), ("wait", "bed1", "dresser", [5, 7]), ("wait", "study", "desk", [4, 6])]),
     ("gaston", [("snack", "kitchen", "counter", [10, 14]), ("wait", "dining", "table", [6, 8]), ("wait", "living", "sofa", [5, 7])])],
    {"main": main("violin"), "secondary": [NA, LOOT(5500)]},
    cameras=[h.camera("study", "tl", 60), h.camera("living", "tr", 60), h.hall_camera("right", 30)],
    events=ev(h, 1, ["visitor", "phone"])))

# ---------------------------------------------------------------- 42
h = mansion([("office", "office", 12), ("living", "living", 12), ("bed1", "bedroom", 10), ("kitchen", "kitchen", 8)],
            [("gallery", "gallery", 11), ("entry", "entry", 2), ("bath", "bath", 5), ("garage", "garage", 11), ("bed2", "bedroom", 0)])
M.append(mission(17, "El estudio del magnate",
    "Don Alfonso guarda la estampilla más rara del mundo en su oficina, con tres cámaras. Ernesto lo acompaña y Rufo ladra desde el garaje.",
    170, ["Tres cámaras en la oficina y la galería: sin alarma es más fácil.",
          "Rufo ladra desde el garaje y Ernesto viene a mirar.",
          "¡Tenés la estampilla! Que el magnate no la extrañe todavía."], h,
    [("rare_stamp", [("office", "desk"), ("office", "wardrobe")]), ("crown", [("bed1", "dresser")]),
     ("jeweled_egg", [("gallery", "vitrine")]), ("diamond", [("bed2", "nightstand")]), ("violin", [("living", "plant")]),
     ("guitar", [("garage", "bench")]), ("perfume", [("bath", "bathtub")])],
    [("alfonso", [("watch_tv", "living", "tv", [18, 22]), ("snack", "kitchen", "counter", [4, 6]), ("wait", "office", "desk", [10, 12])]),
     ("ernesto", [("walk", "hall", (4, 1), [2, 3]), ("wait", "gallery", "wardrobe", [3, 4]), ("wait", "bed1", "wardrobe", [3, 4]),
                  ("walk", "hall", (h.W - 6, 0), [2, 3]), ("wait", "garage", "shelf", [3, 4])])],
    {"main": main("rare_stamp"), "secondary": [NA, ND]},
    dogs=[("ladrador", "Rufo", [("garage", (1, 1), "right", [3, 5]), ("garage", (-3, 2), "left", [3, 5])])],
    cameras=[h.camera("office", "tl", 50, 25, 260), h.camera("office", "tr", 60, 25, 300), h.camera("gallery", "bl", 60)]))

# ---------------------------------------------------------------- 43
h = mansion([("bed1", "bedroom", 10), ("study", "study", 11), ("living", "living", 12)],
            [("garage", "garage", 11), ("entry", "entry", 2), ("kitchen", "kitchen", 8), ("gallery", "gallery", 0)])
M.append(mission(18, "Tres perros, tres cámaras",
    "El profesor Bernardo protege su invento con tres perros (uno de cada tipo) y tres cámaras. El huevo enjoyado está en la galería.",
    170, ["Uno duerme, otro ladra y otro corre: identificalos antes de moverte.",
          "Las cámaras cubren el estudio, la galería y el pasillo.",
          "¡Tenés el huevo! Último esfuerzo hasta la puerta."], h,
    [("jeweled_egg", [("gallery", "vitrine"), ("gallery", "pedestal")]), ("crown", [("bed1", "dresser")]),
     ("gold_bar", [("study", "desk")]), ("rare_stamp", [("study", "wardrobe")]), ("violin", [("living", "plant")]),
     ("guitar", [("garage", "bench")]), ("phone", [("kitchen", "counter")])],
    [("profesor", [("wait", "study", "desk", [12, 16]), ("watch_tv", "living", "tv", [8, 10]), ("snack", "kitchen", "counter", [4, 6]),
                   ("wait", "gallery", "vitrine", [5, 7])])],
    {"main": main("jeweled_egg"), "secondary": [NA, NP]},
    dogs=[("dormilon", "Tuerca", [("hall", (8, 0), "right", [1, 1])]),
          ("ladrador", "Tornillo", [("garage", (1, 1), "right", [3, 5]), ("garage", (-3, 2), "left", [3, 5])]),
          ("perseguidor", "Turbo", [("living", (1, 2), "right", [3, 5]), ("living", (-2, 3), "left", [3, 5])])],
    cameras=[h.camera("study", "tr", 60), h.camera("gallery", "br", 60), h.hall_camera("left", 30)]))

# ---------------------------------------------------------------- 44
h = mansion([("bed1", "bedroom", 10), ("living", "living", 12), ("office", "office", 12), ("kitchen", "kitchen", 8)],
            [("dining", "dining", 11), ("entry", "entry", 2), ("bath", "bath", 5), ("gallery", "gallery", 11), ("bed2", "bedroom", 0)])
M.append(mission(19, "La bóveda",
    "La oficina de Don Alfonso es una bóveda: cuatro cámaras y Sombra, un perro perseguidor, en el pasillo. Valentina y él cenan en el comedor.",
    170, ["La oficina tiene dos cámaras y la galería otra: pensá el camino.",
          "Sombra patrulla el fondo del pasillo: que no te vea al salir de la oficina.",
          "¡Tenés la corona! Salí de la bóveda sin alarma."], h,
    [("crown", [("office", "desk"), ("office", "wardrobe")]), ("jeweled_egg", [("gallery", "vitrine")]),
     ("diamond", [("bed2", "nightstand")]), ("gold_bar", [("bed1", "dresser")]), ("violin", [("living", "plant")]),
     ("vase", [("dining", "cabinet")]), ("perfume", [("bath", "bathtub")])],
    [("alfonso", [("wait", "dining", "table", [12, 16]), ("wait", "office", "desk", [6, 8]), ("watch_tv", "living", "tv", [6, 8])]),
     ("valentina", [("wait", "dining", (2, 3), [12, 16]), ("wait", "bed1", "dresser", [6, 8]), ("snack", "kitchen", "counter", [4, 6])])],
    {"main": main("crown"), "secondary": [NA, LOOT(6500)]},
    dogs=[("perseguidor", "Sombra", [("hall", (38, 0), "right", [4, 6]), ("hall", (44, 1), "left", [4, 6])])],
    cameras=[h.camera("office", "tl", 60), h.camera("office", "br", 60), h.camera("gallery", "tr", 60), h.hall_camera("right", 30)]))

# ---------------------------------------------------------------- 45
h = mansion([("bed1", "bedroom", 10), ("dining", "dining", 13), ("kitchen", "kitchen", 10), ("living", "living", 11)],
            [("study", "study", 11), ("entry", "entry", 2), ("bath", "bath", 5), ("gallery", "gallery", 11), ("bed2", "bedroom", 0)],
            side_doors=[("dining", "kitchen")])
M.append(mission(20, "Cena con el chef",
    "Gastón cocina para Don Alfonso y la condesa. Entre plato y plato suena el teléfono y llegan invitados. Canela ladra desde la cocina.",
    170, ["Tres en la mesa, un perro que ladra y visitas: mucho movimiento.",
          "Canela no sale de la cocina: evitá su puerta.",
          "¡Tenés el diamante! Ni postre ni café: a la salida."], h,
    [("diamond", [("bed2", "nightstand"), ("bed2", "dresser")]), ("crown", [("bed1", "dresser")]),
     ("jeweled_egg", [("gallery", "vitrine")]), ("rare_stamp", [("study", "desk")]), ("violin", [("living", "plant")]),
     ("vase", [("dining", "cabinet")]), ("perfume", [("bath", "bathtub")])],
    [("gaston", [("snack", "kitchen", "counter", [12, 16]), ("wait", "dining", "cabinet", [6, 8])]),
     ("alfonso", [("wait", "dining", "table", [14, 18]), ("wait", "study", "desk", [6, 8]), ("watch_tv", "living", "tv", [6, 8])]),
     ("condesa", [("wait", "dining", (-3, 3), [30, 36]), ("wait", "gallery", "vitrine", [6, 8]), ("wait", "bed2", "wardrobe", [4, 6])])],
    {"main": main("diamond"), "secondary": [DS, LOOT(6500)]},
    dogs=[("ladrador", "Canela", [("kitchen", (1, 1), "right", [3, 5]), ("kitchen", (-2, 2), "left", [3, 5])])],
    events=ev(h, 2, ["phone", "visitor", "owner_relocate"])))

# ---------------------------------------------------------------- 46
h = mansion([("bed1", "bedroom", 10), ("living", "living", 13), ("gym", "gym", 10)],
            [("kitchen", "kitchen", 9), ("entry", "entry", 2), ("bath", "bath", 5), ("study", "study", 0)])
M.append(mission(21, "Todos alerta",
    "Ernesto y Gorila están en alerta y soltaron a Rayo y Centella, dos perros perseguidores. El violín está en el estudio.",
    170, ["Dos perros perseguidores sueltos: usá las puertas para cortarles el paso.",
          "Ernesto revisa escondites; Gorila corre más que vos.",
          "¡Tenés el violín! No pares hasta la puerta."], h,
    [("violin", [("study", "desk"), ("study", "wardrobe")]), ("crown", [("bed1", "dresser")]),
     ("jeweled_egg", [("bed1", "nightstand")]), ("trophy", [("gym", "bench")]), ("gold_record", [("living", "plant")]),
     ("perfume", [("bath", "bathtub")]), ("phone", [("kitchen", "counter")])],
    [("ernesto", [("walk", "hall", (3, 1), [2, 3]), ("wait", "bed1", "wardrobe", [3, 4]), ("wait", "living", "tv", [3, 4]),
                  ("wait", "study", "wardrobe", [3, 4])]),
     ("gorila", [("wait", "gym", "bench", [10, 14]), ("snack", "kitchen", "counter", [4, 6]), ("walk", "hall", (h.W - 4, 0), [2, 3])])],
    {"main": main("violin"), "secondary": [NP, LOOT(5500)]},
    dogs=[("perseguidor", "Rayo II", [("living", (1, 2), "right", [3, 5]), ("living", (-2, 3), "left", [3, 5])]),
          ("perseguidor", "Centella", [("gym", (1, 2), "right", [3, 5]), ("gym", (-3, 3), "left", [3, 5])])]))

# ---------------------------------------------------------------- 47
h = mansion([("gallery", "gallery", 12), ("living", "living", 11), ("gallery2", "gallery", 12), ("bed1", "bedroom", 9)],
            [("study", "study", 10), ("entry", "entry", 2), ("bath", "bath", 5), ("kitchen", "kitchen", 9), ("bed2", "bedroom", 0)],
            side_doors=[("gallery", "living"), ("living", "gallery2")])
M.append(mission(22, "La colección completa",
    "La condesa y Ernesto custodian la colección completa: dos galerías, cuatro cámaras y la escultura más famosa del barrio.",
    180, ["Las galerías se conectan con el living por puertas laterales.",
          "Ernesto revisa los roperos de las galerías: no te quedes adentro.",
          "¡Tenés la escultura! Pesa: volvé directo."], h,
    [("sculpture", [("gallery2", "vitrine"), ("gallery2", "pedestal")]), ("jeweled_egg", [("gallery", "vitrine")]),
     ("painting", [("gallery", "pedestal")]), ("crown", [("bed1", "dresser")]), ("rare_stamp", [("study", "desk")]),
     ("diamond", [("bed2", "nightstand")]), ("perfume", [("bath", "bathtub")])],
    [("condesa", [("watch_tv", "living", "tv", [12, 16]), ("wait", "gallery2", "vitrine", [6, 8]), ("wait", "bed1", "bed", [6, 8])]),
     ("ernesto", [("walk", "hall", (4, 1), [2, 3]), ("wait", "gallery", "wardrobe", [3, 4]), ("wait", "gallery2", "wardrobe", [3, 4]),
                  ("walk", "hall", (h.W - 6, 0), [2, 3]), ("wait", "study", "wardrobe", [3, 4]), ("wait", "kitchen", "counter", [3, 4])])],
    {"main": main("sculpture"), "secondary": [NA, HU]},
    cameras=[h.camera("gallery", "tl", 60), h.camera("gallery", "br", 50), h.camera("gallery2", "tr", 60), h.camera("gallery2", "bl", 50)]))

# ---------------------------------------------------------------- 48
h = mansion([("bed1", "bedroom", 10), ("living", "living", 13), ("dining", "dining", 11), ("bed2", "bedroom", 9)],
            [("kitchen", "kitchen", 9), ("laundry", "laundry", 6), ("entry", "entry", 2), ("bath", "bath", 5), ("study", "study", 0)])
M.append(mission(23, "Tormenta",
    "Una tormenta terrible: cortes de luz, teléfonos y despertadores. Alfonso, Valentina y Gastón están nerviosos, y Trueno II ladra a cada relámpago.",
    170, ["Tres eventos seguros: cortes de luz, teléfono y despertador.",
          "Moro duerme en el pasillo; Trueno II ladra desde el comedor.",
          "¡Tenés el huevo! Salí bajo la lluvia."], h,
    [("jeweled_egg", [("bed2", "nightstand"), ("bed2", "dresser")]), ("crown", [("bed1", "dresser")]),
     ("rare_stamp", [("study", "desk")]), ("violin", [("living", "plant")]), ("vase", [("dining", "cabinet")]),
     ("piggy_bank", [("laundry", "washer")]), ("perfume", [("bath", "bathtub")])],
    [("alfonso", [("watch_tv", "living", "tv", [26, 32]), ("wait", "study", "desk", [6, 8]), ("wait", "bed1", "bed", [6, 8])]),
     ("valentina", [("wait", "dining", "table", [30, 36]), ("wait", "bed2", "dresser", [6, 8])]),
     ("gaston", [("snack", "kitchen", "counter", [12, 16]), ("wait", "laundry", "washer", [4, 6])])],
    {"main": main("jeweled_egg"), "secondary": [ND, DS]},
    dogs=[("dormilon", "Moro", [("hall", (6, 0), "right", [1, 1])]),
          ("ladrador", "Trueno II", [("dining", (1, 3), "right", [3, 5]), ("dining", (-2, 3), "left", [3, 5])])],
    events=ev(h, 3, ["power_cut", "phone", "alarm_clock", "power_cut"])))

# ---------------------------------------------------------------- 49
h = mansion([("bed1", "bedroom", 11), ("living", "living", 14), ("gym", "gym", 10), ("kitchen", "kitchen", 8)],
            [("study", "study", 11), ("entry", "entry", 2), ("bath", "bath", 5), ("gallery", "gallery", 11), ("bed2", "bedroom", 0)])
M.append(mission(24, "El ensayo general",
    "Valentina ensaya su gran show con Don Alfonso de público y Gorila de seguridad. Tres cámaras y Fiera, un perro perseguidor. La corona del show está en la galería.",
    180, ["Tres personas, tres cámaras y un perro: este es el ensayo de tu gran golpe.",
          "Mientras Valentina canta, ella no oye; los demás sí.",
          "¡Tenés la corona! Un último paso..."], h,
    [("crown", [("gallery", "vitrine"), ("gallery", "pedestal")]), ("jeweled_egg", [("bed2", "nightstand")]),
     ("diamond", [("bed1", "nightstand")]), ("rare_stamp", [("study", "desk")]), ("gold_record", [("living", "plant")]),
     ("trophy", [("gym", "bench")]), ("perfume", [("bath", "bathtub")])],
    [("valentina", [("wait", "living", "tv", [14, 18]), ("wait", "bed1", "dresser", [6, 8])]),
     ("alfonso", [("watch_tv", "living", "sofa", [14, 18]), ("wait", "study", "desk", [6, 8]), ("snack", "kitchen", "counter", [4, 6])]),
     ("gorila", [("wait", "gym", "bench", [8, 10]), ("walk", "hall", (8, 1), [2, 3]), ("wait", "gallery", "vitrine", [4, 6]),
                 ("walk", "hall", (h.W - 8, 0), [2, 3])])],
    {"main": main("crown"), "secondary": [NA, LOOT(7000)]},
    dogs=[("perseguidor", "Fiera", [("gym", (2, 2), "right", [3, 5]), ("gym", (-3, 3), "left", [3, 5])])],
    cameras=[h.camera("gallery", "tl", 60), h.camera("gallery", "br", 60), h.hall_camera("left", 30)]))

# ---------------------------------------------------------------- 50
h = mansion([("bed1", "bedroom", 11), ("gallery", "gallery", 12), ("living", "living", 14), ("office", "office", 11), ("kitchen", "kitchen", 9)],
            [("garage", "garage", 12), ("dining", "dining", 12), ("entry", "entry", 2), ("bath", "bath", 5), ("gallery2", "gallery", 12), ("bed2", "bedroom", 0)],
            side_doors=[("gallery", "living"), ("living", "office")])
M.append(mission(25, "El último golpe",
    "La mansión más grande de la ciudad: Don Alfonso, Ernesto y Gorila; tres perros; cuatro cámaras; y la Gran Corona en la galería principal. El golpe de tu vida.",
    180, ["Todo lo que aprendiste junto: observá, escondete y elegí el momento.",
          "La galería principal se conecta con el living por una puerta lateral.",
          "¡LA GRAN CORONA ES TUYA! Escapá y entrá en la leyenda."], h,
    [("crown", [("gallery", "vitrine"), ("gallery", "pedestal")]), ("jeweled_egg", [("gallery2", "vitrine")]),
     ("diamond", [("bed1", "nightstand")]), ("rare_stamp", [("office", "desk")]), ("violin", [("living", "plant")]),
     ("gold_bar", [("bed2", "nightstand")]), ("sculpture", [("gallery2", "pedestal")]), ("vase", [("dining", "cabinet")])],
    [("alfonso", [("watch_tv", "living", "tv", [12, 16]), ("wait", "office", "desk", [8, 10]), ("wait", "dining", "table", [6, 8]),
                  ("wait", "gallery", "vitrine", [4, 6])]),
     ("ernesto", [("walk", "hall", (4, 1), [2, 3]), ("wait", "bed1", "wardrobe", [3, 4]), ("wait", "gallery", "wardrobe", [3, 4]),
                  ("walk", "hall", (30, 0), [2, 3]), ("wait", "gallery2", "wardrobe", [3, 4]), ("wait", "bed2", "wardrobe", [3, 4])]),
     ("gorila", [("wait", "garage", "bench", [8, 10]), ("snack", "kitchen", "counter", [4, 6]), ("walk", "hall", (h.W - 6, 0), [2, 3]),
                 ("wait", "dining", "cabinet", [4, 6])])],
    {"main": main("crown"), "secondary": [LOOT(8000), ND]},
    dogs=[("dormilon", "Fantasma", [("hall", (40, 1), "left", [1, 1])]),
          ("ladrador", "Trueno III", [("garage", (1, 1), "right", [3, 5]), ("garage", (-3, 2), "left", [3, 5])]),
          ("perseguidor", "Rey", [("living", (1, 2), "right", [3, 5]), ("living", (-2, 3), "left", [3, 5])])],
    cameras=[h.camera("gallery", "tl", 60), h.camera("office", "tr", 60), h.camera("gallery2", "br", 60), h.hall_camera("right", 30)],
    events=ev(h, 2, EV_ALL)))

finish(M, OUT)
