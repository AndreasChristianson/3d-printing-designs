// vane_test.scad
// Bench test of the feeder's dispenser: a 6-pocket vane wheel (rotary feeder) in a
// housing, turned by a metal-gear TT motor (tt_motor.scad) through a printed worm.
// Pour kibble into the top, run the motor, catch what falls out the bottom. Answers:
//   - grams per pocket (with this vane_w), and how repeatable it is
//   - how often kibble wedges between a vane tip and the inlet edge (a jam), and
//     whether the motor + worm shears through it or stalls
//   - whether the cam + microswitch gives one clean click per pocket
//
// Worm: single start, module 2, wheel 15 teeth -> 15:1. Metal TT at 6 V measured
// 124 rpm (2026-12-20) -> ~8 rpm vane, ~0.8 pocket/s. Lead angle ~7 deg: self-locking.
//
// Frames
//   housing frame: vane axle = Z, far wall on the bed at z = 0, cover on top.
//     In use the axle is horizontal and +Y is UP (inlet up, outlet + feet down).
//   cover frame:   outer face of the cover at z = 0, drive parts above it.
// Test piece: no provenance tag.
//
// Parts (mode=), each in print orientation:
//   housing  far wall down                    cover  outer face up (wall + post built on)
//   vane     shroud down                      wheel  hub/cam down
//   worm     motor end down                   cap    flat down (holds the worm journal)
//   axle     on its flat
//   assembly (default): everything in place, in use orientation
//
// Hardware: 2x M3x25 + nuts (motor), 2x M3x12 (cap), 5x M3x8 (cover), 7x M3 heat-set
// inserts (4 long x 5 OD, as picam-mount: 5 in the housing bosses, 2 in the post),
// one SS-5GL / D2HW lever microswitch.
// Assembly: inserts in first. Vane on axle into housing, cover on, wheel on the axle stub. Drop the worm
// in (journal into the post's half-hole), slide the motor shaft through the wall into
// the worm bore, bolt the motor, then the cap.

tt_lib_only = true;
include <tt_motor.scad>
$fn = 64;   // after the include: tt_motor.scad sets its own

mode = "assembly";

/* ---------- Vane / housing ---------- */
vane_r    = 40;     // pocket depth ~31 mm for 13 x 10 x 5 kibble
vane_w    = 30;     // axial length; ~8-10 g per pocket at this width
n_pockets = 6;
blade_t   = 2.4;
shroud_t  = 1.6;    // closed end of the pockets (far-wall side); other end runs on the cover
hub_r     = 9;
bore_r    = vane_r + 1;
wall      = 3;
side_gap  = 0.75;
in_h      = vane_w + 2 * side_gap;   // chamber height
z_in0     = wall;
z_in1     = wall + in_h;             // top of the housing = underside of the cover
cover_t   = 3;
throat_w  = 36;     // inlet width (> 30 for this kibble)
out_w     = 40;
duct_t    = 2.4;
inlet_y   = 62;     // inlet duct top
leg_y     = 80;     // outlet duct + legs down to the table
foot_w    = 76;
boss_r    = 4.5;    // 2 mm of wall around the heat-set
boss_at   = bore_r + wall + boss_r - 1;
boss_ang  = [0, 135, 180, -45, -135];   // clear of the ducts and the motor
insert_d  = 4.2;    // M3 heat-set, 4 long x 5 OD (as picam-mount)
insert_l  = 4;
insert_h  = insert_l + 1.5;   // hole depth: room for the screw tip past the insert
screw_d   = 3.3;

/* ---------- Axle: printed D, through both walls ---------- */
ax_d      = 8;
ax_flat   = 3.2;    // centre -> flat
ax_gap    = 0.15;
bear_d    = ax_d + 0.5;
collar_d  = 12;
collar_t  = 3;

/* ---------- Worm stage (cover frame; drive built along +X, offset +Y, then
   rotated by drive_ang about the axle) ---------- */
gm        = 2;      // module
wheel_n   = 15;
rp_wheel  = gm * wheel_n / 2;
rp_worm   = 8;
lead      = PI * gm;
pa        = 25;     // pressure angle; steeper flanks print better on the worm
backlash  = 0.3;
a         = rp_wheel + rp_worm;          // centre distance
zc        = 12;     // worm axis height above the cover (motor box clears by 0.8)
face      = 8;
wheel_z0  = zc - face / 2;
hub_z0    = 0.5;
cam_r0    = 9;
cam_r1    = 12;     // cam lobes, one per pocket, for the microswitch
cam_z     = [1, 7];
wall_x    = -18;    // +X face of the motor wall
wall_t    = 2.4;
worm_x0   = wall_x + 0.4;
worm_x1   = 11;
worm_l    = worm_x1 - worm_x0;
motor_x   = wall_x - wall_t;             // motor shaft face
shaft_in  = motor_x + tt_shaft_l - worm_x0;   // shaft length inside the worm
jour_d    = 6;
jour_l    = 4.5;
post_x0   = worm_x1 + 0.5;
post_t    = 11;     // journal pocket, then the heat-sets behind it
post_hw   = 9;      // y half-width; wider would hit the wheel
drive_ang = -90;    // drive on the +X side, clear of the cover screws
sw_x      = -21;    // microswitch pin line (on -X, opposite the drive): tune to your lever
sw_pitch  = 9.5;

