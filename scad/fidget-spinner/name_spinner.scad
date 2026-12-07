// name_spinner.scad
// Tri-spinner for 608 bearings (22 x 8 x 7), its outline a full disc: the
// gaps between the arms of a standard spinner are filled, and each one
// carries a name inlaid in a second color, on both faces. Behind each name
// a window through the disc saves material where nothing is held.
//
// Layout and fits are measured from "Fidget Tri-Spinner Knurled 608
// Bearing" by idnarbjm (thingiverse.com/thing:1842914, Fidget_V1b.STL):
// 7 thick, 22.0 press-fit bores, outer bearings 24 from the hub, arms 16 in
// radius (so the disc is 40), knurled rim ~0.7 deep. Bearings go in with a
// block of wood and a hammer, as on the original.
//
// Print: flat, either face down. The names are inlays flush in both faces,
// each reading right from its own side, the same name in the same gap on
// both; only the first and last few layers swap filament. The bed face
// gets the crisper text.
//
// Two parts for two filaments: render each and load both in Orca as one
// multi-part object ("load as a single object with multiple parts"):
//   openscad -D 'part="body"'  -o name_spinner.stl       name_spinner.scad
//   openscad -D 'part="names"' -o name_spinner.names.stl name_spinner.scad
//
// part = "body" | "names" | "all" (preview) | "clash" (the names against
//        the bores' walls, the rim and the windows' walls: should be empty)
//
// Frame: Z up, the bottom face at Z = 0. Angles are seen from +Z.

part = "all";

// --- Spinner ---
t        = 7;      // = the 608's width
bore_d   = 22.0;   // 608 OD, press fit (the original's 22.0)
bore_ch  = 0.5;    // lead-in chamfer at both faces
arm      = 24;     // hub to outer bearing
r_out    = 40;     // rim, at the knurl tips (arm + the original's 16 lobe)
edge_ch  = 1.0;    // rim chamfer, top and bottom

// --- Knurl (diamond, round the rim) ---
knurl       = true;
knurl_depth = 0.7;
knurl_n     = 120;   // teeth: ~2.1 mm pitch at the rim
knurl_helix = 30;    // degrees off the axis

// --- Names ---
names     = ["EJ", "Shelina", "Emery"];
font      = "Avenir Next:style=Heavy";   // strokes ~0.18 x size
name_size = 6.8;     // cap height ~ size; the largest that clears at name_r
name_r    = 30.0;    // baseline radius, mid of the 29.8..30.2 that fits 6.8
name_desc = 0.35;    // descender depth (the y), per unit of size
inlay     = 0.6;     // 3 layers at 0.2; 0.8 for light text on a dark body
wall      = 2.0;     // min body between a name and a bore or a window
rim_keep  = 2.0;     // min body between a name and the rim (knurl + chamfer)

// --- Windows ---
windows   = true;
ring      = 3.0;     // body round each bore
rim_w     = 3.5;     // body inside the rim (knurl + ~2.8 solid)
win_round = 2.5;     // corner radius; drops any window narrower than 2x this
win_ch    = 0.8;     // chamfer on the window edges, both faces

$fn = 128;

bearing_angles = [90, 210, 330];
name_angles    = [30, 150, 270];   // the gaps between the arms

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

module disc() {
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

module bore_centers() {
    children();
    for (a = bearing_angles) rotate(a) translate([arm, 0]) children();
}

// --- Names ---

function substr(s, n) = n <= 0 ? "" : chr([for (i = [0 : n - 1]) ord(s[i])]);
function adv(s) = textmetrics(s, size = name_size, font = font).advance.x;

// One name along an arc at angle g, tops outward, reading left to right
// from +Z. Each glyph is placed at the middle of its own advance, measured on
// the prefix so the font's kerning holds.
module arc_name(s, g) {
    total = adv(s);
    for (i = [0 : len(s) - 1]) {
        x0 = adv(substr(s, i));
        w  = adv(substr(s, i + 1)) - x0;
        a  = g + (total / 2 - (x0 + w / 2)) / name_r * 180 / PI;
        rotate(a) translate([name_r, 0]) rotate(-90)
            translate([-w / 2, 0]) text(s[i], size = name_size, font = font);
    }
}

// The names as read from above, and as read from below: mirrored, each in
// the same gap as on top.
module top_names_2d() {
    for (i = [0 : len(names) - 1]) arc_name(names[i], name_angles[i]);
}
module bottom_names_2d() {
    mirror([1, 0, 0])
        for (i = [0 : len(names) - 1]) arc_name(names[i], 180 - name_angles[i]);
}

module names_3d() {
    translate([0, 0, -0.01]) linear_extrude(inlay + 0.01) bottom_names_2d();
    translate([0, 0, t - inlay]) linear_extrude(inlay + 0.01) top_names_2d();
}

// The band the longest name takes on either face, widened by wall: the
// windows stay out of it. Every gap gets the same band, so the three
// windows match and the spinner stays balanced. Its inner edge clears the
// descenders.
module name_band_2d(g) {
    half = (max([for (s = names) adv(s)]) / 2 + wall) / name_r * 180 / PI;
    r0 = name_r - name_desc * name_size - wall;
    intersection() {
        difference() { circle(r = r_out + 1); circle(r = r0); }
        rotate(g - half)
            polygon([[0, 0], for (a = [0 : 2 : 2 * half]) 2 * r_out * [cos(a), sin(a)],
                     2 * r_out * [cos(2 * half), sin(2 * half)]]);
    }
}

// Where the names may not go: the rim and the walls round the bores.
module keepout_2d() {
    difference() { circle(r = r_out + 1); circle(r = r_out - rim_keep); }
    bore_centers() circle(d = bore_d + 2 * wall);
}

// --- Windows ---

// What holds nothing: inside the rim band, off the rings round the bores,
// out of the name bands. Corners rounded both ways, slivers dropped.
module windows_2d() {
    offset(r = -win_round) offset(delta = win_round)
    offset(r = win_round) offset(delta = -win_round)
        difference() {
            circle(r = r_out - rim_w);
            bore_centers() circle(d = bore_d + 2 * ring);
            for (g = name_angles) name_band_2d(g);
        }
}

// A window cut through the disc, its edges chamfered win_ch at both faces.
module window_cut() {
    translate([0, 0, -0.01]) linear_extrude(t + 0.02) windows_2d();
    for (z = [0, t]) translate([0, 0, z]) mirror([0, 0, z == 0 ? 0 : 1])
        minkowski() {
            translate([0, 0, -0.01]) linear_extrude(0.01) windows_2d();
            cylinder(r1 = win_ch, r2 = 0, h = win_ch, $fn = 16);
        }
}

module body() {
    difference() {
        disc();
        bore_centers() bore();
        if (windows) window_cut();
        names_3d();
    }
}

// --- Parts ---

if (part == "body") body();
if (part == "names") names_3d();
if (part == "all") {
    color("SteelBlue") body();
    color("White") names_3d();
}
if (part == "clash")
    intersection() {
        union() { top_names_2d(); bottom_names_2d(); }
        union() { keepout_2d(); if (windows) offset(r = wall) windows_2d(); }
    }
