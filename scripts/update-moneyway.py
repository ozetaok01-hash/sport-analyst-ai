#!/usr/bin/env python3
"""Atualiza moneyway.json a partir do snapshot público da Arbworld.

Moneyway = percentagem do dinheiro matched na Betfair Exchange em cada
resultado 1X2. O ficheiro gerado é lido pela app no mesmo domínio
(GitHub Pages), evitando problemas de CORS.
"""
import json
import re
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

URL = "https://arbworld.net/moneyway/football/1x2"
OUT = Path(__file__).resolve().parents[1] / "moneyway.json"

req = urllib.request.Request(URL, headers={"User-Agent": "sport-analyst-ai/1.0 (+https://github.com/ozetaok01-hash/sport-analyst-ai)"})
html = urllib.request.urlopen(req, timeout=30).read().decode("utf-8", "replace")
match = re.search(r'<script type="application/json" id="table-snapshot">(.*?)</script>', html, re.S)
if not match:
    raise SystemExit("Snapshot Moneyway não encontrado na página da Arbworld")
raw = json.loads(match.group(1))
rows = []
for item in raw.get("data", []):
    volumes = [float(item.get("volume_1") or 0), float(item.get("volume_x") or 0), float(item.get("volume_2") or 0)]
    total = sum(volumes)
    if total <= 0:
        continue
    rows.append({
        "date": item.get("date"),
        "league": item.get("leage"),
        "home": item.get("home"),
        "away": item.get("away"),
        "odds": [item.get("coef_1_new") or item.get("coef_1"), item.get("coef_x_new") or item.get("coef_x"), item.get("coef_2_new") or item.get("coef_2")],
        "volumes": volumes,
        "totalVolume": total,
        "shares": [v / total for v in volumes],
        "lastUpdate": item.get("last_update"),
    })
payload = {
    "source": "Arbworld · Betfair Exchange matched money",
    "sourceUrl": URL,
    "updatedAt": datetime.now(timezone.utc).isoformat(),
    "count": len(rows),
    "matches": rows,
}
OUT.write_text(json.dumps(payload, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
print(f"Moneyway atualizado: {len(rows)} jogos")
