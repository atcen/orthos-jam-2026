# Orthos Jam 2026

Godot 4.7 (GDScript) Web-Gerüst für die GameDev.tv Holiday Jam 2026. Noch ohne Spielinhalt.

- Web-Build: `bash tools/export_web.sh` → `build/web/index.html`, `build/orthos-jam-2026-web.zip` (single-threaded, läuft auf itch.io ohne SharedArrayBuffer)
- Browser-Test: `tools/test_web.mjs` (Playwright, siehe Kopfzeile)
- Steuerung: Maus, Tastatur, Controller; Esc/P/Start = Pause, F = Vollbild, M = Ton
- Autoload `Game` (scripts/game.gd): Audio-Unlock nach erster Eingabe, Mute, Vollbild, Pause

KI-Nutzung (Code mit Claude) wird auf der itch.io-Seite angegeben.
