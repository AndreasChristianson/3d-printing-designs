// chain_link.scad
// Openable cable-chain link for the Kobra Max X gantry and Z chains.
//
// Replaces the "Chain link 55 degree angle" link, printed at 200% for the
// Z chain and 150% for the X chain. The size comes from `chain`:
//   "z": 34 mm wide outside, as the old 200% link: it runs between the
//        bed's X-min side and the Z extrusion's diagonal brace, so it can't
//        get wider. It's taller instead: 39 mm, so 22 x 31 mm clear inside
//        (682 mm^2, the 680 of the 45-wide 33 x 20.6 version it replaces).
//        The pitch grew with it, 34 -> 39, at the old 55 deg max bend, so
//        the inside of the bend keeps its radius (22.7 at the link's face,
//        was 22.5) and the link keeps its proportions; the U is ~21 mm
//        bigger outside (123 vs 102).
//   "x": 45 mm wide, 33 mm clear inside. 32 mm pitch, 22 mm tall, 60 deg:
//        folds 180 deg in ~78 mm outside, like the old 150% X chain
//        (76.7), with 14 mm clear inside.
// Straight, the X chain stops 1.05 deg short of flat, bowed toward the
// inside of the bend, so the plastic's give lets its self-supporting run
// settle flat instead of sagging. The Z chain hangs, so it stops at a true
// 180 deg.
//
// One crossbar per link is a separate snap-in bar (bar()): pry it off with
// a screwdriver, lay the wires in, press it back. It spans the full width;
// its two barbed legs run down recesses in the side plates' OUTSIDE faces
// (flush) and click into pockets there, so the channel stays smooth inside
// and the legs are easy to reach to release.
//
// Frame: x along the chain (rear pivot hole at x=0, front pin at x=pitch),
// y across (0..width), z up (0..height). The chain bends toward z=0: the
// z=0 face is the INSIDE of the bend.
//   open_side = "inner"  removable bar on the inside of the bend (X chain)
//   open_side = "outer"  removable bar on the outside of the bend (Z chain)
//
// Each side plate is two layers: the outer layer carries the rear pivot
// hole, the inner layer carries the front pin. Their profiles come from
// sweeping the neighbor link through flat_stop..max_bend, so the clearance
// cuts are also the bend stops (straight stop on the outside, max_bend stop
// on the inside).
//
// part = "link" | "bar" | "print" (link + bar laid out for the bed)
//      | "link_print" (the link alone, as printed, with its provenance tag)
//      | "assembly" (a few links bent, for checking) | "check" (overlap of
//      two neighbors at bend; renders empty when they clear)

include <../lib/provenance.scad>
prov_fields = "sha";   // one chain pattern: the SHA alone reads best

part      = "print";
chain     = "z";     // "z" | "x": the size preset
open_side = chain == "x" ? "inner" : "outer";

pitch    = chain == "x" ? 32 : 39;     // pin to pin
height   = chain == "x" ? 22 : 39;     // outside, z
inner_w  = chain == "x" ? 33 : 22;     // clear width between the inner plates
t        = 3;      // one plate layer; a side plate is 2 layers
max_bend = chain == "x" ? 60 : 55;     // deg per link
check_a   = max_bend; // bend for part = "check"
flat_stop = chain == "x" ? 1.05 : 0;  // deg short of straight, at the
                   //   straight stop. X: 1.05 (2 sagged, 1.25 too tight).
                   //   Z: 0, a true 180
gap      = 0.4;    // running clearance between neighbors

pin_d    = 10;
hole_d   = 10.6;
pin_land = 0.4;    // pin: full-round band left at its root. Above it the
                   //   leading (+x) side is one flat ramp that reaches the
                   //   pin's centreline at the tip (about 27 deg off the
                   //   plate). The hole gets a parallel ramp: see side_plate().
ramp_k   = (pin_d / 2) / (t - pin_land);   // ramp run (x) per unit of rise (y)
nose_r   = 9.5;    // round end around the pin / pivot hole

bar_t    = 4;      // crossbar thickness (z)
bar_c    = 1;      // 45 deg chamfer on the bars' channel-side edges across
                   //   the chain, so pulled wires don't drag on a corner
