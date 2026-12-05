# tools

## Overview

Developer scripts that are not part of the app build. `noalpha.swift` removes
the alpha channel from PNGs in place (App Store Connect rejects screenshots with
one; `AppStore/screenshots.sh` runs it: `swift tools/noalpha.swift <png>...`).
`make_icon.py` draws the Sola Scanner app icon: a slim white line drawing (a
page with three text lines inside the four corner brackets of a scan frame) on
the brand color. One line ends in a fern spiral (fiddlehead), the shared mark of
the Sola apps.

## Interface

- `python3 tools/make_icon.py`: takes no arguments. It renders the icon for every
  path in `OUTS` [make_icon.py:`__main__`].
- `render(motif, background, out, size=1024)`: draws the polylines from a `Pen`
  and saves a PNG [make_icon.py:render].
- `motif(p)`: the icon drawing, in 1024 × 1024 coordinates [make_icon.py:motif].
- `Pen`: collects polylines. Its methods `move`, `line`, `curve` (cubic Bézier),
  `quad` (quadratic Bézier), `close` and `spiral` (fern spiral) return `self`, so
  calls chain [make_icon.py:Pen].
- `heading(dx, dy)`: a helper that returns a direction in degrees. Nothing in the
  file calls it [make_icon.py:heading].
- Constants:
  - `BRAND = '#0B8A7E'`: background (petrol).
  - `INK = '#FFFFFF'`: line color.
  - `SW = 30`: stroke width on the 1024 canvas.
  - `SS = 4`: supersampling factor.
  - `ROOT`: the repository root.
  - `OUTS`: the output paths.

  [make_icon.py:constants]
- Dependency: Pillow (`PIL.Image`, `PIL.ImageDraw`).

## Invariants

- The output is a 1024 × 1024 RGB image with no alpha channel ("kein Alpha
  erlaubt"). iOS rounds the corners itself
  [make_icon.py:render `Image.new('RGB', ...)`].
- `AppIcon.appiconset/Contents.json` expects exactly one universal 1024 × 1024
  image named `icon-1024.png`. `OUTS` and the default `size` must keep matching
  it [../SolaScanner/Assets.xcassets/AppIcon.appiconset/Contents.json].
- The drawing is made at `size * SS` and scaled down with LANCZOS. Each segment
  is drawn on its own, with round joints, because Pillow's `joint='curve'` frays
  on thick lines [make_icon.py:render].

## Side Effects

- Overwrites `SolaScanner/Assets.xcassets/AppIcon.appiconset/icon-1024.png`
  without asking or making a backup [make_icon.py:OUTS, render].
- Prints `Icon geschrieben nach <path>` to stdout for each icon it writes
  [make_icon.py:render].
- Does not change `Contents.json`.

## Verification

- Run: `python3 tools/make_icon.py`, then check that `git diff --stat` shows a
  change only to `icon-1024.png`.
