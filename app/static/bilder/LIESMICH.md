# Rezeptbilder

Fotos für die Karten. Dateiname = ID des Rezepts aus `rezepte.csv`, zum Beispiel `f12.jpg` oder `g12.webp`.
Erlaubt sind `.jpg`, `.jpeg`, `.png` und `.webp`. Querformat, etwa 800 × 500 Pixel, reicht völlig.

Fehlt ein Foto, zeigt die App ein Emoji-Bild. Nach dem Hinzufügen den Dienst neu starten
(auf dem Server: `sudo ./deploy/install.sh` nochmals ausführen).

## Quellen

Nur Fotos verwenden, die wir verwenden dürfen: eigene Fotos oder Bilder mit freier Lizenz (z. B. Creative Commons von Flickr oder Wikimedia Commons). Für jedes fremde Foto die Quelle in `quellen.json` eintragen; die App zeigt sie im Rezeptblatt unter dem Bild an.

- `f12.jpg`: https://www.flickr.com/photo.gne?id=4393337926 (über Openverse gefunden)
- `f9.jpg`: https://www.flickr.com/photo.gne?id=4252346825 (über Openverse gefunden)
