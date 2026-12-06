# Printer Buddy Lite

OpenCreator Plugin for the RISC-V core in the x2600, running with almost zero input from the main CPU.

> **Want the fully featured version with sharing and more features? Use [Printer Buddy](https://github.com/printer-buddy/printer-buddy).**

## Install

On the printer, install this repository with OpenCreator's plugin manager:

```sh
oc-plugin install https://github.com/FlashForge-C5-Modding-Group/printer-buddy-lite.git
```

Open **http://PRINTER-IP:7180/** after installation. The plugin starts automatically and restarts on boot.

### Tunneled printers

Install it on the printer, not the SBC: it runs on the printer's X2600. It finds the SBC's Moonraker by itself
(`oc-plugin moonraker --find`). If several tunneled printers are on the
network, pick this printer's SBC once with `oc-plugin moonraker --scan`. To use another Moonraker, set
`moonraker` in the settings yourself; it's left alone unless it points at the printer itself.

## Contents

- `c/sep_ai` — compiled native service and WebUI/photo API
- `models/` — X2600 firmware, integer network, and model metadata
- `webui/index.html` — browser interface
- `plugin/` — OpenCreator install, launch, and uninstall scripts
- `opencreator-plugin.json` — plugin manifest

Settings and captured photos are stored outside this repository in OpenCreator's plugin data directory.

### Camera

At every start the plugin finds the camera itself instead of using the snapshot address in Moonraker's webcam
settings, which often doesn't work from the printer (a relative `/webcam/` path, a `.local` name, or none). It
tries the printer's own camera (`http://127.0.0.1:8080`) and then the IP and port of each webcam's stream address,
with `/?action=snapshot` and `/snapshot`, and writes the first that answers to `camera_url`. If none answers,
`camera_url` is left as it is.

### Sending photos to the dataset

Photos go up under the Printer Buddy **pblc5** app: the plugin ships a pool of 50 registered
box IDs (`app-ids.csv`), installed into the plugin's data directory on first install, so
uploading works out of the box. The pool is shared by every C5 running this plugin, with a
server-side daily limit per box ID (50 photos) and per IP (200) — your printer's photos count
against the shared pool. To label photos as your own app instead, register one at Printer
Buddy's Discord (`/register-app name:yourapp`) and put the `id,key` lines from the returned
CSV in the plugin's data directory as `app-ids.csv` (it replaces the bundled pool, no restart
needed).

With `contribute` and `autosend` on, photos labelled automatically when a print ends are sent one in every
`autosend_every` (default 25; the count carries over between prints). The rest aren't sent. Photos you label
yourself are always sent.

### Crop

By default the full camera frame is scored, matching the model's calibration and evaluation. To exclude the door
frame or another unwanted area, set `crop_left`, `crop_right`, `crop_top` and `crop_bottom` to percentages of the
frame to cut off (default 0, 0, 0, 0). The remaining image is scaled to the model's input with pixel averaging.

### Zoomed second check

With `zoom_check` on (the default), every full-frame alert candidate gets a second inference on the center 75% of
the image. The alert counts only when the same failure class remains over the warning threshold in that closer view;
the lower of the two scores is used. This filters objects that look suspicious at full-frame scale and gives small
details a closer look. Clear frames need only one inference. The second look reuses the loaded model and its weights;
only the input pixels change. Set `zoom_pct` to change the center area (50-100 percent), or turn `zoom_check` off in
the WebUI to disable the extra inference.

### Warnings, pausing and print history

After `checks_in_a_row` checks at `threshold` or more, a warning goes to the printer's screen (M117) and the
Mainsail/Fluidd console (`RESPOND`). With `pause` on, the print is paused only when the score reaches `pause_at`
(default 0.8) for the same number of checks, once per print.

When a print ends, a summary (checks, highest score, warned/paused) goes to `data/prints.jsonl` (the last 30
prints) and shows under **Recent prints** in the WebUI.
