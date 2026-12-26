// spool_eyelet.scad
// Hanging filament guide for a BoxTurtle lane: a gooseneck on the enclosure's
// TOP FRONT rail. The strand leaves the spool's top, up and forward, into a
// rounded eyelet; a PTFE tube takes it round the gooseneck and down in front
// of the spool to the lane inlet. It replaces the freestanding inlet tube,
// whose tip rubbed on the flange, and whose short run from the spool let a
// wandering strand pull the spool sideways off its rollers. One per lane.
//
// Why a gooseneck: the roof is only ~80 above a 200 mm spool, and the strand
// has to end up going down, so a plain hanging hole would kink it over its
// edge. The bend curls the same way as the filament on the spool. The strand
// runs back to the spool's top/rear, so its free run is ~130-160 mm (echoed),
// even with the low roof.
//
// The tube is one piece: from its stop behind the eyelet to its seat in the
// lane inlet (cut length echoed). It leaves the arm pointing slightly forward,
// so the free part bows away from the flange. To change a spool, lift the
// tube's lower end out of the inlet and swing it aside: nothing printed hangs
// lower than a 200 mm spool lifted over the drive wheels (part "clash_exit";
// 2.4 to spare, so a bigger one has to be tilted out).
//
// Mount: 2x M3x8 into hammerhead T-nuts in the rail's inward slot, a key in
// the slot opening. Slide along the rail to centre it on the spool. The
// height is fixed, as high as the roof allows: lower only shortens the run
// and blocks the spool's way out.
//
// Geometry from upstream "BTE V1.0.step" (BoxTurtle-Enclosure CAD.zip, which
// has the BoxTurtle in it): top front rail Y -10..10, Z 330..350; lane inlet
// tubes at X 15 + 90n, Y 31.4, seated at Z 105.4; drive wheels r 23.7 at
// Y 45, Z 90.2; idlers r 9.3 at Y 210.4, Z 86.1.
//
// Frame (asm): x along the rail from the lane's centre, y into the enclosure
// from the rail's inner face (y = Y - 10), z up from the rail's top (z =
// Z - 350). The rail is y -20..0, z -20..0, its inner slot at z = -10.
//
// part = "arm"    (print: on its side, no supports)
//      | "eyelet" (print: mouth up, 0.12 layers; press into the arm)
//      | "asm" | "section" (cut at x = 0)
//      | "clash" / "clash_exit" (should be empty)
//
// Provenance: SHA inlaid in the arm's side (its bed face).

part = "arm";

// --- PTFE tube (the stock inlet's 4x3) ---
tube_od = 4;
tube_id = 3;
bore_d  = 4.5;     // slides round the bend

// --- Gooseneck (centreline) ---
bend_r  = 35;
top_z   = -6.5;    // top of the bend: 2 under the foam, 1 under the PolyDryer screws
front_y = 7;       // the bend's frontmost point, if it went on to vertical
in_a    = 45;      // eyelet axis below horizontal: mid-way between full and empty spool
out_a   = 16;      // tube leaves this far forward of straight down
band_o  = 4.5;     // material outside / inside the centreline
band_i  = 5;
half_w  = 7;       // arm half width
web_z   = -28;     // web's bottom edge

// --- Eyelet ---
lip_r   = 7;       // the bell's radius
spig_d  = 9;
spig_l  = 6;
rim_r   = 1.5;     // lip's outer edge
rib_in  = 0.12;    // crush ribs, radial
spig_clr = 0.1;    // radial

// --- Mount (as desiccant_tube.scad's hook) ---
plate_t = 6;
plate_top = -1.5;
plate_bot = -19.5;
plate_x1 = 27;     // lane 4's right corner clip starts at x = 31
bolts_x = [13, 22.5];
key_d   = 1.5;
key_h   = 5.6;
m3_d    = 3.4;
m3_head = 6.2;
m3_head_h = 3.2;

// --- Lane (from the STEP) ---
inlet   = [21.4, -244.6];   // tube's seat, y z
wheel   = [35, -259.8, 23.7];
idler   = [200.4, -263.9, 9.3];
spool_d = 200;     // the CAD's spool
spool_w = 70;      // outside                       ESTIMATE
wound_x = 30;      // strand's furthest from centre ESTIMATE
wound_r = [40, 95];         // empty, full          ESTIMATE

$fn = 96;

include <../lib/provenance.scad>
prov_mode   = "inlay";
prov_fields = "sha";

// --- Derived ---
c   = [front_y + bend_r, top_z - bend_r];          // bend centre
th0 = 90 - in_a;                                   // eyelet end
th1 = 180 - out_a;                                 // outlet end
function on(r, th) = c + r * [cos(th), sin(th)];
tube_top = on(bend_r, th0);                        // tube's stop
tube_out = on(bend_r, th1);
ax    = [cos(in_a), -sin(in_a)];                   // eyelet axis, outward
eye_l = spig_l + lip_r;
lip   = tube_top + eye_l * ax;                     // centre of the mouth
thr_r = tube_id / 2;
flange_r = thr_r + lip_r + rim_r;
boss_l = spig_l + half_w - spig_d / 2;             // the cone fills the boss's end

