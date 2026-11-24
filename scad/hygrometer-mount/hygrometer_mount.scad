// hygrometer_mount.scad
// Panel holder for the ANFBYOH mini temp/humidity meter (Amazon B0CXHS6CYS)
// inside the BoxTurtle enclosure, low on a SIDE rail, reading out through the
// side glass.
//
// The meter is a panel-mount unit: a body with a thin bezel lip overhanging
// it. (The listing's 1.87 in is the BEZEL, not the body; calipers below.)
// Two bars stand proud of each side of the body, just behind the bezel. The
// meter pushes into a body-sized cutout in a thin panel, and the bars squeeze
// through and catch the panel's back face.
//
// The glass sits in the rail's top (vertical-facing) slot, so the holder
// bolts to the rail's INWARD-facing slot with 2x M3 into 2020 T-nuts, heads
// on the inside. Above the rail it is a frame around the meter body: the
// front of the frame is the panel, just inside the glass, and its back is
// flush with the body's back (battery door reachable). Below the rail top
// it is the mount plate, its back in the same plane.
// Fit order: push the meter into the panel from the display side, then bolt
// the holder to the rail.
//
// Frame: y along the rail, x across it (+x into the enclosure), z up.
// Origin: the rail's top inner edge (inner face at x = 0, top face at z = 0;
// the rail is x -20..0, z -20..0, its top slot and the glass at x = -10).
//
// part = "holder" (in place) | "print" (flat on its back, x = back_x down:
//        every wall runs front to back, so it prints vertical; the cutout
//        is a straight tunnel, stepping in ~1 mm at the panel; no
//        bridges) | "test" (the panel alone, flat, to check the snap and the
//        cutout) | "asm" (the holder, a meter stand-in, the rail and glass)
//
// Provenance: SHA inlaid in the back (the bed face) across the mount plate,
// between the bolt counterbores and the meter's tunnel.

part = "holder";

// --- Meter (calipers, 2026-11-24, unless marked ESTIMATE) ---
body_w  = 44.4;   // along the rail
body_h  = 25.1;
bezel_w = 47.5;   // the listing's 1.87 in
bezel_h = 27.9;
tot_d   = 14.5;   // 0.57 in, bezel face to body back          (listing)
bar_w   = 45.4;   // body across its retaining bars
bar_h   = 26.5;
// The bars are friction ribs, front to back, two per side. Their centres,
// from the nearest corner (from photos, ~0.5 mm):
rib_side = 3.5;   // on the long (top/bottom) faces
rib_end  = 4.5;   // on the short end faces
rib_notch = 3.0;  // notch width in the cutout, over a ~1 mm rib
bezel_t = 2.0;    // bezel thickness in front of the panel     ESTIMATE

// --- Panel / frame ---
cut_fit = 0.5;    // cutout over the body, total (0.3 printed a little tight)
bar_fit = 1.0;    // tunnel behind the panel over the bars, total
panel_t = 2.0;    // the bars catch this                       ESTIMATE
rim     = 4.0;    // frame above the cutout
rim_end = 6.0;    // frame past the cutout's ends

// --- Rail / glass ---
rail    = 20;
glass_t = 3;      // glass sits centred in the top slot, x = -10
glass_gap = 1;    // air between the bezel and the glass
bolt_dy = 15;     // bolts at +-bolt_dy along the rail, z = -rail/2 (slot centre)
m3_d    = 3.4;
m3_head = 6.2;    // counterbore for an M3 socket head
m3_head_h = 3.2;

// --- Holder ---
floor_t = 4;      // frame bottom (also sets the tag height), over the rail top; the cutout starts here

// --- Derived ---
glass_in = -rail / 2 + glass_t / 2;           // glass inner face
px  = glass_in + glass_gap + bezel_t;         // panel front face
back_x = px + tot_d - bezel_t;                // back face: flush with the body's back
cw  = body_w + cut_fit;
ch  = body_h + cut_fit;
pw  = cw + 2 * rim_end;                       // holder width (y)
cz0 = floor_t;                                // cutout bottom
ph  = cz0 + ch + rim;                         // frame top
assert(px + panel_t <= 0, "panel would sit past the rail's inner face");
assert(back_x - m3_head_h >= 3, "mount plate too thin under the bolt heads");

