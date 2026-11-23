# AI agent instructions — 3d-printing-designs repo

Guidance for any AI coding agent or assistant working in this repo, independent of
model or harness. CAD sources (OpenSCAD) and model files for 3D-printed parts. Slicer
profiles and printer configs live in the sibling repo
[3d-printing](https://github.com/AndreasChristianson/3d-printing).

## Repo layout

- `scad/` — OpenSCAD part sources, one directory per project; `scad/lib/` is shared.
  Rendered `*.stl`/`*.png` under `scad/` are git-ignored; the `.scad` files are the
  source of truth.
- `models/` — downloaded or third-party STL/3MF files (stored in git-LFS).
- `docs/` — reference notes.

## SCAD parts: provenance tags

Functional parts that have room for it carry a provenance tag: the `.scad` file name
(shown without the `.scad`) and the git SHA it was rendered from, plus the repo path and
the repo when there's room. That way a part found years later can be traced back to its
pattern.

- `include <../lib/provenance.scad>` and wrap the part:
  `with_provenance() { part(); translate(...) provenance(w = ..., h = ...); }`.
  `provenance()` fits the text to the w × h area and **stops the render** if file + SHA
  can't reach `prov_min_stroke` (3 extrusion lines, 1.35 mm). Text with thinner
  strokes prints lumpy or as one wiggly bead (glowbox v0/v1 tags, 2026-11). The path,
  and then the repo, go on only if the text still reaches `prov_extra_stroke` (4 lines,
  1.8 mm). A part with one pattern in the repo can set `prov_fields = "sha"` after the
  include to tag the SHA alone (`scad/cable-chain/chain_link.scad`).
- Prefer `inlay`: flush in a flat face that prints down on the bed. The first layers
  give the crispest text. `emboss` (the lib default) is raised on a face that prints
  facing up. Where that face must stay flush, raise the text from a shallow pocket
  floor, keeping its top ~0.2 mm below the face (see `rail()` in
  `scad/glowbox-drive-bay/drive_bay.scad`). Don't put a face down just for the tag if
  that makes other features bridge or overhang.
- The tag is a separate part for a second filament. Load both STLs in Orca as one
  multi-part object, and give them the same filament to skip the swaps.
- Font: `prov_font`, monospace, default JetBrains Mono ExtraBold. A new font needs a row
  in `prov_fonts`; measure it with `scad/lib/font_metrics.sh`. The SHA is always caps;
  the rest goes caps when the stroke is under `prov_upper_below` (`prov_upper`).
- Render with `scad/render.sh path/to/part.scad [out.stl]`. It fills in the path and SHA
  and writes `out.stl` plus `out.tag.stl`. **Commit before rendering** for print:
  uncommitted changes get a `+` on the SHA, and a plain `openscad -o` render shows the
  placeholder `NOSHA`.
