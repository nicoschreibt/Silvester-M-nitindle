# Silvester Mönitindle

Chinesisch-taiwanesisches Silvestermenü mit den Silvesterkochfreunden. Hier liegt der Stand der Abstimmung als Grundlage für die weitere Planung.

## Inhalt

| Datei | Inhalt |
|---|---|
| `README.md` | Diese Beschreibung |
| `rezepte.csv` | Alle Rezepte mit mindestens einer Stimme (31 von 39), sortiert nach Stimmen |
| `rezepte.md` | Dieselben Rezepte mit vollständigem Text (Zutaten, Zubereitung) |
| `app/` | Die Swipe-App (Python-Server und Handy-Seite) |
| `deploy/` | Installations- und Löschskript für Ubuntu |

Stand der Abstimmung: 20.12.2026, 4 Personen (Bästulongo, Lisa, Nico, Olga).

## Spalten in `rezepte.csv`

- `id`: Kennung aus der Abstimmung (`f` Fleisch, `s` Fisch, `t` Tofu, `g` Gemüse)
- `kategorie`: Fleisch, Fisch, Tofu oder Gemüse
- `rezept`: Name des Rezepts
- `stimmen`: Anzahl der Personen, die das Rezept gewählt haben
- `abstimmende`: Namen dieser Personen
- `aktiv_min`, `passiv_min`: grob geschätzte aktive und passive Zeit in Minuten
- `schaerfe_1_bis_4`, `schaerfe`: geschätzte Schärfe (1 mild, 2 leicht scharf, 3 scharf, 4 sehr scharf), abgeleitet aus den Chili-Zutaten, nicht aus den Büchern
- `schwer_erhaeltlich`: Zutaten, die in der Schweiz schwer zu bekommen sind (leer, wenn unproblematisch)
- `anpreisung`: ein kurzer, begeisterter Satz zum Rezept, den die App auf der Karte zeigt

Die Datei ist UTF-8 (mit BOM, damit Excel die Umlaute und chinesischen Zeichen richtig öffnet).

## Quellen

Die Rezepte stammen aus Fuchsia Dunlops Hunan-Kochbuch und «The Food of Taiwan». Die vollständigen Rezepttexte stehen im Claude-Dokument «Rezepte aus dem Kochbuch».

- Abstimmungsseite: https://claude.ai/artifact/R6yt37dcmZ4Shf9Jk6W6Jv
- Rezeptdokument: https://claude.ai/artifact/BmeRwQvu9pkCcsrHPCAKN4

## Die App: Rezept-Duelle

Auf dem Handy erscheinen immer zwei Rezepte derselben Kategorie nebeneinander. Wer die Karte nach links wischt, wählt das linke Rezept, nach rechts das rechte. Rong Pu, der alte Meister unten links, erklärt das beim ersten Mal. Das Design folgt `vis/cd/corporate-design.md` (Werbeplakat Shanghai um 1900). «↶ Zurück» nimmt die letzte Wahl zurück. Jedes Rezept lässt sich mit «Rezept ansehen» vollständig lesen. Die Rangliste zeigt pro Kategorie, wie oft ein Rezept seine Duelle gewonnen hat, für alle zusammen oder nur für die eigenen Entscheidungen.

Ziel ist das Silvestermenü: **2 Fleisch, 1 Fisch, 1 Tofu und 2 Gemüse**. Die Stimmen aller Personen zählen zusammen. Ein Rezept scheidet aus, sobald es 2 Duelle verloren hat. Sind in einer Kategorie nur noch so viele Rezepte übrig, wie das Menü braucht, ist sie entschieden und es gibt dort keine Duelle mehr. Sind alle vier Kategorien entschieden, zeigt die App allen das fertige Menü. Für die ganze Gruppe braucht das rund 50 Duelle. Ziel und Regel stehen oben in `app/server.py` (`ZIEL`, `NIEDERLAGEN_BIS_AUS`).

Lokal starten (Python 3, keine weiteren Pakete):

```
python3 app/server.py      # dann http://localhost:8080
```

## Installation auf dem Ubuntu-Server

```
git clone <repo-url> silvester-moenitindle
cd silvester-moenitindle
sudo ./deploy/install.sh
```

Das Skript installiert bei Bedarf `python3`, `cron` und `tzdata`, kopiert die App nach `/opt/silvester-moenitindle`, legt die Datenbank in `/var/lib/silvester-moenitindle` an und startet den systemd-Dienst `silvester-moenitindle` auf Port 8080 (anderer Port: `sudo PORT=8000 ./deploy/install.sh`).

### Automatische Löschung am 1. Januar 2027

Das Skript legt den Cronjob `/etc/cron.d/silvester-moenitindle-loeschen` an. Am **1. Januar 2027 um 00:01 Uhr Schweizer Zeit** entfernt er Dienst, App, Abstimmungsdaten, Systembenutzer, das geklonte Repo, den Cronjob selbst und das Löschskript. Läuft der Server in einer anderen Zeitzone (z. B. UTC), rechnet das Skript die Uhrzeit um. Weil cron kein Jahr kennt, prüft das Löschskript zusätzlich das Datum. Protokoll: `/var/log/silvester-moenitindle-loeschen.log`.

Früher löschen: `sudo silvester-moenitindle-entfernen`
