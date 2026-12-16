// candy_cane_spinner.scad
// Seven-bearing disc spinner for 608s (22 x 8 x 7): the hub, three inner
// bearings round it, and three outer bearings staggered between them,
// further out. Solid, no windows: the heavier, the longer it spins. Candy
// stripes swirl out from the centre bearing to the rim, so the swirl winds
// in or out as it spins; they run right up to every bearing. The
// bearings repeat every 120 degrees and the stripes every 360 / arms, so it
// balances like any tri-spinner (the stripes are the same plastic, flush).
//
// layout = "seven" (the above, 114 across) | "hub" (the same disc on the
// centre bearing alone) | "tri" (80 across, the hub and three bearings 5 in
// from the rim: name_spinner.scad's 24 from the hub) | "classic" (tri's
// bearings in a traditional three-lobed body: each lobe rim wide round its
// bearing, the edge swooping in between them, smooth). Render non-default
// layouts with -D 'layout="<name>"' and _<name> in the file names.
//
// Bores as name_spinner.scad (22.0 press fit), so finger_grip.scad fits its
// hub. Bearings go in with a block of wood and a hammer.
//
// Print: flat, no supports. Three parts, for up to three filaments: the
// faces white, the stripes red, and the core, the middle past the stripes'
// depth on both sides, a third colour that shows round the edge and in the
// bores. Load all three in Orca as one multi-part object; give the core the
// faces' filament for a two-colour print. The core costs one filament change
// on the way in and one on the way out.
//   openscad -D 'part="body"'    -o candy_cane_spinner.stl         candy_cane_spinner.scad
//   openscad -D 'part="stripes"' -o candy_cane_spinner.stripes.stl candy_cane_spinner.scad
//   openscad -D 'part="core"'    -o candy_cane_spinner.core.stl    candy_cane_spinner.scad
// stripes = "faces" inlays them inlay deep in both faces: only those layers
// (6 at 0.2) change filament. "through" runs them through the whole
// thickness, so the rim's side is striped too, at a filament change every
// layer.
//
// No provenance tag: the stripes leave no white face wide enough for one.
//
// part = "body" (the faces) | "stripes" | "core" | "all" (preview)
//
// Frame: Z up, the bottom face at Z = 0. Angles are seen from +Z.

part   = "all";
layout = "seven";   // "seven" | "hub" | "tri" | "classic"

// --- Bearings ---
t       = 7;      // = the 608's width
bore_d  = 22.0;   // 608 OD, press fit
bore_ch = 0.5;    // lead-in chamfer at both faces
hub_gap = 5;      // hub bore to each inner bore, edge to edge

// --- Stripes ---
stripes = "faces";  // "faces" | "through"
inlay   = 0.6;      // 3 layers at 0.2
arms    = 10;       // red stripes, and as many white between
red     = 0.5;      // of each red + white pair
twist   = 120;      // degrees each stripe winds round, hub bore to rim

// --- Disc ---
r_out   = layout == "tri" || layout == "classic" ? 40 : 57;   // the disc
rim     = 5;      // outer bores to the rim, edge to edge
edge_ch = 1.0;    // rim chamfer, top and bottom

// --- Lobes ("classic") ---
lobed   = layout == "classic";
swoop   = 14;     // radius of the edge's swoop in between two lobes
ch_step = 0.1;    // the chamfer's steps on the lobed edge: finer than any
                  // layer, so it prints as a slope

// --- Knurl (diamond, round the rim), as name_spinner.scad ---
knurl       = !lobed;   // the lobed edge stays smooth
knurl_depth = 0.7;
knurl_pitch = 2.1;   // at the rim
knurl_helix = 30;    // degrees off the axis
knurl_n     = round(2 * PI * r_out / knurl_pitch);   // teeth

$fn = 128;

inner_angles = [90, 210, 330];
outer_angles = [30, 150, 270];

inner_r = bore_d + hub_gap;              // hub to the inner bearings
outer_r = r_out - rim - bore_d / 2;      // hub to the outer bearings

centers = concat([[0, 0]],
                 layout == "seven" ? [for (a = inner_angles) inner_r * [cos(a), sin(a)]] : [],
                 layout == "hub" ? [] : [for (a = outer_angles) outer_r * [cos(a), sin(a)]]);

echo(str(layout, ": disc ", 2 * r_out, " across; bearings at ",
         [for (c = centers) norm(c)]));

// --- Stripes ---

