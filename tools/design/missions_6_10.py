import json, sys
OUT = sys.argv[1]

def rows(*parts_list):
    out = []
    for parts in parts_list:
        out.append(''.join(c * n for c, n in parts))
    return out

def F(t, x, y, w, h, hide=False):
    d = {"type": t, "rect": [x, y, w, h]}
    if hide: d["hide"] = True
    return d

def D(x, y, w, h): return {"rect": [x, y, w, h]}
def S(a, at, facing, dur): return {"action": a, "at": at, "facing": facing, "duration": dur}
def P(at, facing, dur): return {"at": at, "facing": facing, "duration": dur}

M = []
# ---------------- m06 ----------------
W = 28
top = [('#',1),('~',7),('#',1),('.',9),('#',1),(',',8),('#',1)]
gap = [('#',1),('~',7),('.',1),('.',9),('.',1),(',',8),('#',1)]
L = rows([('#',W)], top, top, gap, gap, top, top,
    [('#',4),('.',2),('#',7),('.',2),('#',7),('.',2),('#',4)],
    [('#',1),('.',26),('#',1)], [('#',1),('.',26),('#',1)],
    [('#',3),('.',2),('#',5),('.',3),('#',2),('.',1),('#',6),('.',2),('#',4)],
    *[[('#',1),('~',8),('#',1),('.',3),('#',1),(';',4),('#',1),('.',8),('#',1)]]*3,
    [('#',10),('E',2),('#',16)], [('#',W)])
M.append({
 "id":"m06","number":6,"title":"El ladrido de Pocho",
 "description":"Nico vive con los auriculares puestos y casi no oye nada. Pero Pocho, su perro, ladra apenas ve a alguien y Nico sí lo escucha. Robá el joyero del escritorio.",
 "time_limit":100,
 "hints":["Pocho no muerde: ladra. Si te ve, Nico viene a mirar.","Nico casi no oye tus pasos, pero los ladridos sí.","¡Tenés el joyero! Volvé a la puerta sin que Pocho te vea."],
 "layout":L,"player_start":[11.0,12.0],
 "furniture":[F("bed",1,1,2,3,True),F("nightstand",3,1,1,1),F("wardrobe",5,1,2,1,True),
   F("sofa",11,5,4,1),F("tv_stand",11,1,3,1),F("plant",17,1,1,1),
   F("counter",20,1,6,1),F("fridge",26,1,1,2),F("table",22,4,2,1),
   F("shoe_rack",1,8,1,2),F("plant",26,9,1,1),
   F("bed",1,11,2,3,True),F("dresser",6,11,2,1),
   F("toilet",14,11,1,1),F("bathtub",16,12,2,2),
   F("table",24,12,2,1),F("wardrobe",19,11,2,1,True),F("plant",26,11,1,1)],
 "doors":[D(8,3,1,2),D(18,3,1,2),D(4,7,2,1),D(22,7,2,1),D(3,10,2,1),D(15,10,1,1),D(22,10,2,1)],
 "items":[{"id":"jewelry_box","spots":[[24.5,11.6],[20.0,12.6]]},
   {"id":"notebook","spots":[[4.0,12.4],[7.5,12.6]]},{"id":"camera","spots":[[12.5,4.4],[16.5,4.6]]},
   {"id":"phone","spots":[[24.5,5.4]]},{"id":"watch","spots":[[3.5,2.4],[6.0,5.4]]},{"id":"piggy_bank","spots":[[2.0,8.5],[12.0,8.0]]}],
 "owners":[{"id":"nico","routine":[S("watch_tv",[12.5,3.0],"up",[10,14]),S("snack",[22.5,3.0],"up",[4,6]),
   S("wait",[24.5,8.6],"down",[3,4]),S("wait",[4.0,3.5],"left",[5,7]),S("walk",[12.0,8.6],"down",[1,2])]}],
 "dogs":[{"type":"ladrador","name":"Pocho","routine":[P([16.0,8.4],"right",[2,4]),P([25.0,8.4],"left",[2,4])]}],
 "events":{"count":[0,0],"pool":[]},
 "objectives":{"main":{"type":"steal_item","item":"jewelry_box"},"secondary":[{"type":"loot_value","value":1300},{"type":"dog_silent"}]}})

