// hygrometer_mount.scad
// Panel holder for the ANFBYOH mini temp/humidity meter (Amazon B0CXHS6CYS)
// inside the BoxTurtle enclosure, low on a SIDE rail, reading out through the
// side glass.
//
// The meter is a panel-mount unit: the listing's 1.87 x 1.12 in is the BODY,
// and a thin bezel lip overhangs it. The ratchet clip on its end(s) has its
// teeth just behind the bezel, so the meter pushes into a rectangular cutout
// in a thin panel and the teeth grip the panel's back face.
//
// The glass sits in the rail's top (vertical-facing) slot, so the holder
// bolts to the rail's INWARD-facing slot with 2x M3 into 2020 T-nuts, heads
// on the inside. A shelf runs over the rail's top face to the panel, which
// stands just inside the glass with the display facing out.
// Fit order: push the meter into the panel from the display side, then bolt
// the holder to the rail.
//
// Frame: y along the rail, x across it (+x into the enclosure), z up.
// Origin: the rail's top inner edge (inner face at x = 0, top face at z = 0;
// the rail is x -20..0, z -20..0, its top slot and the glass at x = -10).
//
// part = "holder" (in place) | "print" (on its end, y up, standing on the
//        solid end plate: every wall is vertical; only the cutout's top edge
//        bridges, across ~28 mm)
//        | "test" (the panel alone, flat, to check the snap and the
//        cutout) | "asm" (the holder, a meter stand-in, the rail and glass)
//
// No provenance tag: the bed face (the end plate) is ~13 mm across and the
// rest print vertical; a SHA needs ~41 x 10 mm at 3 lines.

part = "holder";

// --- Meter (from the listing's dimension photo: confirm with calipers) ---
body_w  = 47.5;   // 1.87 in, along the rail
body_h  = 28.4;   // 1.12 in
tot_d   = 14.5;   // 0.57 in, bezel face to body back
bezel_o = 1.5;    // bezel overhang past the body, each side   ESTIMATE
bezel_t = 2.0;    // bezel thickness in front of the panel     ESTIMATE

// --- Panel ---
cut_fit = 0.3;    // cutout over the body, total
panel_t = 2.0;    // the clip teeth grip this
rim     = 4.0;    // panel above and below the cutout
rim_end = 6.0;    // panel past the cutout's ends: room for the clips to
                  //   stick out behind the panel, clear of the end walls

// --- Rail / glass ---
rail    = 20;
glass_t = 3;      // glass sits centred in the top slot, x = -10
glass_gap = 1;    // air between the bezel and the glass
bolt_dy = 15;     // bolts at +-bolt_dy along the rail, z = -rail/2 (slot centre)
m3_d    = 3.4;

// --- Holder ---
floor_t = 3;      // shelf over the rail top; the cutout starts at its top
mount_t = 4;      // plate on the rail's inner face
gusset_t = 3;     // the end plate (-y, the bed face) and the gusset (+y)
gusset_h = 18;

// --- Derived ---
glass_in = -rail / 2 + glass_t / 2;           // glass inner face
px  = glass_in + glass_gap + bezel_t;         // panel front face
cw  = body_w + cut_fit;
ch  = body_h + cut_fit;
pw  = cw + 2 * rim_end;                       // panel / holder width (y)
cz0 = floor_t;                                // cutout bottom
ph  = cz0 + ch + rim;                         // panel top
end_x = max(mount_t, px + tot_d - bezel_t);   // end plate runs back to the body's back
assert(px + panel_t <= 0, "panel would sit past the rail's inner face");

module holder() {
    difference() {
        union() {
            // panel
            translate([px, -pw / 2, 0]) cube([panel_t, pw, ph]);
            // shelf over the rail top, panel -> mount plate
            translate([px, -pw / 2, 0]) cube([mount_t - px, pw, floor_t]);
            // plate on the inner face
            translate([0, -pw / 2, -rail + 1]) cube([mount_t, pw, rail - 1 + floor_t]);
            // -y end: a solid end plate over the whole profile (bar the rail
            // corner), the bed face when printed on end
            // (rotate([90, 0, 0]) extrudes toward -y)
            translate([0, -pw / 2 + gusset_t, 0]) rotate([90, 0, 0])
                linear_extrude(gusset_t, convexity = 4) profile_2d();
            // +y end: a gusset (a solid cap would print as an overhang)
            translate([0, pw / 2 - gusset_t / 2, 0]) rotate([90, 0, 0])
                linear_extrude(gusset_t, center = true)
                    polygon([[px + panel_t - 0.01, floor_t - 0.01],
                             [px + panel_t - 0.01, floor_t + gusset_h],
                             [mount_t, floor_t - 0.01]]);
        }
        // cutout for the body
        translate([px - 1, -cw / 2, cz0]) cube([panel_t + 2, cw, ch]);
        // M3 through the plate into the inner slot's T-nuts
        for (sy = [-1, 1]) translate([-1, sy * bolt_dy, -rail / 2])
            rotate([0, 90, 0]) cylinder(d = m3_d, h = mount_t + 2, $fn = 24);
    }
}

// The end plate's outline in xz: panel to the body's back above the rail,
// the mount plate below it.
module profile_2d() {
    translate([px, 0]) square([end_x - px, ph]);
    translate([0, -rail + 1]) square([mount_t, rail - 1 + floor_t]);
}

module meter() {   // stand-in, as fitted
    color("dimgray") {
        translate([px - bezel_t, -(body_w / 2 + bezel_o), cz0 + cut_fit / 2 - bezel_o])
            cube([bezel_t, body_w + 2 * bezel_o, body_h + 2 * bezel_o]);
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

if (part == "holder") holder();
else if (part == "print")
    translate([0, 0, pw / 2]) rotate([90, 0, 0]) holder();
else if (part == "test")
    difference() {
        cube([pw, ch + 2 * rim, panel_t]);
        translate([rim, rim, -1]) cube([cw, ch, panel_t + 2]);
    }
else if (part == "asm") { holder(); meter(); rail_and_glass(); }
