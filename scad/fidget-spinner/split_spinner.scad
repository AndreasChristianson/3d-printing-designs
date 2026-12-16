// split_spinner.scad
// Circular three-bearing spinner for 608s (22 x 8 x 7), split down the
// middle plane (Z = t / 2) into two identical 3.5 mm halves. Both halves
// print flat with the split face on the bed and the outer face up, so both
// sides of the assembled spinner carry 3D highs and lows with no supports
// and with only one Z-height filament change (or as two multi-part STLs).
//
// Around each bearing (hub and three outer bearings) and round the knurled
// rim the half is full height (3.5 mm, 7.0 mm assembled); between the
// bearings it steps down to a recessed valley with a raised swirl or
// ripple relief inside. The four press-fit 608 bearings bridge the split
// seam and hold the two halves aligned.
//
// Bores as name_spinner.scad (22.0 press fit, outer bearings 24 from the
// hub on an 80 mm disc), so finger_grip.scad fits the hub.
//
// Print: two copies of `half` (one filament change at z_color), OR load
// `low` and `high` together in Orca as a multi-part object (and print two
// sets). Glue optional on the flat split faces before pressing bearings.
//
//   openscad -D 'part="half"' -o split_spinner.stl      split_spinner.scad
//   openscad -D 'part="low"'  -o split_spinner.low.stl  split_spinner.scad
//   openscad -D 'part="high"' -o split_spinner.high.stl split_spinner.scad
//
// No provenance tag: no flat face is wide enough for one.
//
// part = "half" | "low" | "high" | "all" (both halves assembled, preview)
//
// Frame: one half with its split face at Z = 0, outer face at Z = t / 2.

part    = "all";
pattern = "swirl";   // "swirl" | "ripples"

// --- Bearings & disc (as name_spinner.scad) ---
t       = 7;       // assembled thickness (= the 608's width)
bore_d  = 22.0;    // 608 OD, press fit
bore_ch = 0.5;     // lead-in chamfer on the outer face only (seam stays flush)
arm     = 24;      // hub to outer bearings
r_out   = 40;      // 80 mm disc
ring    = 4.5;     // raised ring around each bore
rim_w   = 3.5;     // raised rim width (0 for lows open to the edge)
fillet  = 2.5;     // inside corner round where rings and rim meet

// --- Highs & lows (per half, Z = 0..half_t) ---
half_t  = t / 2;   // 3.5 mm
z_floor = 1.8;     // valley floor (3.6 mm solid web assembled)
z_rib   = 2.7;     // relief height inside the valleys
z_color = 2.0;     // colour split: <= z_color is "low", > z_color is "high"
high_ch = 0.7;     // 45-degree bevel on top of the raised rings and rim
rib_ch  = 0.4;     // 45-degree bevel on top of the valley relief
ch_step = 0.1;     // bevel steps: finer than a layer, prints as a slope

// --- Valley pattern ---
// "swirl": curved peppermint ribs radiating out from the hub
swirl_arms  = 12;   // multiple of 3 for 120-degree balance
swirl_red   = 0.45;
swirl_twist = 95;   // degrees across the disc radius
moat        = 1.2;  // channel between the relief and the raised walls

// "ripples": concentric stepped terrace bands inside each valley
ripple_pitch = 3.6;
ripple_band  = 1.8;

// --- Rim finish ---
edge_ch     = 0.8;   // outer rim chamfer on the outer face
seam_ch     = 0.2;   // tiny hairline chamfer at Z = 0 to hide seam lip
knurl       = true;
knurl_depth = 0.7;
knurl_n     = 120;
knurl_helix = 30;

$fn = 128;

bearing_angles = [90, 210, 330];

module bore_centers() {
    children();
    for (a = bearing_angles) rotate(a) translate([arm, 0]) children();
}

// --- 2D regions ---

// The full-height regions: bearing rings + optional outer rim, filleted
module highs_2d() {
    offset(r = -fillet) offset(delta = fillet) {
        bore_centers() circle(r = bore_d / 2 + ring);
        if (rim_w > 0)
            difference() { circle(r = r_out + 1); circle(r = r_out - rim_w); }
    }
}

// Swirl ribs across the disc
module swirl_rib() {
    r0 = bore_d / 2;
    r1 = r_out + 1;
    w  = 360 / swirl_arms * swirl_red;
    rs = [for (i = [0 : 48]) r0 + (r1 - r0) * i / 48];
    function th(r) = swirl_twist * (r - r0) / (r1 - r0);
    polygon(concat([for (r = rs) r * [cos(th(r)), sin(th(r))]],
                   [for (i = [48 : -1 : 0]) let (r = rs[i])
                        r * [cos(th(r) + w), sin(th(r) + w)]]));
}

