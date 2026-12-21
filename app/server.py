#!/usr/bin/env python3
"""Silvester-Mönitindle: zwei Rezepte im Duell, die Leute swipen zum Favoriten.

Nur Python-Standardbibliothek. Konfiguration über Umgebungsvariablen:
  HOST         (Standard 0.0.0.0)
  PORT         (Standard 8080)
  DATA_DIR     Ordner für die SQLite-Datenbank (Standard: ./data neben dem Repo)
  REZEPTE_DIR  Ordner mit rezepte.csv und rezepte.md (Standard: Repo-Wurzel)
  ABSTIMMUNG_BIS  Abstimmungsschluss als ISO-Zeit (Standard 2026-12-28T23:59:59+01:00);
               danach nimmt der Server keine Stimmen mehr an
"""

import csv
import json
import os
import random
import re
import sqlite3
import threading
import time
from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from itertools import combinations
from urllib.parse import parse_qs, urlparse

APP_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_DIR = os.path.dirname(APP_DIR)
REZEPTE_DIR = os.environ.get("REZEPTE_DIR", REPO_DIR)
DATA_DIR = os.environ.get("DATA_DIR", os.path.join(REPO_DIR, "data"))
HOST = os.environ.get("HOST", "0.0.0.0")
PORT = int(os.environ.get("PORT", "8080"))
ABSTIMMUNG_BIS = datetime.fromisoformat(os.environ.get("ABSTIMMUNG_BIS", "2026-12-28T23:59:59+01:00"))


def abstimmung_offen():
    return time.time() <= ABSTIMMUNG_BIS.timestamp()