edge_c   = 1;      // 45 deg chamfer on the link's four outside long edges
bar_x0   = 10;     // snap-in bar's start, clear of the pivot hole
fix_x0   = chain == "x" ? 7 : 12;   // fixed crossbar span along x:
fix_x1   = chain == "x" ? 21 : 26;  //   mid-link, where the inner layer is
                   //   solid, clear of the pin and the hole (it's trimmed
                   //   to the inner layer's profile anyway). 14 mm long so
                   //   the tag fits.
gusset   = 2;      // 45 deg fill: under the fixed bar where it meets the
                   //   inner plates, and at the snap-in bar's leg roots

// snap-in bar. A plate ear_t thick spans the full width over the side
// plates, sitting in a seat cut ear_t into their edges, so its top is flush
// with the link's face; its body (bar_t, chamfered like the fixed bar)
// hangs between the inner plates. It runs bar_x0..snap_x1, shorter than the
// fixed bar, to match its legs. Each leg is a cantilever snap fit down the
// outside of a side plate, with a `gusset` fill at its root; sized by
// strain at the root = 1.5 * leg_t * (barb_d - fit) / (flex - barb_d)^2,
// flex = leg_l - gusset. PLA allows ~2%, PETG ~3.5%. At 13 / 1.2 / 1.0 it
// is 1.5%: deliberately over the ~1% comfort level, because 16 mm legs
// (0.9%) let the bars fall out. The 11 mm flex is about twice as stiff as
// 14, so about twice the pull-out force; expect the odd leg to crack when
// prying. (The first try, 7 / 1.5 / 0.9, was 4.2%:
// it would crack. v1, inside legs at 11 / 1.2 / 0.7 with 0.2 fits, printed
// loose: 0.5 mm of barb in the pocket, 0.3 mm of rattle up/down, and 3 mm
// of slide along the chain in the ear seat.) Seated, the barbs' catch
// slopes sit snap_preload into the pocket's top edge, so the legs stay a
// little flexed and pull the plate down onto its seats: no rattle.
ear_t    = 2;      // bar plate thickness = seat depth
seam_d   = 1;      // depth of the seam relief at the bar body's root (of its 2)
fit      = 0.15;   // bar-to-link clearance, each side
leg_l    = 13;     // leg below the bar plate (shorter = stiffer, more strain)
leg_t    = 1.2;    // leg thickness (y): its flex
// The snap-in bar and its legs run bar_x0..snap_x1. At full bend the next
// link's outer layer, in the same y band as the legs, sweeps in to
// pitch - h sin(max_bend) - gap: x = 22.6 for "z", 18.1 for "x".
snap_x1  = floor(pitch - height / 2 * sin(max_bend) - gap - 0.4);
barb_d   = 1.0;    // barb reach: 1.0 - fit = 0.85 into the pocket
pocket_d = 1.2;    // barb pocket depth past the leg recess (the recess +
                   //   pocket is 2.55 of the outer layer's 3 mm)
barb_h   = 2.8;    // barb height: leaves a 1 mm flat tip, not a point
barb_c   = 0.8;    // rise of the barb's catch slope: 39 deg off flat, so
                   //   it pries, and the pocket's matching ceiling prints
                   //   as a 51 deg overhang instead of a sagging bridge
snap_preload = 0.1; // barb slope above the pocket's ceiling slope, seated
pry_gap  = 2;      // the recess and pocket run on past the leg tip: a small
                   //   screwdriver goes in there and wedges on the barb's
                   //   45 deg lead-in, springing the leg out

width  = inner_w + 4 * t;
h      = height / 2;   // pivot height
$fn    = 72;

// ---------- 2D profiles in the x-z plane (2D x = chain x, 2D y = z) ----------

// The ends of a link around a pivot (local origin): a round nose of
// nose_r around the pin, and the body with square shoulders above and below
// it. The shoulders are radial faces, so they make the bend stops: as the
// neighbor turns, a shoulder runs straight into the cut face it was swept
// from. (A fully round end has no stop: it just rolls on.)
// Kept as two convex pieces so sweep() can hull them step by step.
module rear_body(len = pitch) { translate([0, -h]) square([len, height]); }
module front_body(len = pitch) { translate([-len, -h]) square([len, height]); }
module nose() { circle(r = nose_r); }