# ---------------- m07 ----------------
W = 32
top = [('#',1),('~',7),('#',1),('.',14),('#',1),(',',7),('#',1)]
gap = [('#',1),('~',7),('.',1),('.',14),('.',1),(',',7),('#',1)]
low = [('#',1),('.',11),('#',1),('.',2),('#',1),(';',4),('#',1),('~',10),('#',1)]
L = rows([('#',W)], top, top, gap, gap, top,
    [('#',4),('.',2),('#',4),('.',2),('#',14),('.',2),('#',4)],
    [('#',1),('.',30),('#',1)], [('#',1),('.',30),('#',1)],
    [('#',3),('.',2),('#',8),('.',2),('#',2),('.',1),('#',7),('.',2),('#',5)],
    low, low, low, low, low,
    [('#',13),('E',2),('#',17)], [('#',W)])
M.append({
 "id":"m07","number":7,"title":"Doble turno",
 "description":"Javier y Lucía están los dos en casa. Lucía no se pierde su novela y Javier arregla cosas en el garaje. Llevate el televisor gigante sin que ninguno de los dos te vea.",
 "time_limit":120,
 "hints":["Hay dos dueños: mirá dónde está cada uno antes de moverte.","El televisor ocupa 4 espacios y tarda en robarse: esperá a que Lucía deje el sillón.","¡Tenés la tele! Salí por el pasillo de la entrada."],
 "layout":L,"player_start":[14.0,12.5],
 "furniture":[F("bed",1,1,2,3,True),F("nightstand",3,1,1,1),F("dresser",5,1,2,1),
   F("sofa",14,1,4,1),F("tv_stand",14,4,3,1),F("plant",22,1,1,1),F("plant",9,1,1,1),
   F("counter",25,1,5,1),F("fridge",30,1,1,2),F("table",27,3,2,1),
   F("wardrobe",8,10,2,1,True),F("table",5,13,3,1),F("shoe_rack",1,13,1,2),
   F("toilet",19,10,1,1),F("bathtub",16,13,3,2),
   F("table",23,12,3,1),F("wardrobe",29,10,2,1,True),F("plant",21,14,1,1)],
 "doors":[D(8,3,1,2),D(23,3,1,2),D(4,6,2,1),D(10,6,2,1),D(26,6,2,1),D(3,9,2,1),D(17,9,1,1),D(25,9,2,1)],
 "items":[{"id":"tv","spots":[[15.5,5.5]]},
   {"id":"painting","spots":[[22.5,10.6],[27.5,13.6]]},{"id":"guitar","spots":[[2.0,11.0],[10.5,13.6]]},
   {"id":"jewelry_box","spots":[[3.5,2.5],[6.5,4.4]]},{"id":"phone","spots":[[28.5,4.6]]},{"id":"camera","spots":[[29.5,13.6]]}],
 "owners":[
   {"id":"lucia","routine":[S("watch_tv",[16.0,2.5],"down",[12,16]),S("snack",[27.5,2.4],"up",[4,6]),
     S("wait",[4.5,3.5],"left",[5,7]),S("walk",[20.0,7.6],"down",[1,2])]},
   {"id":"javier","routine":[S("wait",[6.0,11.6],"down",[8,12]),S("wait",[24.5,11.4],"down",[7,10]),
     S("snack",[29.0,4.5],"up",[3,5]),S("walk",[7.0,8.0],"down",[1,2])]}],
 "events":{"count":[0,0],"pool":[]},
 "objectives":{"main":{"type":"steal_item","item":"tv"},"secondary":[{"type":"loot_value","value":1800},{"type":"not_discovered"}]}})