echo(str("worm lead angle ", atan(lead / (PI * 2 * rp_worm)), " deg, shaft engagement ", shaft_in, " mm"));

/* ---------- 2D helpers ---------- */
module axle_2d(d = ax_d) intersection() {
    circle(d = d);
    translate([-d, -ax_flat - (d - ax_d) / 2]) square(2 * d);
}
module axle_bore_2d() offset(delta = ax_gap) axle_2d();

// Worm axial tooth (rack) profile: radius at axial position u in [0, lead).
function worm_r(u) = let(d = abs(u - lead / 2), tw = (PI * gm / 2 - backlash) / 2)
    min(rp_worm + gm, max(rp_worm - 1.25 * gm, rp_worm - (d - tw) / tan(pa)));

// Cross-section of the single-start worm; extruded with twist it becomes the thread.
module worm_2d() polygon([for (p = [0 : 2 : 359]) worm_r(lead * p / 360) * [cos(p), sin(p)]]);

// Rack (the worm seen axially) that hobs the wheel teeth.
module rack_2d(ks = [-3 : 3]) for (k = ks) translate([k * lead, 0]) {
    tw = (PI * gm / 2 + backlash) / 2;   // cut a touch wide = backlash
    h0 = -1.25 * gm; h1 = gm + 2;
    polygon([[-tw - h1 * tan(pa), h1], [tw + h1 * tan(pa), h1],
             [tw + h0 * tan(pa), h0], [-tw - h0 * tan(pa), h0]]);
}

// Wheel generated by rolling one rack tooth through each gap (hobbing).
module wheel_2d() difference() {
    circle(r = rp_wheel + gm);
    for (i = [0 : wheel_n - 1]) rotate(i * 360 / wheel_n)
        for (t = [-36 : 1.5 : 36]) rotate(t) translate([-rp_wheel * t * PI / 180, -rp_wheel]) mirror([0, 1]) rack_2d([0]);
}

/* ---------- Parts ---------- */
module boss_pos() for (b = boss_ang) rotate(b) translate([boss_at, 0]) children();

module duct(w, l) {
    for (s = [-1, 1]) translate([s > 0 ? w / 2 : -w / 2 - duct_t, 0, 0]) cube([duct_t, l, z_in1]);
    translate([-w / 2 - duct_t, 0, 0]) cube([w + 2 * duct_t, l, wall]);   // far-wall side
}

module housing() difference() {
    union() {
        cylinder(r = bore_r + wall, h = z_in1);
        duct(throat_w, inlet_y);
        mirror([0, 1, 0]) duct(out_w, leg_y);
        for (s = [-1, 1]) translate([s > 0 ? out_w / 2 : -foot_w / 2, -leg_y, 0])
            cube([foot_w / 2 - out_w / 2, duct_t, z_in1]);
        boss_pos() cylinder(r = boss_r, h = z_in1);
    }
    translate([0, 0, z_in0]) cylinder(r = bore_r, h = z_in1);
    translate([-throat_w / 2, 0, z_in0]) cube([throat_w, inlet_y + 1, in_h + 1]);
    translate([-out_w / 2, -leg_y - 1, z_in0]) cube([out_w, leg_y + 1, in_h + 1]);
    translate([0, 0, -1]) cylinder(d = bear_d, h = wall + 2);
    boss_pos() translate([0, 0, z_in1 - insert_h]) cylinder(d = insert_d, h = insert_h + 1);
}

module vane() difference() {
    union() {
        cylinder(r = vane_r, h = shroud_t);
        cylinder(r = hub_r, h = vane_w);
        for (i = [0 : n_pockets - 1]) rotate(i * 360 / n_pockets)
            translate([0, -blade_t / 2, 0]) cube([vane_r, blade_t, vane_w]);
    }
    translate([0, 0, -1]) linear_extrude(vane_w + 2) axle_bore_2d();
}

module wheel() difference() {
    union() {
        translate([0, 0, hub_z0]) cylinder(r = cam_r0, h = wheel_z0 - hub_z0);
        translate([0, 0, cam_z[0]]) linear_extrude(cam_z[1] - cam_z[0])
            for (i = [0 : n_pockets - 1]) rotate(i * 360 / n_pockets) hull() {
                circle(r = 4);
                translate([cam_r1 - 2, 0]) circle(r = 2);
            }
        translate([0, 0, wheel_z0])
            linear_extrude(face, twist = -tan(atan(lead / (PI * 2 * rp_worm))) * face / rp_wheel * 180 / PI, slices = 8)
                wheel_2d();
    }
    translate([0, 0, -1]) linear_extrude(30) axle_bore_2d();
}