// One red stripe of the swirl: between two Archimedean spirals, from the
// hub bore out past the rim (it runs over the chamfer), winding twist
// degrees on the way.
module swirl_stripe() {
    r0 = bore_d / 2 - 0.5;
    r1 = r_out + 1;
    w  = 360 / arms * red;
    rs = [for (i = [0 : 60]) r0 + (r1 - r0) * i / 60];
    function th(r) = twist * (r - r0) / (r1 - r0);
    polygon(concat([for (r = rs) r * [cos(th(r)), sin(th(r))]],
                   [for (i = [60 : -1 : 0]) let (r = rs[i])
                        r * [cos(th(r) + w), sin(th(r) + w)]]));
}

// the swirl, uncut: the bores cut it in 3D, so it runs right up to them
module stripes_2d() {
    for (i = [0 : arms - 1]) rotate(i * 360 / arms) swirl_stripe();
}

// --- Body ---

module rim_blank() {
    rotate_extrude()
        polygon([[0, 0], [r_out - edge_ch, 0], [r_out, edge_ch],
                 [r_out, t - edge_ch], [r_out - edge_ch, t], [0, t]]);
}

module knurl_teeth(twist) {
    linear_extrude(t, twist = twist, slices = 2 * t, convexity = 4)
        polygon([for (i = [0 : 2 * knurl_n - 1])
                     let (a = i * 180 / knurl_n,
                          r = i % 2 == 0 ? r_out + 0.01 : r_out - knurl_depth)
                     [r * cos(a), r * sin(a)]]);
}

// the lobed outline: a lobe rim wide round each outer bore and the hub,
// the edge between two lobes swooping in round a circle of radius swoop
module lobes_2d() {
    offset(r = -swoop) offset(delta = swoop)
        for (c = centers) translate(c) circle(r = bore_d / 2 + rim);
}

// the lobed outline extruded, its edge chamfered 45 degrees at both faces
// in ch_step steps (a minkowski with a double cone takes minutes)
module lobed_slab() {
    n = round(edge_ch / ch_step);
    translate([0, 0, edge_ch]) linear_extrude(t - 2 * edge_ch, convexity = 4) lobes_2d();
    // each step overlaps the next one in by 0.01, the faces stay at 0 and t
    for (i = [0 : n - 1], z = [i * ch_step, t - (i + 1) * ch_step - 0.01])
        translate([0, 0, z]) linear_extrude(ch_step + 0.01, convexity = 4)
            offset(delta = -(n - i) * ch_step) lobes_2d();
}

module disc() {
    if (lobed) lobed_slab();
    else knurled_disc();
}

// the blank, its rim knurled (if knurl): two opposite helixes of teeth,
// crossed
module knurled_disc() {
    // twist that leans the teeth knurl_helix off the axis at the rim
    tw = (t * tan(knurl_helix) / r_out) * 180 / PI;
    intersection() {
        rim_blank();
        if (knurl)
            union() {
                cylinder(r = r_out - knurl_depth, h = t);
                intersection() { knurl_teeth(tw); knurl_teeth(-tw); }
            }
    }
}

module bore() {
    translate([0, 0, -0.01]) cylinder(d = bore_d, h = t + 0.02);
    // 45-degree lead-ins, bore_ch wide at each face
    translate([0, 0, -bore_ch]) cylinder(d1 = bore_d + 4 * bore_ch, d2 = bore_d, h = 2 * bore_ch);
    translate([0, 0, t - bore_ch]) cylinder(d1 = bore_d, d2 = bore_d + 4 * bore_ch, h = 2 * bore_ch);
}

module bores() { for (c = centers) translate(c) bore(); }

// the stripes' volume, before it's cut to the disc
module stripe_prisms() {
    if (stripes == "through")
        translate([0, 0, -0.01]) linear_extrude(t + 0.02, convexity = 8) stripes_2d();
    else
        for (z = [-0.01, t - inlay])
            translate([0, 0, z]) linear_extrude(inlay + 0.01, convexity = 8) stripes_2d();
}

module stripes_3d() {
    difference() {
        intersection() { disc(); stripe_prisms(); }
        bores();
    }
}

// everything between the faces' inlay layers
module core_zone() {
    translate([0, 0, inlay]) cylinder(r = r_out + 1, h = t - 2 * inlay);
}

// the white: disc less the bores and the stripes
module white() {
    difference() {
        disc();
        bores();
        stripe_prisms();
    }
}

module body() { difference() { white(); core_zone(); } }
module core() { intersection() { white(); core_zone(); } }

// --- Parts ---

if (part == "body") body();
if (part == "stripes") stripes_3d();
if (part == "core") core();
if (part == "all") {
    color("White") body();
    color("Red") stripes_3d();
    color("ForestGreen") core();
}