# ---------------- m08 ----------------
W = 30
top = [('#',1),(',',6),('#',1),('.',12),('#',1),('~',8),('#',1)]
gap = [('#',1),(',',6),('.',1),('.',12),('.',1),('~',8),('#',1)]
low = [('#',1),('~',11),('#',1),('.',2),('#',1),('.',13),('#',1)]
L = rows([('#',W)], top, gap, gap, top, top,
    [('#',3),('.',2),('#',7),('.',4),('#',8),('.',2),('#',4)],
    [('#',1),('.',28),('#',1)], [('#',1),('.',28),('#',1)],
    [('#',2),('.',2),('#',9),('.',2),('#',5),('.',2),('#',8)],
    low, low, low,
    [('#',13),('E',2),('#',15)], [('#',W)])
M.append({
 "id":"m08","number":8,"title":"Siesta vigilada",
 "description":"Don Tito duerme la siesta en el living, Manchita duerme en el pasillo y una cámara cuida el diamante del dormitorio. Todo el mundo duerme... menos la cámara.",
 "time_limit":120,
 "hints":["Manchita duerme frente al dormitorio: pasá caminando despacio.","La cámara del dormitorio gira: robá el diamante cuando mire para otro lado.","¡Tenés el diamante! Salí sin despertar a nadie."],
 "layout":L,"player_start":[14.0,11.0],
 "furniture":[F("counter",1,1,5,1),F("fridge",1,4,1,2),F("table",3,3,2,1),
   F("sofa",9,1,3,1),F("tv_stand",9,4,3,1),F("wardrobe",17,1,2,1,True),F("plant",19,5,1,1),
   F("bed",25,1,2,3,True),F("nightstand",27,1,1,1),F("dresser",21,5,2,1),
   F("bed",10,10,2,3,True),F("dresser",5,12,2,1),
   F("table",23,11,3,1),F("wardrobe",27,10,2,1,True),F("plant",16,12,1,1)],
 "doors":[D(7,2,1,2),D(20,2,1,2),D(3,6,2,1),D(24,6,2,1),D(2,9,2,1),D(20,9,2,1)],
 "items":[{"id":"diamond","spots":[[27.6,4.6],[22.0,4.4]]},
   {"id":"jewelry_box","spots":[[24.0,1.7],[27.6,2.5]]},{"id":"console","spots":[[17.5,4.5]]},
   {"id":"camera","spots":[[3.0,11.5],[8.5,12.4]]},{"id":"phone","spots":[[5.5,4.5]]},{"id":"trophy","spots":[[26.5,11.6],[18.5,12.4]]}],
 "owners":[{"id":"don_tito","routine":[S("sleep",[10.5,2.4],"down",[22,30]),S("snack",[3.0,2.4],"up",[4,6]),
   S("wait",[21.5,11.4],"right",[6,8]),S("walk",[14.0,7.6],"down",[1,2])]}],
 "dogs":[{"type":"dormilon","name":"Manchita","routine":[P([22.0,7.6],"left",[1,1])]}],
 "cameras":[{"at":[21.4,1.4],"facing":45,"sweep":70,"speed":25,"range":400,"fov":50},
   {"at":[1.5,7.5],"facing":0,"sweep":40,"speed":25,"range":420,"fov":45}],
 "alarm_lights":[[3.0,8.0],[27.0,8.0]],
 "events":{"count":[0,0],"pool":[]},
 "objectives":{"main":{"type":"steal_item","item":"diamond"},"secondary":[{"type":"no_alarm"},{"type":"dog_silent"}]}})

# ---------------- m09 ----------------
W = 34
top = [('#',1),('~',8),('#',1),(';',4),('#',1),('.',10),('#',1),(',',7),('#',1)]
gap = [('#',1),('~',8),('#',1),(';',4),('#',1),('.',10),('.',1),(',',7),('#',1)]
low = [('#',1),('.',12),('#',1),('.',2),('#',1),('~',16),('#',1)]
L = rows([('#',W)], top, gap, gap, top, top,
    [('#',4),('.',2),('#',5),('.',1),('#',6),('.',3),('#',8),('.',2),('#',3)],
    [('#',1),('.',32),('#',1)], [('#',1),('.',32),('#',1)],
    [('#',2),('.',2),('#',10),('.',2),('#',7),('.',2),('#',9)],
    low, low, low,
    [('#',14),('E',2),('#',18)], [('#',W)])
