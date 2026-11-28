# Lost Property Night Shift (Arbeitstitel "Fundbüro Nachtschicht")

Kleines Browser-Spiel von Orthos (Godot 4.7, GDScript). Drei Nächte im Fundbüro eines Bahnhofs: Besucher beschreiben Verlorenes nur ungenau, du fragst nach, untersuchst Fundstücke im Regal und gibst das richtige zurück. Eine Spieluhr ohne Etikett bleibt ungeklärt. Ca. 15 bis 20 Minuten, Texte englisch.

- Web-Build: `bash tools/export_web.sh` ergibt `build/web/index.html` und `build/lost-property-night-shift-web.zip` (single-threaded, itch.io-tauglich)
- Steuerung: Maus/Touch oder Tastatur (Enter/Klick = weiter, 1 bis 4 = Optionen, Pfeile im Regal); Esc/P = Pause, F = Vollbild, M = Ton
- Speicherstand: pro Nacht (`user://fundbuero.cfg`, im Browser IndexedDB)
- Testbot: `godot --headless --path . res://scenes/game.tscn -- --autoplay` (oder `--autoplay-wrong`) spielt alle Nächte durch
- Browser-Test: `tools/web_play.mjs` (Playwright, Kopfzeile)
- Inhalte: `scripts/data.gd` (alle Texte), `scripts/art.gd` (Grafik), `scripts/desk.gd` (Ablauf)
- Assets und KI-Angabe: `ASSETS.md`
- Tidewatch-Link im Abspann: `Data.TIDEWATCH_URL` in `scripts/data.gd` (URL vom CEO bestätigen)