// Union of a convex shape rotated through a0..a1 about the origin.
module sweep(a0, a1, steps = 22) {
    for (i = [0 : steps - 1])
        hull() {
            rotate(a0 + (a1 - a0) * i / steps) children();
            rotate(a0 + (a1 - a0) * (i + 1) / steps) children();
        }
}
// The straight stop: the shoulder faces are radial and the cut is offset by
// gap, which lets the neighbor turn back gap / r past the sweep's start
// (1.6 deg at the shoulder's outer corner, r = h). So the sweep starts that
// much past flat_stop, and the shoulders touch at flat_stop. Each layer's
// body runs stop_ext past the neighbor's pivot line so the sweep has
// material to shape the stop from (at flat_stop = 0 it would end exactly on
// that line).
stop_a = flat_stop + gap / h * 180 / PI;
stop_ext = 2;

// Outer layer: rear end with the pivot hole, cut to clear the next link's
// rear end as it bends (clockwise, toward z=0).
module outer_profile() {
    difference() {
        translate([0, h]) { nose(); rear_body(pitch + stop_ext); }
        translate([pitch, h]) {
            offset(delta = gap) nose();
            sweep(-stop_a, -max_bend) offset(delta = gap) rear_body(pitch + 10);
        }
        translate([0, h]) circle(d = hole_d);
    }
}
// Inner layer: front end with the pin, cut to clear the previous link's
// front end (which turns counter-clockwise relative to this one).
module inner_profile() {
    difference() {
        translate([pitch, h]) { nose(); front_body(pitch + stop_ext); }
        translate([0, h]) {
            offset(delta = gap) nose();
            sweep(stop_a, max_bend) offset(delta = gap) front_body(pitch + 10);
        }
    }
}

// ---------- 3D ----------

module slab(y0, y1) {
    translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();
}
// mirror about the pivot height: puts a top-side feature on the bottom
module flip_z(on) {
    if (on) translate([0, 0, h]) mirror([0, 0, 1]) translate([0, 0, -h]) children();
    else children();
}
open_bottom = open_side == "inner";

module side_plate() {          // the y=0 side; the other side is mirrored
    // outer layer, with the hole's lead-in: a flat ramp on its inside face
    // from the rear (leading) edge down into the hole, parallel to the pin's
    // ramp, so the previous link's pin slides along it as they're pushed
    // together. It meets the inside face right at the hole's edge, so the
    // hole wall that takes the pull is untouched. Only on the round end:
    // the shoulders are the bend stops and stay square.
    difference() {
        slab(0, t) outer_profile();
        translate([-hole_d / 2, t, h]) rotate([0, 0, atan2(ramp_k, -1)])
            translate([0, -50, -50]) cube(100);
    }
    slab(t, 2 * t) inner_profile();
    // pin: from 1 mm inside the inner layer out through the next link's
    // outer layer. Its leading (+x) side is one flat ramp from the tip's
    // centreline down to pin_land above the root, so the next link's plate
    // rides up over it as the two are pushed together.
    translate([pitch, 0, h]) difference() {
        rotate([-90, 0, 0]) cylinder(d = pin_d, h = t + 1);
        // half-space x > ramp_k * y: through the tip's centre at y = 0
        rotate([0, 0, -atan(ramp_k)]) translate([0, -50, -50]) cube(100);
    }
}
module both_sides() {
    children();
    translate([0, width, 0]) mirror([0, 1, 0]) children();
}

// A top-side crossbar box (x0..x0+l, y0..y0+w, top at z = height) with its
// underside (channel-side) edges across the chain chamfered by bar_c.
module bar_box(x0, l, y0, w) {
    hull() {
        translate([x0, y0, height - bar_t + bar_c]) cube([l, w, bar_t - bar_c]);
        translate([x0 + bar_c, y0, height - bar_t]) cube([l - 2 * bar_c, w, bar_c]);
    }
}

// 45 deg fill of `gusset` in the inside corners under a top crossbar,
// where it meets the inner plates. Its ends follow
// the bar's bar_c end chamfers down, so the bar's ends stay one 45 deg face.
module bar_gussets() {
    zb = height - bar_t;
    intersection() {
        both_sides() translate([0, 2 * t, zb]) rotate([90, 0, 90])
            linear_extrude(pitch) polygon([[-0.01, 0.01], [gusset, 0.01], [-0.01, -gusset]]);
        hull() {
            translate([fix_x0, 0, zb + bar_c - 0.01]) cube([fix_x1 - fix_x0, width, 0.01]);
            translate([fix_x0 + bar_c + gusset, 0, zb - gusset])
                cube([fix_x1 - fix_x0 - 2 * (bar_c + gusset), width, 0.01]);
        }
    }
}