M.append({
 "id":"m09","number":9,"title":"La vecina chusma",
 "description":"Beatriz se entera de todo: oye cualquier ruido y revisa cada escondite. Hoy además le suena el teléfono y le tocan el timbre. Robá el cuadro de la galería.",
 "time_limit":130,
 "hints":["Beatriz revisa los escondites: no te quedes siempre en el mismo.","Aprovechá cuando atiende el teléfono o la puerta: se distrae unos segundos.","¡Tenés el cuadro! Ocupa 3 espacios: volvé a la puerta."],
 "layout":L,"player_start":[15.0,11.0],
 "furniture":[F("bed",1,1,2,3,True),F("nightstand",3,1,1,1),F("wardrobe",6,1,2,1,True),
   F("toilet",13,1,1,1),F("bathtub",10,1,2,1),
   F("sofa",16,1,4,1),F("tv_stand",16,4,3,1),F("plant",15,5,1,1),
   F("counter",27,1,5,1),F("fridge",32,1,1,2),F("table",28,3,2,1),
   F("wardrobe",6,10,2,1,True),F("table",9,12,3,1),
   F("sofa",18,10,3,1),F("plant",17,12,1,1),F("table",26,12,2,1),F("wardrobe",31,10,2,1,True)],
 "doors":[D(25,2,1,2),D(4,6,2,1),D(11,6,1,1),D(29,6,2,1),D(2,9,2,1),D(23,9,2,1)],
 "items":[{"id":"painting","spots":[[28.5,10.6],[21.5,12.4]]},
   {"id":"trophy","spots":[[31.5,12.4]]},{"id":"necklace","spots":[[2.0,4.6],[8.0,4.6]]},
   {"id":"phone","spots":[[30.5,4.5]]},{"id":"piggy_bank","spots":[[2.5,12.4],[11.5,10.6]]},
   {"id":"camera","spots":[[20.5,1.7]]},{"id":"watch","spots":[[12.0,1.7]]}],
 "owners":[{"id":"beatriz","routine":[S("wait",[24.0,11.4],"up",[6,9]),S("snack",[28.5,4.6],"up",[4,6]),
   S("wait",[4.5,3.0],"left",[5,7]),S("wait",[11.5,3.5],"up",[3,5]),S("walk",[8.0,7.6],"down",[2,3]),S("walk",[27.0,8.0],"down",[1,2])]}],
 "events":{"count":[2,2],"pool":["phone","visitor","alarm_clock","power_cut","owner_relocate"],
   "points":{"phone":[22.5,4.5],"visitor":[15.0,8.6],"alarm_clock":[4.0,2.5]}},
 "objectives":{"main":{"type":"steal_item","item":"painting"},"secondary":[{"type":"loot_value","value":2200},{"type":"hide_undetected"}]}})

# ---------------- m10 ----------------
W = 36
top = [('#',1),('~',8),('#',1),('.',15),('#',1),(',',9),('#',1)]
gap = [('#',1),('~',8),('.',1),('.',15),('.',1),(',',9),('#',1)]
low = [('#',1),('~',15),('#',1),('.',2),('#',1),('.',15),('#',1)]
L = rows([('#',W)], top, top, gap, gap, top,
    [('#',4),('.',2),('#',10),('.',2),('#',12),('.',2),('#',4)],
    [('#',1),('.',34),('#',1)], [('#',1),('.',34),('#',1)],
    [('#',4),('.',2),('#',11),('.',2),('#',10),('.',2),('#',5)],
    low, low, low, low, low, low,
    [('#',17),('E',2),('#',17)], [('#',W)])