KATEGORIEN = ["Fleisch", "Fisch", "Tofu", "Gemüse"]
BILDER_DIR = os.path.join(APP_DIR, "static", "bilder")
BILD_TYPEN = {".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".png": "image/png", ".webp": "image/webp"}
BILD_NAME = re.compile(r"^[a-z0-9_-]+\.(jpg|jpeg|png|webp)$")
META_PRAEFIXE = ("- Stimmen:", "- Zeit:", "- Schärfe:", "- Schwer erhältlich:")
CJK = re.compile(r"[㐀-鿿]+")


# ---------------------------------------------------------------- Rezepte

def lade_rezepttexte(pfad):
    """Liest die Abschnitte '### Name' aus rezepte.md -> {name: markdown}."""
    texte, name, zeilen = {}, None, []
    with open(pfad, encoding="utf-8-sig") as f:
        for zeile in f:
            zeile = zeile.rstrip("\n")
            if zeile.startswith("## ") or zeile.startswith("### "):
                if name:
                    texte[name] = "\n".join(zeilen).strip()
                name = zeile[4:].strip() if zeile.startswith("### ") else None
                zeilen = []
            elif name and not zeile.startswith(META_PRAEFIXE):
                zeilen.append(zeile)
    if name:
        texte[name] = "\n".join(zeilen).strip()
    return texte


def finde_bild(rezept_id):
    """Foto unter app/static/bilder/<id>.jpg|.jpeg|.png|.webp, sonst None."""
    for endung in BILD_TYPEN:
        if os.path.isfile(os.path.join(BILDER_DIR, rezept_id + endung)):
            return rezept_id + endung
    return None


def lade_bildquellen():
    """Quellenangaben zu den Fotos (Pflicht bei Creative-Commons-Lizenzen)."""
    try:
        with open(os.path.join(BILDER_DIR, "quellen.json"), encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def lade_rezepte():
    quellen = lade_bildquellen()
    texte = lade_rezepttexte(os.path.join(REZEPTE_DIR, "rezepte.md"))
    rezepte = []
    with open(os.path.join(REZEPTE_DIR, "rezepte.csv"), encoding="utf-8-sig", newline="") as f:
        for r in csv.DictReader(f):
            name = r["rezept"].strip()
            zeichen = CJK.findall(name)
            rezepte.append({
                "id": r["id"],
                "kategorie": r["kategorie"],
                "name": name,
                "titel": re.sub(r"\s*\([^)]*\)\s*$", "", name),
                "zusatz": (re.search(r"\(([^)]*)\)\s*$", name) or [None, ""])[1],
                "zeichen": "".join(zeichen),
                "aktiv_min": int(r["aktiv_min"] or 0),
                "passiv_min": int(r["passiv_min"] or 0),
                "schaerfe": int(r["schaerfe_1_bis_4"] or 1),
                "schaerfe_text": r["schaerfe"],
                "schwer_erhaeltlich": r["schwer_erhaeltlich"].strip(),
                "anpreisung": (r.get("anpreisung") or "").strip(),
                "bild": finde_bild(r["id"]),
                "bildquelle": quellen.get(finde_bild(r["id"]) or "", None),
                "text": texte.get(name, ""),
            })
    rezepte.sort(key=lambda x: (KATEGORIEN.index(x["kategorie"]) if x["kategorie"] in KATEGORIEN else 99, x["titel"]))
    return rezepte


REZEPTE = lade_rezepte()
REZEPT = {r["id"]: r for r in REZEPTE}
PAARE = [
    tuple(sorted((a["id"], b["id"])))
    for kat in KATEGORIEN
    for a, b in combinations([r for r in REZEPTE if r["kategorie"] == kat], 2)
]


# ---------------------------------------------------------------- Datenbank

os.makedirs(DATA_DIR, exist_ok=True)
DB = sqlite3.connect(os.path.join(DATA_DIR, "stimmen.sqlite3"), check_same_thread=False)
DB.execute("PRAGMA journal_mode=WAL")
DB.execute("""
    CREATE TABLE IF NOT EXISTS stimmen (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        person TEXT NOT NULL,
        a TEXT NOT NULL,          -- kleinere ID des Paars
        b TEXT NOT NULL,          -- grössere ID des Paars
        gewinner TEXT,            -- NULL = übersprungen
        zeit REAL NOT NULL,
        UNIQUE(person, a, b)
    )
""")
DB.commit()
LOCK = threading.Lock()


# ---------------------------------------------------------------- Duelle
# Kein Rezept scheidet aus: Alle Stimmen werden gesammelt und erst am Schluss gemeinsam
# angeschaut. Jede Person macht DUELLE_PRO_PERSON Duelle, möglichst gleichmässig über alle
# Rezepte verteilt. Danach kann sie freiwillig weitermachen, bis sie alle Paare gesehen hat.

ZIEL = {"Fleisch": 2, "Fisch": 1, "Tofu": 1, "Gemüse": 2}   # so viele kommen ins Menü (nur Anzeige)

# Bei Punktegleichstand soll das Menü verschiedene Fleischsorten bekommen (nicht Poulet & Poulet)
FLEISCHSORTE = {
    "f4": "Poulet", "f5": "Poulet", "f8": "Poulet", "f13": "Poulet", "f14": "Poulet",
    "f2": "Schwein", "f6": "Schwein", "f7": "Schwein", "f9": "Schwein", "f10": "Schwein",
    "f12": "Schwein", "f16": "Schwein",
    "f3": "Rind", "f11": "Rind", "f15": "Rind",
}


def vielfalt_bei_gleichstand(liste, ziel):
    """Ordnet die Plätze bis `ziel` so, dass bei gleichen Punkten eine noch nicht
    gewählte Fleischsorte vorgezogen wird. Echte Punktunterschiede bleiben bestehen."""
    rest, neu = list(liste), []
    while rest:
        if len(neu) < ziel:
            gewaehlt = {FLEISCHSORTE.get(e["id"]) for e in neu}
            punkte = (rest[0]["quote"], rest[0]["siege"])
            gleich = [e for e in rest if (e["quote"], e["siege"]) == punkte]
            wahl = next((e for e in gleich if FLEISCHSORTE.get(e["id"]) not in gewaehlt), rest[0])
        else:
            wahl = rest[0]
        rest.remove(wahl)
        neu.append(wahl)
    return neu
DUELLE_PRO_PERSON = int(os.environ.get("DUELLE_PRO_PERSON", "25"))


def naechstes_duell(person, weiter=False):
    with LOCK:
        eigene_paare = {(a, b) for a, b in DB.execute("SELECT a, b FROM stimmen WHERE person = ?", (person,))}
        alle_paare = DB.execute("SELECT a, b FROM stimmen").fetchall()
    eigene = {r: 0 for r in REZEPT}
    gruppe = {r: 0 for r in REZEPT}
    for a, b in eigene_paare:
        if a in eigene and b in eigene:
            eigene[a] += 1
            eigene[b] += 1
    for a, b in alle_paare:
        if a in gruppe and b in gruppe:
            gruppe[a] += 1
            gruppe[b] += 1
    erledigt = len(eigene_paare)
    offen = [p for p in PAARE if p not in eigene_paare]
    antwort = {"erledigt": erledigt, "ziel": DUELLE_PRO_PERSON, "paare_total": len(PAARE),
               "alle_gesehen": not offen, "duell": None}
    if offen and (weiter or erledigt < DUELLE_PRO_PERSON):
        # Zuerst Rezepte, die diese Person selten gesehen hat, dann solche, die die Gruppe selten gesehen hat.
        paar = min(offen, key=lambda p: 3 * (eigene[p[0]] + eigene[p[1]]) + 0.3 * (gruppe[p[0]] + gruppe[p[1]])
                   + random.random() * 1.5)
        links, rechts = random.sample(paar, 2)
        antwort["duell"] = {"links": links, "rechts": rechts}
    return antwort


def rangliste(person=None):
    sql = "SELECT a, b, gewinner FROM stimmen WHERE gewinner IS NOT NULL"
    args = ()
    if person:
        sql += " AND person = ?"
        args = (person,)
    with LOCK:
        zeilen = DB.execute(sql, args).fetchall()
        teilnehmende = [p for (p,) in DB.execute("SELECT DISTINCT person FROM stimmen ORDER BY person")]
    siege = {r: 0 for r in REZEPT}
    duelle = {r: 0 for r in REZEPT}
    for a, b, g in zeilen:
        if a in duelle and b in duelle and g in (a, b):
            duelle[a] += 1
            duelle[b] += 1
            siege[g] += 1
    ergebnis = {}
    for kat in KATEGORIEN:
        liste = []
        for r in REZEPTE:
            if r["kategorie"] != kat:
                continue
            s, d = siege[r["id"]], duelle[r["id"]]
            # geglättete Siegquote: ein Rezept ohne Duelle steht bei 50 %
            liste.append({"id": r["id"], "siege": s, "duelle": d, "quote": (s + 1) / (d + 2)})
        liste.sort(key=lambda x: (-x["quote"], -x["siege"]))
        if kat == "Fleisch":
            liste = vielfalt_bei_gleichstand(liste, ZIEL[kat])
        for i, e in enumerate(liste):
            e["status"] = "vorne" if i < ZIEL[kat] and e["duelle"] else "drin"
        ergebnis[kat] = {"rezepte": liste, "ziel": ZIEL[kat]}
    return {"kategorien": ergebnis, "stimmen": len(zeilen), "teilnehmende": teilnehmende}


# ---------------------------------------------------------------- HTTP

def gueltige_person(name):
    if not isinstance(name, str):
        return None
    name = " ".join(name.split())
    return name if 1 <= len(name) <= 40 else None


class Handler(BaseHTTPRequestHandler):
    server_version = "Moenitindle/1.0"

    def log_message(self, fmt, *args):  # kurz und ohne IP-Adressen
        print(f"{self.command} {self.path.split('?')[0]} {args[1] if len(args) > 1 else ''}", flush=True)

    def sende(self, status, daten, typ="application/json; charset=utf-8", cache="no-store"):
        body = daten if isinstance(daten, bytes) else json.dumps(daten, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", typ)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", cache)
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(body)

    def json_body(self):
        laenge = int(self.headers.get("Content-Length") or 0)
        if laenge > 10_000:
            return None
        try:
            return json.loads(self.rfile.read(laenge) or b"{}")
        except ValueError:
            return None

    def do_GET(self):
        url = urlparse(self.path)
        q = {k: v[0] for k, v in parse_qs(url.query).items()}
        if url.path in ("/", "/index.html"):
            with open(os.path.join(APP_DIR, "static", "index.html"), "rb") as f:
                return self.sende(200, f.read(), "text/html; charset=utf-8")
        if url.path.startswith("/bilder/"):
            name = url.path[len("/bilder/"):]
            pfad = os.path.join(BILDER_DIR, name)
            if BILD_NAME.match(name) and os.path.isfile(pfad):
                with open(pfad, "rb") as f:
                    return self.sende(200, f.read(), BILD_TYPEN[os.path.splitext(name)[1]], "public, max-age=86400")
            return self.sende(404, {"fehler": "Bild nicht gefunden"})
        if url.path == "/api/start":
            return self.sende(200, {"rezepte": REZEPTE, "kategorien": KATEGORIEN, "ziel": ZIEL,
                                    "duelle_pro_person": DUELLE_PRO_PERSON,
                                    "paare_total": len(PAARE),
                                    "abstimmung_bis": ABSTIMMUNG_BIS.isoformat(),
                                    "abstimmung_offen": abstimmung_offen()})
        if url.path == "/api/duell":
            person = gueltige_person(q.get("person"))
            if not person:
                return self.sende(400, {"fehler": "Name fehlt"})
            return self.sende(200, naechstes_duell(person, weiter=q.get("weiter") == "1"))
        if url.path == "/api/rangliste":
            return self.sende(200, rangliste(gueltige_person(q.get("person"))))
        if url.path == "/manifest.webmanifest":   # für «Zum Home-Bildschirm»: dann ohne Browserleisten
            return self.sende(200, {
                "name": "Silvester-Mönitindle", "short_name": "Mönitindle", "start_url": "./",
                "display": "fullscreen", "orientation": "landscape",
                "background_color": "#17291d", "theme_color": "#17291d",
                "icons": [{"src": "bilder/rong-pu-meister.jpg", "sizes": "any", "type": "image/jpeg"}],
            }, "application/manifest+json; charset=utf-8")
        if url.path == "/api/gesund":
            return self.sende(200, {"ok": True})
        return self.sende(404, {"fehler": "Nicht gefunden"})

    def do_POST(self):
        url = urlparse(self.path)
        daten = self.json_body()
        if not isinstance(daten, dict):
            return self.sende(400, {"fehler": "Ungültige Anfrage"})
        person = gueltige_person(daten.get("person"))
        if not person:
            return self.sende(400, {"fehler": "Name fehlt"})

        if url.path in ("/api/stimme", "/api/rueckgaengig") and not abstimmung_offen():
            return self.sende(403, {"fehler": "Die Abstimmung ist geschlossen", "geschlossen": True})

        if url.path == "/api/stimme":
            x, y, gewinner = daten.get("links"), daten.get("rechts"), daten.get("gewinner")
            if x not in REZEPT or y not in REZEPT or x == y or REZEPT[x]["kategorie"] != REZEPT[y]["kategorie"]:
                return self.sende(400, {"fehler": "Ungültiges Duell"})
            if gewinner not in (x, y, None):
                return self.sende(400, {"fehler": "Ungültiger Gewinner"})
            a, b = sorted((x, y))
            with LOCK:
                DB.execute("INSERT OR REPLACE INTO stimmen (person, a, b, gewinner, zeit) VALUES (?, ?, ?, ?, ?)",
                           (person, a, b, gewinner, time.time()))
                DB.commit()
            return self.sende(200, {"ok": True})

        if url.path == "/api/rueckgaengig":
            with LOCK:
                zeile = DB.execute("SELECT id, a, b FROM stimmen WHERE person = ? ORDER BY zeit DESC, id DESC LIMIT 1",
                                   (person,)).fetchone()
                if zeile:
                    DB.execute("DELETE FROM stimmen WHERE id = ?", (zeile[0],))
                    DB.commit()
            if not zeile:
                return self.sende(200, {"duell": None})
            links, rechts = random.sample([zeile[1], zeile[2]], 2)
            return self.sende(200, {"duell": {"links": links, "rechts": rechts}})

        return self.sende(404, {"fehler": "Nicht gefunden"})


if __name__ == "__main__":
    print(f"Silvester-Mönitindle: {len(REZEPTE)} Rezepte, {len(PAARE)} mögliche Duelle, http://{HOST}:{PORT}/", flush=True)
    ThreadingHTTPServer((HOST, PORT), Handler).serve_forever()