module worm() difference() {   // worm frame: axis = z, motor end at z = 0
    union() {
        linear_extrude(worm_l, twist = -360 * worm_l / lead, slices = ceil(worm_l * 4)) worm_2d();
        translate([0, 0, worm_l - 0.01]) cylinder(d = jour_d, h = jour_l);
    }
    translate([0, 0, -0.01]) tt_shaft_bore(shaft_in + 0.6);
}

// Motor frame placed in the drive frame: shaft along +X, can toward +Y, holes on +-Z.
module motor_frame() multmatrix([[0, 0, 1, motor_x], [-1, 0, 0, a], [0, -1, 0, zc], [0, 0, 0, 1]]) children();

module drive_wall() difference() {   // drive frame, on the cover
    union() {
        translate([wall_x - wall_t, a - 8, 0]) cube([wall_t, 32, zc + 12]);
        // one gusset, past the worm (a lower one would hit the worm or the wheel)
        translate([wall_x - 0.01, a + 22, 0]) rotate([90, 0, 0]) translate([0, 0, -2])
            linear_extrude(2) polygon([[0, 0], [10, 0], [0, zc + 12]]);
    }
    motor_frame() translate([0, 0, -1]) {
        cylinder(d = tt_shaft_d + 1.7, h = wall_t + 2);
        translate([tt_boss_dx, 0, 0]) cylinder(d = tt_boss_d + 0.6, h = wall_t + 2);
        for (s = [-1, 1]) translate([tt_hole_dx, s * tt_hole_dy / 2, 0]) cylinder(d = screw_d, h = wall_t + 2);
    }
}

module post_block(z0, z1) translate([post_x0, a - post_hw, z0]) cube([post_t, 2 * post_hw, z1 - z0]);
// Screws sit behind the journal pocket (x), so the inserts clear the journal hole.
module post_holes(d, z0, h) for (s = [-1, 1]) translate([post_x0 + post_t - insert_d / 2 - 1.9, a + s * 5, z0]) cylinder(d = d, h = h);
module journal_hole() translate([post_x0 - 1, a, zc]) rotate([0, 90, 0]) cylinder(d = jour_d + 0.5, h = jour_l + 1.5);

module post() difference() {   // lower half, on the cover
    post_block(0, zc);
    journal_hole();
    post_holes(insert_d, zc - insert_h, insert_h + 1);
}

module cap() difference() {    // upper half, drive frame
    post_block(zc, zc + 7);
    journal_hole();
    post_holes(screw_d, zc - 1, 9);
}

module cover() difference() {
    union() {
        translate([0, 0, -cover_t]) linear_extrude(cover_t) hull() {
            circle(r = boss_at + boss_r + 1);
            translate([-throat_w / 2 - duct_t, 0]) square([throat_w + 2 * duct_t, inlet_y]);
            translate([-out_w / 2 - duct_t, -leg_y]) square([out_w + 2 * duct_t, leg_y]);
        }
        rotate(drive_ang) { drive_wall(); post(); }
        for (s = [-1, 1]) translate([sw_x, s * sw_pitch / 2, 0]) cylinder(d = 2.1, h = 6, $fn = 16);
    }
    translate([0, 0, -cover_t - 1]) cylinder(d = bear_d, h = cover_t + 2);
    boss_pos() translate([0, 0, -cover_t - 1]) cylinder(d = screw_d, h = cover_t + 2);
}

module axle() {   // housing frame: z from under the far wall to the top of the wheel hub
    top = z_in1 + cover_t + wheel_z0 + face;
    translate([0, 0, -collar_t]) linear_extrude(collar_t) axle_2d(collar_d);
    linear_extrude(top) axle_2d();
}

module assembly() {
    color("Gainsboro") housing();
    color("Orange") translate([0, 0, z_in0 + side_gap]) vane();
    color("SteelBlue") axle();
    translate([0, 0, z_in1 + cover_t]) {
        color("LightGray", 0.9) cover();
        color("Orange") wheel();
        rotate(drive_ang) {
            color("Gold") translate([worm_x0, a, zc]) rotate([0, 90, 0]) worm();
            color("LightGray") cap();
            motor_frame() tt_motor();
        }
    }
}

if (mode == "assembly") rotate([90, 0, 0]) assembly();
else if (mode == "housing") housing();
else if (mode == "vane") vane();
else if (mode == "cover") translate([0, 0, cover_t]) cover();
else if (mode == "wheel") translate([0, 0, -hub_z0]) wheel();
else if (mode == "worm") worm();
else if (mode == "cap") translate([0, 0, -zc]) cap();
else if (mode == "axle") translate([0, 0, ax_flat]) rotate([90, 0, 0]) rotate([0, 90, 0]) translate([0, 0, collar_t]) axle();