M.append({
 "id":"m10","number":10,"title":"El vecino del año",
 "description":"Don Ramiro ganó el trofeo al Vecino del Año y lo cuida como a nada: cámaras, alarma y Rocky, su perro guardián. Es el golpe más grande del barrio.",
 "time_limit":180,
 "hints":["La sala de trofeos tiene cámara y a Rocky patrullando: entrá cuando se alejen.","Don Ramiro revisa los escondites y corre rápido: no dejes que te vea.","¡El trofeo es tuyo! El Barrio Residencial te espera."],
 "layout":L,"player_start":[18.0,14.0],
 "furniture":[F("bed",1,1,2,3,True),F("nightstand",3,1,1,1),F("dresser",5,1,2,1),F("wardrobe",6,5,2,1,True),
   F("sofa",17,1,4,1),F("tv_stand",19,4,3,1),F("plant",10,1,1,1),F("plant",24,1,1,1),F("wardrobe",12,1,2,1,True),
   F("counter",28,1,6,1),F("fridge",34,1,1,2),F("table",29,3,2,1),
   F("dresser",7,10,3,1),F("table",6,13,4,1),F("wardrobe",11,15,2,1,True),F("plant",15,15,1,1),
   F("table",24,12,3,1),F("wardrobe",33,10,2,1,True),F("shoe_rack",20,14,1,2)],
 "doors":[D(9,3,1,2),D(25,3,1,2),D(4,6,2,1),D(16,6,2,1),D(30,6,2,1),D(4,9,2,1),D(29,9,2,1)],
 "items":[{"id":"trophy","spots":[[2.0,11.0],[6.0,15.4]]},
   {"id":"diamond","spots":[[7.5,1.7],[2.0,4.6]]},{"id":"jewelry_box","spots":[[5.0,4.4]]},
   {"id":"painting","spots":[[23.5,1.7],[11.5,5.4]]},{"id":"tv","spots":[[20.5,5.5]]},
   {"id":"guitar","spots":[[33.5,14.5],[21.5,10.6]]},{"id":"console","spots":[[27.6,12.5]]},
   {"id":"phone","spots":[[33.5,4.6]]},{"id":"piggy_bank","spots":[[27.2,3.5]]}],
 "owners":[{"id":"ramiro","routine":[S("snack",[31.0,2.4],"up",[4,6]),S("watch_tv",[19.0,2.5],"down",[18,22]),S("wait",[8.0,12.0],"down",[6,8]),S("wait",[27.5,13.6],"left",[6,8]),S("walk",[26.0,8.0],"down",[1,2])]}],
 "dogs":[{"type":"perseguidor","name":"Rocky","routine":[P([13.0,14.0],"left",[2,4]),P([13.0,11.0],"down",[2,4])]}],
 "cameras":[{"at":[15.4,10.4],"facing":150,"sweep":60,"speed":25,"range":400,"fov":45},
   {"at":[34.5,7.5],"facing":180,"sweep":30,"speed":20,"range":380,"fov":45}],
 "alarm_lights":[[3.0,8.0],[32.0,8.0]],
 "events":{"count":[1,1],"pool":["phone","power_cut","visitor","alarm_clock","owner_relocate"],
   "points":{"phone":[22.0,4.5],"visitor":[18.0,8.6],"alarm_clock":[3.5,2.5]}},
 "objectives":{"main":{"type":"steal_item","item":"trophy"},"secondary":[{"type":"loot_value","value":3500},{"type":"not_discovered"}]}})

for m in M:
    widths = {len(r) for r in m["layout"]}
    assert len(widths) == 1, (m["id"], [len(r) for r in m["layout"]])
    m = {"id": m["id"], "neighborhood": "tranquilo", **{k: v for k, v in m.items() if k != "id"}}
    with open(f"{OUT}/{m['id']}.json", "w") as f:
        json.dump(m, f, ensure_ascii=False, indent="\t")
        f.write("\n")
    print("ok", m["id"])
