"""Writes the real AdMob ids into ads.json on the CI runner (never committed).

Reads ADMOB_APP, ADMOB_REWARDED and ADMOB_INTERSTITIAL from the environment
(GitHub secrets), validates their shape and turns use_test_ads off.
Usage: python3 tools/release/set_ad_ids.py data/ads.json
"""
import json
import os
import re
import sys

path = sys.argv[1]
app = os.environ["ADMOB_APP"].strip()
rewarded = os.environ["ADMOB_REWARDED"].strip()
interstitial = os.environ["ADMOB_INTERSTITIAL"].strip()
if not re.fullmatch(r"ca-app-pub-\d{16}~\d{10}", app):
    sys.exit("ROBO_ADMOB_APP_ID no tiene el formato ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY")
for name, unit in (("ROBO_ADMOB_REWARDED_ID", rewarded), ("ROBO_ADMOB_INTERSTITIAL_ID", interstitial)):
    if not re.fullmatch(r"ca-app-pub-\d{16}/\d{10}", unit):
        sys.exit(name + " no tiene el formato ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY")
if app.startswith("ca-app-pub-3940256099942544"):
    sys.exit("Los secrets tienen los IDs de prueba de Google, no los reales")
with open(path, encoding="utf-8") as f:
    cfg = json.load(f)
cfg["use_test_ads"] = False
cfg["simulate_on_desktop"] = False
cfg["android"] = {"app_id": app, "rewarded_unit_id": rewarded, "interstitial_unit_id": interstitial}
with open(path, "w", encoding="utf-8") as f:
    json.dump(cfg, f, ensure_ascii=False, indent="\t")
print("ads.json: IDs reales aplicados (use_test_ads = false)")
