// spool_guide.scad
// Hanging filament guide for a BoxTurtle lane, one piece: a round saddle
// between two cheeks, bolted under the enclosure's TOP FRONT rail. The strand
// leaves the spool's top, up and forward, slides over the saddle and drops
// straight to the lane inlet. No tube, no moving parts. One per lane.
//
// It takes over from a tall inlet tube standing in front of the spool, whose
// tip rubbed on the flange, and whose short run from the spool let a wandering
// strand pull the spool sideways off its rollers. The saddle is a plain
// cylinder, so the strand is free to shift along it and its sideways angle is
// spread over the whole run, spool to inlet (~400 mm). The inlet keeps a short
// tube and its flared tip (tube_l), below the flange's widest point.
//
// The cheeks flare out at 45 deg, so nothing catches a strand riding up them,
// and stop 1.5 under the roof foam: less than the filament, so a slack strand
// can't get out over the saddle.
//
// Mount: 2x M3x8 up into hammerhead T-nuts in the rail's BOTTOM slot, heads
// down, reached through the open door. The part's inside corner sits against
// the rail's inner bottom edge, which keeps it square. Slide along the rail
// to centre it over the inlet.
//
// Nothing hangs lower than a 200 mm spool lifted over the drive wheels
// (part "clash_exit").
//
// Geometry from upstream "BTE V1.0.step" (BoxTurtle-Enclosure CAD.zip, which
// has the BoxTurtle in it): top front rail Y -10..10, Z 330..350; lane inlet
// tubes at X 15 + 90n, Y 31.4, seated at Z 105.4; drive wheels r 23.7 at
// Y 45, Z 90.2; idlers r 9.3 at Y 210.4, Z 86.1.
//
// Frame (asm): x along the rail from the lane's centre, y into the enclosure
// from the rail's inner face (y = Y - 10), z up from the rail's top (z =
// Z - 350). The rail is y -20..0, z -20..0, its bottom slot at y = -10.
//
// part = "guide" (print: on its side, no supports; the layer lines run the
//                 way the filament slides)
//      | "asm" | "section" (cut at x = 0)
//      | "clash" / "clash_strand" / "clash_exit" (should be empty)
//
// Provenance: SHA inlaid in one cheek's side (the bed face).

part = "guide";

// --- Saddle ---
sad_r   = 28;
sad_w   = 20;      // half width of the saddle's floor
front_y = 18;      // its front: the strand drops from here to the inlet
sad_top = -5;      // room to thread the filament under the roof
bot_z   = -34;     // everything stops here

// --- Cheeks ---
flare   = 6;       // depth, and spread: 45 deg
cheek_t = 3;       // past the flare
top_z   = -1.5;    // under the foam (z 0) and the PolyDryer screws (-1)
arm_bot = -26;

// --- Mount ---
wall_t  = 3;       // on the rail's inner face
flange_t = 6;      // under the rail
flange_y = -18;
bolts_x = [-18, 18];
m3_d    = 3.4;
m3_head = 6.2;
m3_head_h = 3.2;

// --- Lane (from the STEP) ---
inlet   = [21.4, -244.6];   // tube's seat, y z
tube_l  = 25;               // inlet tube, cut down from the stock 50
tip_h   = 5;                // the flared tip past the tube's end
wheel   = [35, -259.8, 23.7];
idler   = [200.4, -263.9, 9.3];
spool_d = 200;     // the CAD's spool
spool_w = 70;      // outside                       ESTIMATE
wound_x = 30;      // strand's furthest from centre ESTIMATE
wound_r = [40, 95];         // empty, full          ESTIMATE
fil_d   = 1.75;

$fn = 360;         // the filament slides across the saddle's facets

include <../lib/provenance.scad>
prov_mode   = "inlay";
prov_fields = "sha";

// --- Derived ---
c      = [front_y + sad_r, sad_top - sad_r];   // saddle's axis
half_w = sad_w + flare + cheek_t;
tip    = [inlet[0], inlet[1] + tube_l + tip_h];
strand_r = sad_r + fil_d / 2;

