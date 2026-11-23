# 3d-printing-designs

CAD sources and model files for 3D-printed parts.

```
scad/     # OpenSCAD part sources, one dir per project (shared code in scad/lib/)
models/   # downloaded/third-party STL and 3MF files (git-LFS)
docs/     # reference notes
```

Render a part with `scad/render.sh path/to/part.scad [out.stl]`. It stamps the file name
and git SHA into the part (see `ai/ai-instructions.md`). Commit before rendering for
print.

Printer configs and OrcaSlicer profiles live in
[3d-printing](https://github.com/AndreasChristianson/3d-printing).

`models/` holds third-party designs; each remains under its original author's license.