include <../lib/provenance.scad>
prov_mode   = "inlay";
prov_fields = "sha";

// Panel cutout, centred: x along the rail (width), y up (height).
module cutout_2d() {
    square([cw, ch], center = true);
    nw = bar_w + bar_fit;   // notch floors clear the ribs
    nh = bar_h + bar_fit;
    for (s = [-1, 1]) {
        // ribs on the long faces
        translate([s * (body_w / 2 - rib_side), 0]) square([rib_notch, nh], center = true);
        // ribs on the short ends
        translate([0, s * (body_h / 2 - rib_end)]) square([nw, rib_notch], center = true);
    }
}

module holder() {
    difference() {
        union() {
            // frame around the meter body, panel at its front
            translate([px, -pw / 2, 0]) cube([back_x - px, pw, ph]);
            // mount plate on the rail's inner face, back flush with the frame's
            translate([0, -pw / 2, -rail + 1]) cube([back_x, pw, rail - 1 + 0.01]);
        }
        // cutout through the panel, sized to the body, notched for the ribs
        translate([px - 1, 0, cz0 + ch / 2]) rotate([90, 0, 90])
            linear_extrude(back_x - px + 2) cutout_2d();
        // behind the panel, clear of the bars so only the panel holds them
        translate([px + panel_t, -(bar_w + bar_fit) / 2, cz0 + ch / 2 - (bar_h + bar_fit) / 2])
            cube([back_x - px - panel_t + 1, bar_w + bar_fit, bar_h + bar_fit]);
        // M3 through the plate into the inner slot's T-nuts, heads in
        // counterbores from the back
        for (sy = [-1, 1]) translate([0, sy * bolt_dy, -rail / 2]) rotate([0, 90, 0]) {
            translate([0, 0, -1]) cylinder(d = m3_d, h = back_x + 2, $fn = 24);
            translate([0, 0, back_x - m3_head_h]) cylinder(d = m3_head, h = m3_head_h + 1, $fn = 32);
        }
    }
}

// SHA on the back face, between the bolt counterbores (z = -rail/2 +-
// m3_head/2) and the tunnel (z = cz0). Reads from behind, along y.
tag_z0 = -rail / 2 + m3_head / 2 + 0.5;
tag_z1 = cz0 - 0.5;
module tag() {
    translate([back_x, 0, (tag_z0 + tag_z1) / 2]) rotate([0, 90, 0]) rotate([0, 0, 90])
        provenance(w = 48, h = tag_z1 - tag_z0);
}

module meter() {   // stand-in, as fitted
    color("dimgray") {
        translate([px - bezel_t, -bezel_w / 2, cz0 + cut_fit / 2 - (bezel_h - body_h) / 2])
            cube([bezel_t, bezel_w, bezel_h]);
        translate([px, -body_w / 2, cz0 + cut_fit / 2])
            cube([tot_d - bezel_t, body_w, body_h]);
    }
}

module rail_and_glass() {
    color("silver", 0.6) difference() {
        translate([-rail, -60, -rail]) cube([rail, 120, rail]);
        translate([-rail / 2 - 3, -61, -6]) cube([6, 122, 7]);   // top slot
        translate([-6, -61, -rail / 2 - 3]) cube([7, 122, 6]);   // inner slot
    }
    color("lightblue", 0.3) translate([-rail / 2 - glass_t / 2, -60, -6]) cube([glass_t, 120, 70]);
}

module tagged() { with_provenance() { holder(); tag(); } }

if (part == "holder") tagged();
else if (part == "print")
    // back face down: +x -> -z
    translate([0, 0, back_x]) rotate([0, 90, 0]) tagged();
else if (part == "test")
    difference() {
        cube([pw, ch + 2 * rim, panel_t]);
        translate([pw / 2, rim + ch / 2, -1]) linear_extrude(panel_t + 2) cutout_2d();
    }
else if (part == "asm") { holder(); meter(); rail_and_glass(); }
