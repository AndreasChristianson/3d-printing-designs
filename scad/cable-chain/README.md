# Cable chain

Openable cable chains for the Kobra Max X gantry and Z axis, replacing the
old scaled "Chain link 55 degree angle" chains. The X chain is 45 mm wide
outside. The Z chain is 34 mm wide, as the old one: it runs between the
bed's X-min side and the Z extrusion's diagonal brace, so it's taller
instead (39 mm), for the same clear cross-section as a 45-wide one.

- `chain_link.scad`: the link and its snap-in bar (`chain = "x"` or `"z"`)
- `chain_ends.scad`: the end mounts (`x_bottom`, `x_toolhead`, `z_base`, `z_top`)

## Link counts

Each new chain matches its old chain's length, measured pivot to pivot
(number of links × pitch).

| Chain | Old chain               | Old length | New pitch | New links | New length |
|-------|-------------------------|------------|-----------|-----------|------------|
| X     | 15 × 25.5 mm (150%)     | 382.5 mm   | 32 mm     | **12**    | 384 mm     |
| Z     | 23 × 34 mm (200%)       | 782 mm     | 39 mm     | **20**    | 780 mm     |

Print one snap-in bar per link. Each chain has its own bar (`chain="x"`
or `"z"`). Print a spare link or two of each, plus spare bars: a snap leg
can crack when the bar is pried off.

The Z chain may be longer than it needs to be. To trim it, move Z to the
end of its travel where the gantry is farthest from the base. Any links
that still lie flat past the U-bend there are spare, and each one removed
takes 39 mm off. Then check the other end of the travel, where the chain
bunches up, to make sure the fold doesn't hit anything.

## Clear inside

| Chain | Old              | New                       |
|-------|------------------|---------------------------|
| X     | 16.5 × 13.7 mm   | 33 × 14 mm                |
| Z     | 22 × 18.2 mm     | 22 × 31 mm (682 mm²)      |

The Z link's tag carries only 5 characters of the SHA: 7 don't fit across
a 34 mm link (see `sha_len` in `scad/lib/provenance.scad`).

## Rendering

Commit first, then render with `scad/render.sh` so the provenance tag gets
the SHA. From this directory:

    ../render.sh chain_link.scad x_link.stl -D 'chain="x"' -D 'part="link_print"'
    ../render.sh chain_link.scad x_bar.stl -D 'chain="x"' -D 'part="bar"'
    ../render.sh chain_link.scad z_link.stl -D 'chain="z"' -D 'part="link_print"'
    ../render.sh chain_link.scad z_bar.stl -D 'chain="z"' -D 'part="bar"'
    ../render.sh chain_ends.scad z_base.stl -D 'end="z_base"'
    ../render.sh chain_ends.scad z_top.stl -D 'end="z_top"'

The STLs stay next to the .scad files and are gitignored.