// spool centre on the wheel and idler, for flange radius r
function spool_c(r) =
    let (a = [wheel[0], wheel[1]], b = [idler[0], idler[1]],
         ra = r + wheel[2], rb = r + idler[2], d = norm(b - a), u = (b - a) / d,
         p = (d * d + ra * ra - rb * rb) / (2 * d), h = sqrt(ra * ra - p * p))
    a + p * u + h * [-u[1], u[0]];
sc = spool_c(spool_d / 2);

// strand's climb from wound radius r, tangent over the spool and the saddle
function climb(r) = let (v = c - sc) atan2(v[1], -v[0]) - asin((r - strand_r) / norm(v));
function run(r)   = sqrt(pow(norm(c - sc), 2) - pow(r - strand_r, 2));
// angle round the saddle where the strand leaves for the inlet's tip
off_a  = let (v = tip - c) 360 + atan2(v[1], v[0]) - acos(strand_r / norm(v));
drop_l = sqrt(pow(norm(tip - c), 2) - strand_r * strand_r);
function on(th) = c + strand_r * [cos(th), sin(th)];
function path(r) = concat(   // (y, z), spool to tip
    [let (e = climb(r)) sc + r * [sin(e), cos(e)]],
    [for (i = [0 : 24]) on(90 - climb(r) + (off_a - 90 + climb(r)) * i / 24)],
    [tip]);
function wrap_l(r) = strand_r * (off_a - 90 + climb(r)) * PI / 180;
function len_l(r)  = run(r) + wrap_l(r) + drop_l;

exit_z = wheel[1] + wheel[2] + 0.5 + spool_d / 2;  // spool centre, just over the wheels

for (r = wound_r) echo(wound_r = r, run = run(r), climb = climb(r), wrap = off_a - 90 + climb(r),
    side_free = atan(wound_x / len_l(r)), side_if_held_at_saddle = atan(wound_x / run(r)),
    x_at_saddle = wound_x * (1 - run(r) / len_l(r)));
flange_gap = min([for (i = [0 : 100]) norm(on(off_a) + (tip - on(off_a)) * i / 100 - sc)])
    - spool_d / 2 - fil_d / 2;
echo(strand_to_flange = flange_gap, exit_clearance = bot_z - (exit_z + spool_d / 2));
assert(-top_z < fil_d, "a slack strand could get over the cheeks");
assert(on(off_a)[1] > bot_z, "strand would leave over the saddle's bottom edge");
assert(half_w < 31, "hits lane 4's corner clip");

module above(z) translate([-100, z]) square([400, 200]);

module body_2d() {
    intersection() {   // cheeks and saddle
        translate(c) circle(sad_r + flare + 0.6);   // past the flare's rim: no slivers
        above(bot_z);
        translate([-100, top_z - 200]) square([400, 200]);
    }
    translate([0, arm_bot]) square([c[0], top_z - arm_bot]);
    translate([flange_y, -20 - flange_t]) square([wall_t - flange_y, flange_t]);
}

module core_2d() intersection() {   // lightening, through
    translate(c) circle(sad_r - 5);
    translate([-100, bot_z + 4]) square([400, 14]);
}

// (y, z) profile extruded along x, centred
module along_x(w) rotate([90, 0, 90]) linear_extrude(w, center = true) children();

module groove() intersection() {   // everything the strand can reach
    translate([0, c[0], c[1]]) rotate([0, 90, 0]) rotate_extrude() polygon([
        [sad_r, -sad_w], [sad_r + flare, -sad_w - flare], [150, -sad_w - flare],
        [150, sad_w + flare], [sad_r + flare, sad_w + flare], [sad_r, sad_w]]);
    translate([-100, wall_t, -200]) cube([200, 300, 300]);
}

// bolt hole along z, flat-topped toward +x (which prints up)
module bolt_hole(d, h) linear_extrude(h) intersection() {
    union() { circle(d = d, $fn = 32); rotate(45) translate([0, -d / 2]) square(d / 2);
              rotate(-45) square(d / 2); }
    square([d * 1.1, 2 * d], center = true);
}