// Fixed crossbar on the top face, or the bottom one (bottom = true), with
// its gussets, trimmed to the inner plate profile so it clears the
// neighbors.
module fixed_bar(bottom) {
    intersection() {
        slab(t, width - t) inner_profile();
        flip_z(bottom) {
            bar_box(fix_x0, fix_x1 - fix_x0, t, width - 2 * t);
            bar_gussets();
        }
    }
}

// Cuts for the snap-in bar, top side, on the y = 0 plate (mirrored): the
// seat for the bar plate across both layers, the leg's recess in the outer
// face, and the barb's pocket at the bottom of the recess. The inside faces
// are untouched.
leg_zb = height - ear_t - leg_l;     // leg tip
module bar_cuts_top() {
    zs = height - ear_t;
    both_sides() {
        // seat: fit at each end, so the plate stops the bar sliding along
        // the chain
        translate([bar_x0 - fit, -0.01, zs])
            cube([snap_x1 - bar_x0 + 2 * fit, 2 * t + 0.01, ear_t + 1]);
        // leg recess, on past the tip by pry_gap
        translate([bar_x0 - fit, -0.01, leg_zb - pry_gap])
            cube([snap_x1 - bar_x0 + 2 * fit, leg_t + fit + 0.01, zs - leg_zb + pry_gap + 1]);
        // chamfer the plate's corner to clear the leg root's fill
        translate([bar_x0 - fit, leg_t + fit - 0.01, zs + 0.01]) rotate([90, 0, 90])
            linear_extrude(snap_x1 - bar_x0 + 2 * fit)
                polygon([[0, 0], [gusset + 2 * fit, 0], [0, -gusset - 2 * fit]]);
        // pocket: barb-shaped, its ceiling the barb's catch slope dropped
        // by snap_preload, so the two bear face to face. (A square ceiling
        // printed as a 1.2 mm bridge that sagged onto the barb, and the
        // barb's slope rode on its corner: the barbs stopped short.)
        ctop = function(y) leg_zb + barb_h - snap_preload - barb_c / barb_d * (y - leg_t);
        y0 = leg_t + fit - 0.01;
        y1 = leg_t + fit + pocket_d;
        translate([bar_x0 - fit, 0, 0]) rotate([90, 0, 90])
            linear_extrude(snap_x1 - bar_x0 + 2 * fit)
                polygon([[y0, leg_zb - pry_gap], [y1, leg_zb - pry_gap],
                         [y1, ctop(y1)], [y0, ctop(y0)]]);
    }
}

module link() {
    difference() {
        union() {
            both_sides() side_plate();
            fixed_bar(!open_bottom);
        }
        flip_z(open_bottom) bar_cuts_top();
        // outside long edges, for handling
        both_sides() for (z = [0, height])
            translate([pitch / 2, 0, z]) rotate([45, 0, 0])
                cube([pitch + 60, edge_c * sqrt(2), edge_c * sqrt(2)], center = true);
    }
}

// The snap-in bar, in link coordinates for the top side.
module bar_in_place() {
    bl = snap_x1 - bar_x0;
    zs = height - ear_t;
    difference() {
        union() {
            // plate over the seats, flush with the outside faces
            translate([bar_x0, 0, zs]) cube([bl, width, ear_t]);
            // body between the inner plates
            bar_box(bar_x0, bl, 2 * t + fit, width - 4 * t - 2 * fit);
        }
        // the link's outside long edge chamfer, carried across the plate
        both_sides() translate([pitch / 2, 0, height]) rotate([45, 0, 0])
            cube([pitch + 60, edge_c * sqrt(2), edge_c * sqrt(2)], center = true);
        // seam relief: where the body meets the plate, a 45 deg undercut
        // into the body's side, its top flush with the plate's underside.
        // Orca's "aligned" seam goes to that hidden inside corner (a
        // seam blob there, against the inner plate, kept one side of the
        // bar from seating; an outside-face notch didn't draw it, being
        // visible). Now the corner is this sharper 45 deg apex seam_d into
        // the body, so the blob sits in the relief, clear of the link.
        yb = 2 * t + fit;
        both_sides() translate([bar_x0 - 1, 0, 0]) rotate([90, 0, 90])
            linear_extrude(bl + 2)
                polygon([[yb - 0.01, zs], [yb + seam_d, zs],
                         [yb, zs - seam_d], [yb - 0.01, zs - seam_d]]);
    }
    both_sides() {
        ll = bl;
        // leg, flush with the outside face
        translate([bar_x0, 0, leg_zb]) cube([ll, leg_t, leg_l + 0.01]);
        // gusset at the root, inside the L of plate + leg
        translate([bar_x0, leg_t - 0.01, zs + 0.01]) rotate([90, 0, 90]) linear_extrude(ll)
            polygon([[0, 0], [gusset, 0], [0, -gusset]]);
        // barb, pointing in: 45 deg lead-in at the tip, barb_c catch slope
        translate([bar_x0, leg_t - 0.01, leg_zb]) rotate([90, 0, 90]) linear_extrude(ll)
            polygon([[0, 0], [barb_d, barb_d], [barb_d, barb_h - barb_c], [0, barb_h]]);
    }
}
module bar() { flip_z(open_bottom) bar_in_place(); }

