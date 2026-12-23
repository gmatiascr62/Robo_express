#!/usr/bin/env python3
"""Lists every player-facing Spanish text that needs an English translation.

Sources: string literals in the game scripts (minus the IGNORE list: node names,
logs, identifiers) and the text fields of data/ (missions, items, neighborhoods,
credits). Usage:
  python3 tools/i18n/extract.py            -> texts missing from data/i18n/en.json
  python3 tools/i18n/extract.py --all      -> every text
  python3 tools/i18n/extract.py --unused   -> catalog entries no longer used
The test suite runs the same check (tests/unit/test_i18n.gd).
"""
import json, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
CODE_DIRS = ["scripts", "autoload"]
SKIP_FILES = {"scripts/monetization/admob_provider.gd", "scripts/missions/progression.gd",
              "scripts/core/loc.gd", "scripts/save/save_schema.gd", "autoload/save_manager.gd",
              "autoload/game_data.gd", "autoload/sfx.gd", "autoload/music.gd", "autoload/ad_manager.gd",
              "autoload/billing.gd", "scripts/monetization/purchase_rules.gd",
              "scripts/houses/house_builder.gd", "scripts/player/character_visual.gd"}
LITERAL = re.compile(r'"((?:[^"\\\n]|\\.)*)"')
IGNORE = {
    "Entities", "Exit", "Threats", "Tutorial", "TutorialArrow", "Robo Express v%s", "II", "Zzz",
    "-- FPS", "%d%%", "ROBO EXPRESS", "[OK] ", "[X] ", "[  ] ", "ESPAÑOL", "ENGLISH",
    "★ ", "being searched", "this can be stolen", "watch an ad for money", "restore purchases",
    "simulated failure", " = interactive overlay, ", "Provider", "Button", "PanelContainer", "Label",
    "Misión no encontrada: %s", "Falta el catálogo de traducciones: %s", "\n\n── Godot Engine ──\n",
    "\n── godot-admob-android (Poing Studios) ──\n", "\n── godot-google-play-billing ──\n",
    "%d", "%d/%d", "%d:%02d",
    "%s-%d-%d", "E", "Z",
}


def is_text(s: str) -> bool:
    if s in IGNORE or not re.search(r"[A-Za-zÁÉÍÓÚÑáéíóúñ¡¿]", s):
        return False
    if s.startswith(("res://", "user://", "#", "ca-app-pub")) or s.startswith("%s|"):
        return False
    if re.fullmatch(r"[a-z0-9_./:]+", s):  # identifiers, keys, actions, paths
        return False
    if re.fullmatch(r"[A-Za-z]+[A-Z][A-Za-z]*", s) and not s.isupper():  # CamelCase class/node names
        return False
    if re.search(r"Color\(|connect|\]\)|\bif\b.*\belse\b|^\s*[,)]", s):  # pieces of code between quotes
        return False
    return True


def code_texts() -> set:
    out = set()
    for d in CODE_DIRS:
        for f in sorted((ROOT / d).rglob("*.gd")):
            rel = f.relative_to(ROOT).as_posix()
            if rel in SKIP_FILES:
                continue
            for line in f.read_text(encoding="utf-8").splitlines():
                code = line.split("##")[0]
                if code.strip().startswith("#") or "push_error" in code or "push_warning" in code \
                        or "print(" in code or "log_event" in code or "_log(" in code:
                    continue
                for m in LITERAL.finditer(code):
                    s = bytes(m.group(1), "utf-8").decode("unicode_escape").encode("latin-1").decode("utf-8")
                    if is_text(s):
                        out.add(s)
    return out


def data_texts() -> set:
    out = set()
    idx = json.loads((ROOT / "data/missions/index.json").read_text())["missions"]
    paths = [ROOT / p.replace("res://", "") for p in idx] + [ROOT / "data/missions/tutorial.json"]
    for p in paths:
        m = json.loads(p.read_text())
        out.update([m["title"], m["description"]] + list(m.get("hints", [])))
    for it in json.loads((ROOT / "data/items.json").read_text())["items"].values():
        out.add(it["name"])
    for n in json.loads((ROOT / "data/neighborhoods.json").read_text())["neighborhoods"]:
        out.add(n["name"])
    out.update(json.loads((ROOT / "data/app.json").read_text())["credits"])
    out.discard("Robo Express")
    out.add("simulado")  # MockAdProvider.provider_name(), shown in AJUSTES
    return out


def main() -> None:
    catalog = json.loads((ROOT / "data/i18n/en.json").read_text())
    needed = code_texts() | data_texts()
    if "--all" in sys.argv:
        result = sorted(needed)
    elif "--unused" in sys.argv:
        result = sorted(k for k in catalog if not k.startswith("_") and k not in needed)
    else:
        result = sorted(k for k in needed if k not in catalog)
    print(json.dumps(result, ensure_ascii=False, indent=1))
    print(len(result), file=sys.stderr)


if __name__ == "__main__":
    main()
