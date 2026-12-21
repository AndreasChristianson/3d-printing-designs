// tt_fit_test.scad
// Throwaway fit test for the TT gearmotor (tt_motor.scad), one print, two answers:
//   1. Mount holes: lay the plate on the shaft face (shaft through the big hole, boss in
//      its hole). M3 screws should drop through the plate's corner holes into the
//      gearbox's two holes. If they don't line up, the 20 mm hole line is off.
//   2. Shaft fit: four D-holes on the side strip, numbered 1-4, each with more
//      clearance (d_gaps). Push the shaft into each. Pick the tightest one that goes
//      on by hand: that's the clearance for the worm and vane hubs.
// No provenance tag: test piece.
// Result (2026-12-20): holes dead on; hole 2 (0.10) fits the plastic shaft only,
// hole 3 (0.15) fits both -> tt_shaft_gap = 0.15 in tt_motor.scad.
//
// Prints flat, numbers up. ~10 min.

tt_lib_only = true;
include <tt_motor.scad>

t       = 2.4;                    // plate thickness
screw_d = 3.3;                    // M3 clearance
d_gaps  = [0.05, 0.10, 0.15, 0.20];   // per-side clearance on the D-holes, holes 1-4

module d_hole(gap) {
    // shaft profile grown by `gap` per side, through the plate
    translate([0, 0, -1]) linear_extrude(t + 2) offset(delta = gap) projection() tt_shaft(1);
}

difference() {
    union() {
        // plate over the gearbox face, shaft at the origin
        translate([tt_hole_dx - 4, -tt_box_w / 2, 0]) cube([-tt_hole_dx + 4 + tt_box_end, tt_box_w, t]);
        // D-hole strip along the +Y side
        translate([tt_hole_dx - 4, tt_box_w / 2 - 0.01, 0]) cube([-tt_hole_dx + 4 + tt_box_end, 16, t]);
    }
    translate([0, 0, -1]) cylinder(d = tt_shaft_d + 1.5, h = t + 2);                       // shaft
    translate([tt_boss_dx, 0, -1]) cylinder(d = tt_boss_d + 0.6, h = t + 2);                // boss
    for (s = [-1, 1]) translate([tt_hole_dx, s * tt_hole_dy / 2, -1]) cylinder(d = screw_d, h = t + 2);
    for (i = [0 : 3]) {
        x = tt_hole_dx + 1 + i * 8;
        translate([x, tt_box_w / 2 + 5, 0]) d_hole(d_gaps[i]);
        translate([x, tt_box_w / 2 + 11.5, t - 0.6])
            linear_extrude(1) text(str(i + 1), size = 4, halign = "center", valign = "center");
    }
}