// The bar as printed: standing on its rear end face (x = bar_x0 on the
// bed), legs horizontal. Every layer is a full cross-section of the bar,
// both legs and both barbs, so the legs flex along the layer lines, not
// across them (printed on its back, the legs snap off at a layer line).
// The end on the bed is the full 45 mm wide: add a brim if it tips.
// The "x" and "z" bars differ: the Z bar is 22 clear wide, the X 33, and
// the Z one runs to x = 22, the X one to 21.
module bar_print() {
    rotate([0, -90, 0]) translate([-bar_x0, 0, -height]) bar_in_place();
}

// The link with its provenance tag: an inlay in the face that prints on the
// bed (the fixed bar's outside face, flat across the full width there),
// reading from outside the chain. Across the 34-wide Z link (30 for the
// tag) only 5 characters of the SHA fit; the 45-wide X link takes all 7.
tag_sha = chain == "z" ? 5 : 0;
module link_tagged() with_provenance() {
    link();
    tag_w = width - 2 * edge_c - 2;
    tag_h = fix_x1 - fix_x0 - 2;
    if (open_bottom)    // fixed bar on top: the top face prints down
        translate([(fix_x0 + fix_x1) / 2, width / 2, height]) rotate([0, 0, 90])
            provenance(w = tag_w, h = tag_h, mode = "inlay", sha_len = tag_sha);
    else                // fixed bar on the bottom
        translate([(fix_x0 + fix_x1) / 2, width / 2, 0]) rotate([0, 180, 0]) rotate([0, 0, 90])
            provenance(w = tag_w, h = tag_h, mode = "inlay", sha_len = tag_sha);
}
// The link as printed: removable side up, so the fixed bar (and the tag)
// is on the bed.
module link_print() {
    if (open_bottom) translate([0, 0, height]) rotate([180, 0, 0]) translate([0, -width, 0]) link_tagged();
    else link_tagged();
}

// Print layout: removable side up (no bridges, the fixed bar is on the bed),
// bar standing on its end next to it.
module print_layout() {
    link_print();
    translate([pitch + nose_r + 15, 0, 0]) bar_print();   // clear of the link
}

// A few links in a bent run (each turned by `a` about the previous pin).
module chain(n = 4, a = max_bend) {
    module step(i) {
        if (i < n) {
            color(i % 2 ? "SteelBlue" : "SlateGray") { link(); bar(); }
            translate([pitch, 0, h]) rotate([0, a, 0]) translate([0, 0, -h]) step(i + 1);
        }
    }
    step(0);
}
// Overlap of two neighbors (with their bars) at bend a: empty from
// flat_stop to max_bend. And of a link with its own bar: just the
// snap_preload slivers where the barbs bear on the pocket tops.
module check(a = max_bend) {
    intersection() {
        union() { link(); bar(); }
        translate([pitch, 0, h]) rotate([0, a, 0]) translate([0, 0, -h]) union() { link(); bar(); }
    }
}
module check_bar() { intersection() { link(); bar(); } }

if (part == "link") link();
else if (part == "bar") bar_print();
else if (part == "print") print_layout();
else if (part == "assembly") chain();
else if (part == "check") check(check_a);
else if (part == "check_bar") check_bar();
else if (part == "link_print") link_print();