module swirl_2d() {
    for (i = [0 : swirl_arms - 1]) rotate(i * 360 / swirl_arms) swirl_rib();
}

// Concentric ripples stepping inward from the valley walls
module ripples_2d() {
    for (d = [moat : ripple_pitch : 22])
        difference() {
            offset(delta = -d) difference() { circle(r = r_out); highs_2d(); }
            offset(delta = -(d + ripple_band)) difference() { circle(r = r_out); highs_2d(); }
        }
}

// Relief inside the valleys, separated from the high walls by a clean moat;
// pieces narrower than 1.4 mm (3 lines) dropped
module relief_2d() {
    offset(r = 0.7) offset(r = -0.7)
        difference() {
            if (pattern == "swirl") swirl_2d();
            else ripples_2d();
            offset(delta = moat) highs_2d();
        }
}

// --- Outer knurled blank (height half_t, symmetric across Z = 0) ---

module rim_blank_half() {
    rotate_extrude()
        polygon([[0, 0], [r_out - seam_ch, 0], [r_out, seam_ch],
                 [r_out, half_t - edge_ch], [r_out - edge_ch, half_t], [0, half_t]]);
}

module knurl_teeth_half(twist) {
    linear_extrude(half_t, twist = twist, slices = round(2 * half_t), convexity = 4)
        polygon([for (i = [0 : 2 * knurl_n - 1])
                     let (a = i * 180 / knurl_n,
                          r = i % 2 == 0 ? r_out + 0.01 : r_out - knurl_depth)
                     [r * cos(a), r * sin(a)]]);
}

// At Z = 0 (the split seam), tooth phase is 0, so two identical halves flipped
// back-to-back align tooth-for-tooth across the seam.
module disc_blank_half() {
    tw = (t * tan(knurl_helix) / r_out) * 180 / PI / 2;
    intersection() {
        rim_blank_half();
        if (knurl)
            union() {
                cylinder(r = r_out - knurl_depth, h = half_t);
                intersection() { knurl_teeth_half(tw); knurl_teeth_half(-tw); }
            }
    }
}

// --- Extruded bevelled 3D features ---

module bevel_extrude(z0, z1, ch) {
    n = round(ch / ch_step);
    translate([0, 0, z0]) linear_extrude(z1 - z0 - ch + 0.01, convexity = 8) children();
    for (i = [0 : n - 1])
        translate([0, 0, z1 - ch + i * ch_step - 0.01])
            linear_extrude(ch_step + 0.01, convexity = 8)
                offset(delta = -(i + 1) * ch_step) children();
}

// --- Half assembly ---

module bores_half() {
    bore_centers() {
        translate([0, 0, -0.01]) cylinder(d = bore_d, h = half_t + 0.02);
        // lead-in chamfer on the outer face (Z = half_t) only
        translate([0, 0, half_t - bore_ch])
            cylinder(d1 = bore_d, d2 = bore_d + 4 * bore_ch, h = 2 * bore_ch);
    }
}

// Solid half before cutting bores: base floor + raised highs + valley relief,
// all clipped cleanly to the outer knurled blank
module solid_half() {
    intersection() {
        disc_blank_half();
        union() {
            translate([0, 0, -0.01]) cylinder(r = r_out + 1, h = z_floor + 0.01);
            bevel_extrude(z_floor - 0.02, half_t, high_ch) highs_2d();
            bevel_extrude(z_floor - 0.02, z_rib,  rib_ch)  relief_2d();
        }
    }
}

module half() {
    difference() {
        solid_half();
        bores_half();
    }
}

module low_part() {
    intersection() {
        half();
        translate([0, 0, -0.01]) cylinder(r = r_out + 1, h = z_color + 0.01);
    }
}

module high_part() {
    difference() {
        half();
        translate([0, 0, -0.01]) cylinder(r = r_out + 1, h = z_color + 0.01);
    }
}

// --- Parts ---

if (part == "half") half();
if (part == "low")  low_part();
if (part == "high") high_part();
if (part == "all") {
    for (s = [1, -1])
        translate([0, 0, half_t]) scale([1, 1, s]) {
            color("Crimson") low_part();
            color("White")   high_part();
        }
}