// spool centre on the wheel and idler, for flange radius r
function spool_c(r) =
    let (a = [wheel[0], wheel[1]], b = [idler[0], idler[1]],
         ra = r + wheel[2], rb = r + idler[2], d = norm(b - a), u = (b - a) / d,
         p = (d * d + ra * ra - rb * rb) / (2 * d), h = sqrt(ra * ra - p * p))
    a + p * u + h * [-u[1], u[0]];
sc = spool_c(spool_d / 2);

function run(p, r)  = sqrt(pow(norm(p - sc), 2) - r * r);
// strand's climb toward p from wound radius r
function climb(p, r) = atan2(p[1] - sc[1], sc[0] - p[0]) - asin(r / norm(p - sc));
function leave(p, r) = let (e = climb(p, r)) sc + r * [sin(e), cos(e)];

// free tube, outlet to inlet: cubic with both end directions
drop = norm(inlet - tube_out);
function hermite(t) =
    let (m0 = drop * [-sin(out_a), -cos(out_a)], m1 = drop * [0, -1])
    (2 * t * t * t - 3 * t * t + 1) * tube_out + (t * t * t - 2 * t * t + t) * m0
    + (3 * t * t - 2 * t * t * t) * inlet + (t * t * t - t * t) * m1;
tube_pts = [for (i = [0 : 60]) hermite(i / 60)];
function total(v, i = 0) = i >= len(v) ? 0 : v[i] + total(v, i + 1);
drop_l = total([for (i = [1 : 60]) norm(tube_pts[i] - tube_pts[i - 1])]);
tube_l = bend_r * (th1 - th0) * PI / 180 + drop_l;
flange_gap = min([for (p = tube_pts) norm(p - sc)]) - spool_d / 2 - tube_od / 2;

// lowest printed point, and a spool lifted just over the wheels
low_z  = min(on(bend_r - band_i, th1)[1], lip[1] - flange_r * cos(in_a));
exit_z = wheel[1] + wheel[2] + 0.5 + spool_d / 2;  // its centre

stock_tip = [21.4, -189.6];
echo(tube_cut_length = tube_l, tube_to_flange = flange_gap);
echo(run_full_empty = [run(lip, wound_r[1]), run(lip, wound_r[0])],
     climb_full_empty = [climb(lip, wound_r[1]), climb(lip, wound_r[0])]);
echo(side_angle_full = atan(wound_x / run(lip, wound_r[1])),
     side_angle_full_stock_inlet = atan(wound_x / run(stock_tip, wound_r[1])));
echo(exit_clearance = low_z - (exit_z + spool_d / 2));
assert(top_z + band_o <= plate_top, "bend too high for the roof");
assert(flange_gap > 3, "tube too close to the flange");
for (r = wound_r) assert(abs(climb(lip, r) - in_a) < 20, "eyelet not aimed at the spool");

module sector(r0, r1) polygon(concat(
    [for (i = [0 : 60]) on(r1, th0 + (th1 - th0) * i / 60)],
    [for (i = [60 : -1 : 0]) on(r0, th0 + (th1 - th0) * i / 60)]));

module arm_2d() {
    sector(bend_r - band_i, bend_r + band_o);
    // web under the bend
    intersection() {
        sector(0.01, bend_r);
        translate([0, web_z]) square([200, 100]);
    }
    // fill from the plate to the bend
    polygon(concat([[0, plate_bot], [0, plate_top], [c[0], top_z + band_o]],
                   [for (th = [92 : 4 : 156]) on(bend_r, th)]));
    // eyelet's boss
    translate(tube_top) rotate(-in_a) translate([-3, -half_w]) square([boss_l + 3, 2 * half_w]);
}

// frame at the tube's stop, +z out along the eyelet's axis
module at_eyelet() translate([0, tube_top[0], tube_top[1]]) rotate([-90 - in_a, 0, 0]) children();

// (y, z) profile extruded along x
module along_x(x0, x1) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();

module teardrop(r) {   // point toward +x, which prints up
    circle(r, $fn = 32);
    rotate(45) square(r);
    rotate(-45) square(r);
}

module mount_hole(d, h) rotate([-90, 0, 0]) linear_extrude(h) intersection() {
    teardrop(d / 2);
    square([d * 1.2, 2 * d], center = true);   // flat-topped: short bridge
}