module guide() difference() {
    along_x(2 * half_w) body_2d();
    groove();
    along_x(2 * half_w + 2) core_2d();
    for (x = bolts_x) translate([x, -10, -20 - flange_t - 1]) {
        bolt_hole(m3_d, flange_t + 2);
        bolt_hole(m3_head, m3_head_h + 1);
    }
}

module guide_tag()   // on the bed face, reading from outside
    translate([-half_w, 26.5, -9]) rotate([90, 0, -90]) provenance(w = 47, h = 10);

// --- Surroundings ---
module spool(ctr) translate([-spool_w / 2, ctr[0], ctr[1]]) rotate([0, 90, 0]) {
    for (x = [0, spool_w - 3]) translate([0, 0, x]) cylinder(d = spool_d, h = 3);
    cylinder(r = wound_r[1], h = spool_w);
}
module rail() difference() {   // 0.01 off the part, for "clash"
    translate([-45, -20, -19.99]) cube([90, 19.99, 19.99]);
    translate([-46, -6, -13.1]) cube([92, 7, 6.2]);
    translate([-46, -13.1, -21]) cube([92, 6.2, 7]);
}
module roof() {
    translate([-45, -6, 0]) cube([90, 226, 6]);
    for (x = [-7.9, -1.9], y = [17.4, 49.2]) translate([x, y, -1]) cube([5.8, 5.8, 1.1]);   // PolyDryer screws
}
module rollers() {
    for (x = [-42, 20]) translate([x, wheel[0], wheel[1]]) rotate([0, 90, 0]) cylinder(r = wheel[2], h = 22);
    translate([-43, idler[0], idler[1]]) rotate([0, 90, 0]) cylinder(r = idler[2], h = 86);
}
module prism() rotate([90, 0, 90]) linear_extrude(90, center = true)   // desiccant_prism.scad, rear rail
    polygon([[220, -4], [158, -4], [227.5, -74], [227.5, -23], [220, -23]]);
module door() translate([-45, -42, -270]) cube([90, 20, 270]);    // closed, its frame
module corner_clip() translate([31.2, -21.2, -22]) cube([36, 35, 31]);   // lane 4's
module inlet_tube() translate([0, inlet[0], inlet[1]]) {
    cylinder(d = 4, h = tube_l + 1);
    translate([0, 0, tube_l]) cylinder(d1 = 6, d2 = 8, h = tip_h);
}
module strand(r, x, d = fil_d) {   // straight when unrolled
    p = path(r);
    s = concat([0], [for (i = [0 : 24]) run(r) + wrap_l(r) * i / 24], [len_l(r)]);
    for (i = [1 : len(p) - 1]) hull() for (j = [i - 1, i])
        translate([x * (1 - s[j] / len_l(r)), p[j][0], p[j][1]]) sphere(d = d, $fn = 12);
}

module asm() {
    color("teal") guide();
    color("silver") rail();
    color("lightblue", 0.3) roof();
    color("dimgray") rollers();
    color("orange", 0.5) spool(sc);
    color("tan", 0.6) prism();
    color("white") inlet_tube();
    color("red") for (r = wound_r, x = [-wound_x, 0, wound_x]) strand(r, x);
}

if (part == "guide") translate([0, 0, half_w]) rotate([0, -90, 0]) with_provenance() { guide(); guide_tag(); }
else if (part == "asm") asm();
else if (part == "section") intersection() {
    asm();
    translate([0, -100, -400]) cube([100, 500, 500]);
}
else if (part == "clash") intersection() {
    guide();
    union() { rail(); roof(); spool(sc); prism(); door(); corner_clip(); }
}
else if (part == "clash_strand") intersection() {   // thinned: it touches the saddle by design
    union() for (r = wound_r, x = [-wound_x, 0, wound_x]) strand(r, x, fil_d - 0.3);
    union() { guide(); rail(); roof(); prism(); door(); }
}
else if (part == "clash_exit") intersection() {   // a spool lifted over the wheels and out the front
    guide();
    hull() for (y = [sc[0], -120]) translate([-spool_w / 2, y, exit_z]) rotate([0, 90, 0])
        cylinder(d = spool_d, h = spool_w);
}
