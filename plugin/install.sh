#!/bin/sh
# OpenCreator install/update: validate the bundled native service and create writable data directories.
set -e
HERE=$(cd "$(dirname "$0")/.." && pwd)
DATA="${OC_PLUGIN_DATA:-$HERE}"

# The native service runs on the printer's X2600, so on a tunneled install it goes on the
# printer, not the SBC.
if [ ! -d /usr/prog/PROGRAM ]; then
    echo "Printer Buddy Lite: install this on the printer itself (SoC or tunneled), not on the SBC" >&2
    exit 1
fi

for f in c/sep_ai webui/index.html models/pbai-x2600rv.bin models/printer-buddy-lite256.int8.bin models/int8.json; do
    [ -f "$HERE/$f" ] || { echo "Printer Buddy Lite: package file missing: $f" >&2; exit 1; }
done
BIN_DIR=/usr/data/opencreator/sep-ai
BIN="$BIN_DIR/c/sep_ai"
mkdir -p "$BIN_DIR/c"
cp "$HERE/c/sep_ai" "$BIN"
chmod 755 "$BIN"
ln -sfn "$HERE/webui" "$BIN_DIR/webui"
mkdir -p "$DATA/data/frames"

[ -f "$DATA/config.json" ] || cat > "$DATA/config.json" <<'JSON'
{
  "moonraker": "http://127.0.0.1:7125",
  "camera_url": "",
  "backend": "auto",
  "interval": 20,
  "threshold": 0.6,
  "checks_in_a_row": 3,
  "pause": false,
  "pause_at": 0.8,
  "card": true,
  "card_dir": "",
  "port": 7180,
  "photo_every": 15,
  "save_spaghetti_at": 0.4,
  "keep_frames": 40,
  "keep_alerts": 60,
  "contribute": false,
  "autosend": false,
  "autosend_every": 25,
  "crop_left": 0,
  "crop_right": 0,
  "crop_top": 0,
  "crop_bottom": 0,
  "zoom_check": true,
  "zoom_pct": 75,
  "skip_same": true,
  "same_eps": 2.0,
  "max_same_skips": 10,
  "adaptive_interval": true,
  "mid_factor": 2.0
}
JSON

# Seed the upload credentials: the repo ships a pool of app box IDs (the
# Printer Buddy /register-app CSV). Copied once, only when the data dir has
# none yet — a user's own app-ids.csv always wins and survives updates.
if [ -f "$HERE/app-ids.csv" ] && [ ! -f "$DATA/data/app-ids.csv" ]; then
    cp "$HERE/app-ids.csv" "$DATA/data/app-ids.csv"
    echo "Printer Buddy Lite: upload ID pool installed (app pblc5)"
fi

# Keep every payload/data file readable and writable, directories traversable,
# and every script or native entry point executable.
chmod -R a+rwX "$HERE" "$DATA"
chmod a+rwx "$HERE/plugin/"*.sh

echo "Printer Buddy Lite: web page on port 7180"