module arm() {
    difference() {
        union() {
            along_x(-half_w, half_w) arm_2d();
            translate([-half_w, 0, plate_bot]) cube([half_w + plate_x1, plate_t, plate_top - plate_bot]);
            translate([-half_w, -key_d, -10 - key_h / 2]) cube([half_w + plate_x1, key_d + 0.01, key_h]);
        }
        // tube round the bend; past the outlet it only needs a clear edge
        translate([0, c[0], c[1]]) rotate([90, 0, 90]) rotate([0, 0, th0 - 0.5])
            rotate_extrude(angle = th1 - th0 + 1) translate([bend_r, 0]) circle(d = bore_d, $fn = 48);
        translate([0, tube_out[0], tube_out[1]]) rotate([-out_a, 0, 0])
            translate([0, 0, -0.01]) cylinder(d1 = bore_d + 2, d2 = bore_d, h = 2);
        // eyelet's socket
        at_eyelet() {
            cylinder(d = spig_d, h = boss_l + 1);
            translate([0, 0, spig_l]) cylinder(r1 = spig_d / 2, r2 = spig_d / 2 + 10, h = 10);
        }
        for (x = bolts_x) translate([x, 0, -10]) {
            translate([0, -key_d - 1, 0]) mount_hole(m3_d, plate_t + key_d + 2);
            translate([0, plate_t - m3_head_h, 0]) mount_hole(m3_head, m3_head_h + 1);
        }
    }
}

module arm_tag()   // on the bed face, reading from outside
    translate([-half_w, 31, -14]) rotate([90, 0, -90]) provenance(w = 47, h = 10);

module eyelet() {   // z = 0 against the tube's end, mouth up
    r0 = spig_d / 2 - spig_clr;
    zc = eye_l - rim_r;
    rotate_extrude() polygon(concat(
        [[thr_r, 0], [r0 - 0.4, 0], [r0, 0.4], [r0, spig_l - spig_clr],
         [flange_r, spig_l - spig_clr + flange_r - r0]],
        [for (a = [0 : 6 : 90]) [flange_r - rim_r + rim_r * cos(a), zc + rim_r * sin(a)]],
        [for (a = [90 : -2 : 0]) [thr_r + lip_r - lip_r * cos(a), spig_l + lip_r * sin(a)]]));
    for (k = [0 : 5]) rotate(k * 60) translate([spig_d / 2 + rib_in - 0.4, 0, 0.8])
        cylinder(r = 0.4, h = spig_l - 1.2, $fn = 16);
}

// --- Surroundings ---
module spool(ctr) translate([-spool_w / 2, ctr[0], ctr[1]]) rotate([0, 90, 0]) {
    for (x = [0, spool_w - 3]) translate([0, 0, x]) cylinder(d = spool_d, h = 3);
    cylinder(r = wound_r[1], h = spool_w);
}
module rail() difference() {
    translate([-45, -20, -20]) cube([90, 19.99, 20]);   // 0.01 off the plate, for "clash"
    translate([-46, -6, -13.1]) cube([92, 7, 6.2]);
}
module roof() {
    translate([-45, -6, 0]) cube([90, 226, 6]);
    for (x = [-7.9, -1.9], y = [17.4, 49.2]) translate([x, y, -1]) cube([5.8, 5.8, 1.1]);   // PolyDryer screws
}
module rollers() {
    for (x = [-42, 20]) translate([x, wheel[0], wheel[1]]) rotate([0, 90, 0]) cylinder(r = wheel[2], h = 22);
    translate([-43, idler[0], idler[1]]) rotate([0, 90, 0]) cylinder(r = idler[2], h = 86);
}
module prism() along_x(-45, 45)    // desiccant_prism.scad on the rear rail (y = 220)
    polygon([[220, -4], [158, -4], [227.5, -74], [227.5, -23], [220, -23]]);
module corner_clip() translate([31.2, -21.2, -22]) cube([36, 35, 31]);   // lane 4's
module free_tube() for (i = [1 : 60]) hull() for (p = [tube_pts[i - 1], tube_pts[i]])
    translate([0, p[0], p[1]]) sphere(d = tube_od, $fn = 16);
module strand(r, x) hull() {
    translate([0, tube_top[0], tube_top[1]] + spig_l * [0, ax[0], ax[1]]) sphere(d = 1.75, $fn = 12);
    translate([x, leave(lip, r)[0], leave(lip, r)[1]]) sphere(d = 1.75, $fn = 12);
}

module asm() {
    color("teal") arm();
    color("white") at_eyelet() eyelet();
    color("silver") rail();
    color("lightblue", 0.3) roof();
    color("dimgray") rollers();
    color("orange", 0.5) spool(sc);
    color("tan", 0.6) prism();
    color("skyblue") free_tube();
    color("red") for (r = wound_r, x = [-wound_x, 0, wound_x]) strand(r, x);
}

if (part == "arm") translate([0, 0, half_w]) rotate([0, -90, 0]) with_provenance() { arm(); arm_tag(); }
else if (part == "eyelet") eyelet();
else if (part == "asm") asm();
else if (part == "section") intersection() {
    asm();
    translate([0, -100, -400]) cube([100, 500, 500]);
}
else if (part == "clash") {
    intersection() {
        union() { arm(); at_eyelet() eyelet(); }
        union() { rail(); roof(); spool(sc); prism(); corner_clip(); }
    }
    intersection() { free_tube(); union() { rail(); spool(sc); } }
}
else if (part == "clash_exit") intersection() {   // a spool lifted over the wheels and out the front
    union() { arm(); at_eyelet() eyelet(); }
    hull() for (y = [sc[0], -120]) translate([-spool_w / 2, y, exit_z]) rotate([0, 90, 0])
        cylinder(d = spool_d, h = spool_w);
}
