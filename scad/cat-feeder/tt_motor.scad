// tt_motor.scad
// Reference model of a "TT" yellow/blue hobby gearmotor (the common Arduino-kit
// part, plastic or metal gears). This is the GROUND TRUTH the feeder's motor
// mounts are designed around.
//
// Source: the dimensioned seller drawing (Amazon image 5120ZzznBYL, 2026-12),
// plus calipers on the motors for the shaft and hole line (2026-12-19).
// Positions along X marked DRAWING were read off that drawing, which is ambiguous
// in places; caliper them on the real motor before trusting a mount.
// Fit-tested (tt_fit_test.scad, 2026-12-20): the face holes and boss are right.
//
// Two variants in stock, same body and mounting holes:
//   yellow, plastic gears (x8): output shaft out BOTH faces (tt_motor(dual = true))
//   blue, metal gears (x2): output shaft out ONE face only; metal shaft
//
// Axes:
//   origin = output shaft axis, on the gearbox face the shaft comes out of.
//   +Z = along the shaft (out of that face); the gearbox body is below, z < 0.
//   +X = toward the mounting tab (the shaft end of the gearbox);
//   -X = toward the motor can. Y = across the gearbox (22.44 wide).
//
// Preview:  openscad -o tt_motor.png --render --imgsize=1000,800 \
//             --colorscheme=Tomorrow tt_motor.scad

$fn = 48;

/* ---------- Measured (metal-gear motor, calipers) ---------- */
tt_shaft_d     = 5.3;     // across the round part (drawing: 5.4)
tt_shaft_flats = 3.5;     // across the two flats (drawing: 3.7)
// Per-side clearance for a printed D-bore (fit test): 0.10 slides onto the plastic
// shaft but not easily onto the metal one; 0.15 fits both. Use 0.15.
tt_shaft_gap   = 0.15;

/* ---------- From the drawing ---------- */
tt_box_w       = 22.44;   // gearbox width (Y)
tt_box_t       = 18.60;   // gearbox thickness (Z)
tt_box_l       = 37.00;   // gearbox length (X)
tt_box_end     = 12.0;    // DRAWING: shaft axis -> tab-end face of the gearbox
tt_shaft_l     = 8.70;    // shaft stub above the face
tt_hole_d      = 3.0;     // the two through holes (M3 / #4 screws)
tt_hole_dx     = -20.0;   // hole pair line, from the shaft: calipers ~20 (drawing read 22.55);
                          // confirm with the fit-test plate before a real mount
tt_hole_dy     = 17.60;   // hole pair spacing (Y), centred on the shaft axis
tt_boss_d      = 4.0;     // locating boss on the face
tt_boss_h      = 1.92;
tt_boss_dx     = -11.25;  // DRAWING
tt_tab_l       = 4.80;    // tab beyond the gearbox end
tt_tab_w       = 5.0;
tt_tab_t       = 2.80;
tt_tab_hole_dx = 14.00;   // DRAWING: tab hole from the shaft
tt_can_w       = 22.40;   // motor can, a flattened cylinder: Y x Z
tt_can_t       = 19.00;
tt_can_l       = 25.2;    // 70 overall - 37 gearbox - 4.8 tab - ~3 end cap

module tt_shaft(l = tt_shaft_l) {
    intersection() {
        cylinder(d = tt_shaft_d, h = l);
        translate([-tt_shaft_d / 2, -tt_shaft_flats / 2, 0]) cube([tt_shaft_d, tt_shaft_flats, l]);
    }
}

// Printed D-bore for the shaft, through-cut of length l from z = 0.
module tt_shaft_bore(l) {
    linear_extrude(l) offset(delta = tt_shaft_gap) projection() tt_shaft(1);
}

// dual = true: plastic-gear motor, second shaft stub out the opposite face.
module tt_motor(dual = false) {
    x0 = tt_box_end - tt_box_l;   // can-side face of the gearbox
    color("DeepSkyBlue") difference() {
        union() {
            translate([x0, -tt_box_w / 2, -tt_box_t]) cube([tt_box_l, tt_box_w, tt_box_t]);
            // tab, flush with the shaft face
            translate([tt_box_end - 0.01, -tt_tab_w / 2, -tt_tab_t]) cube([tt_tab_l, tt_tab_w, tt_tab_t]);
            translate([tt_boss_dx, 0, 0]) cylinder(d = tt_boss_d, h = tt_boss_h);
        }
        for (s = [-1, 1]) translate([tt_hole_dx, s * tt_hole_dy / 2, -tt_box_t - 1])
            cylinder(d = tt_hole_d, h = tt_box_t + 2);
        translate([tt_tab_hole_dx, 0, -tt_tab_t - 1]) cylinder(d = tt_hole_d, h = tt_tab_t + 2);
    }
    color("Silver") tt_shaft();
    if (dual) color("White") translate([0, 0, -tt_box_t]) mirror([0, 0, 1]) tt_shaft();
    // motor can
    color("Gainsboro") translate([x0, 0, -tt_box_t / 2]) rotate([0, -90, 0])
        resize([tt_can_t, tt_can_w, tt_can_l]) cylinder(d = 1, h = 1);
}

// Demo when opened directly; files that include this set tt_lib_only = true.
if (is_undef(tt_lib_only)) tt_motor();
