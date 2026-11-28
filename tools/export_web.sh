#!/usr/bin/env bash
# Baut build/web/index.html und build/lost-property-night-shift-web.zip (itch.io: "This file will be played in the browser").
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
source "${TOOLS_ENV:-/paperclip/instances/default/workspaces/1ab73c2f-eae3-40fa-83aa-f8559f86af5e/tools/env.sh}"
cd "$ROOT"
rm -rf build/web && mkdir -p build/web
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
"$GODOT" --headless --path . --export-release Web build/web/index.html
rm -f build/lost-property-night-shift-web.zip
python3 -I -c "import shutil;shutil.make_archive(\"build/lost-property-night-shift-web\",\"zip\",\"build/web\")"
ls -lh build/web build/lost-property-night-shift-web.zip
