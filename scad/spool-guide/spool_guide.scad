// spool_guide.scad
// Hanging filament guide for a BoxTurtle lane, one piece, no hardware: a
// round saddle with funnel sides, hooked into the enclosure's TOP FRONT rail
// like a french cleat. The strand leaves the spool's top, up and forward,
// slides over the saddle while the sides bring it in from about the spool's
// width to ~5 mm, and drops straight to the lane inlet. One per lane.
//
// It takes over from a tall inlet tube standing in front of the spool, whose
// tip rubbed on the flange, and whose short run from the spool let a wandering
// strand pull the spool sideways off its rollers. The inlet keeps a short
// tube and its flared tip (tube_l), below the flange's widest point.
//
// Two arms reach the rail with nothing between them, so off the rail the
// guide is open at the front: load the lane first, then slip the guide under
// the strand, lift it and hook it on. The rail closes the opening.
//
// Hook: as desiccant_prism.scad's tongue, in the rail's inward slot. Hold
// the guide `lift` high, push it in, let it drop: the neck rests on the lower
// lip and a barb hangs behind it. The strand pulls down and into the
// enclosure, which only seats it harder. Off: lift, pull.
//
// Shape: each side's outside is a flat footprint (path) at |x| = half_w that
// swells toward the middle, never flatter than 45 deg; the funnel's walls lean
// out at fun_s. So it prints on its side without supports, the layer lines
// running the way the filament slides.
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
// part = "guide" (print orientation)
//      | "asm" | "section" (cut at x = 0)
//      | "clash" / "clash_lifted" / "clash_strand" / "clash_capture"
//        (should be empty; capture: the strand's way in, off the rail)
//
// Provenance: SHA inlaid in one side (the bed face).

part = "guide";

// --- Saddle ---
sad_r   = 30;
sad_top = -10;     // floor's top: 6 deep there
front_y = 10;      // its front: the strand drops from here to the inlet
shell   = 7;       // under the floor
// Round the axis, from +y over the top. The strand comes off the spool's far
// side, never straight up: it lands at 36 (empty) to 55 (full), or 25 at the
// worst (160 mm spool, 50 mm hub), so the back stops short of that.
end_a   = [15, 190];

// --- Funnel: floor half width and corner radius, wide end to throat ---
fun_w   = [16, 1];
fun_r   = [8, 2];
fun_a   = [40, 172];
fun_s   = 0.85;    // walls: x per depth (50 deg overhang)

// --- Sides ---
half_w  = 30.5;    // the outer lanes' corner clips are at 31.2
top_z   = -4;      // lift room under the PolyDryer screws (-1)
soft    = 10;      // rounds the swell's crest
// footprint: [y, z, radius], a smooth curve through these
path = [[-8, -12, 8.5], [14, -12, 8.5], [38, -12.5, 9], [52, -18, 9], [61, -25.5, 8], [66, -32, 6]];

// --- Tongue (desiccant_prism.scad's, with a thicker barb: far less length) ---
lift    = 2.4;
tg_bot  = -12.5;
tg_top  = -10.0;
lip_t   = 2.3;
barb_d  = 2.2;
barb_ch = 0.8;     // clears the slot's slanted floor
barb_bot = -14.3;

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

$fn = 96;

include <../lib/provenance.scad>
prov_mode   = "inlay";
prov_fields = "sha";

// --- Derived ---
c      = [front_y + sad_r, sad_top - sad_r];   // saddle's axis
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
function on(th) = c + strand_r * [cos(th), sin(th)];
function path_yz(r) = concat(   // spool to tip
    [let (e = climb(r)) sc + r * [sin(e), cos(e)]],
    [for (i = [0 : 24]) on(90 - climb(r) + (off_a - 90 + climb(r)) * i / 24)],
    [tip]);
function wrap_l(r) = strand_r * (off_a - 90 + climb(r)) * PI / 180;
function free_l(r) = run(r) + wrap_l(r);       // spool to the throat's end

for (r = wound_r) echo(wound_r = r, run = run(r), climb = climb(r), wrap = off_a - 90 + climb(r),
    side_angle = atan(wound_x / free_l(r)), x_at_saddle = wound_x * wrap_l(r) / free_l(r));
flange_gap = min([for (i = [0 : 100]) norm(on(off_a) + (tip - on(off_a)) * i / 100 - sc)])
    - spool_d / 2 - fil_d / 2;
echo(strand_to_flange = flange_gap, off_a = off_a);
assert(off_a < end_a[1] - 3, "strand would leave over the saddle's end");
assert(90 - climb(wound_r[0]) > end_a[0] + 10, "strand would arrive under the saddle's end");
assert(half_w < 31.2, "hits the outer lanes' corner clips");

// --- Funnel ---
function ease(a) = let (t = min(1, max(0, (a - fun_a[0]) / (fun_a[1] - fun_a[0])))) t * t * (3 - 2 * t);
function mix(v, a) = v[0] + (v[1] - v[0]) * ease(a);
wall_a = atan(1 / fun_s);           // where the corner's arc meets the wall
// half section at angle a: [depth, x], the floor's corner out to the far end
function half_sec(a) =
    let (w = mix(fun_w, a), r = mix(fun_r, a), hk = r * (1 - cos(wall_a)), xk = w + r * sin(wall_a))
    concat([for (i = [0 : 10]) let (t = wall_a * i / 10) [r * (1 - cos(t)), w + r * sin(t)]],
           [[70, xk + fun_s * (70 - hk)]]);
function sec(a) = let (s = half_sec(a), n = len(s))
    concat(s, [for (i = [n - 1 : -1 : 0]) [s[i][0], -s[i][1]]]);

module funnel() {   // the space the strand can use, out past the rail and roof
    as = [for (a = [end_a[0] - 25 : 1.5 : end_a[1] + 25]) a];
    m = len(as); n = len(sec(0));
    pts = [for (a = as, p = sec(a)) [p[1], c[0] + (sad_r + p[0]) * cos(a), c[1] + (sad_r + p[0]) * sin(a)]];
    polyhedron(pts, concat(
        [[for (j = [0 : n - 1]) j]],
        [[for (j = [n - 1 : -1 : 0]) (m - 1) * n + j]],
        [for (i = [0 : m - 2], j = [0 : n - 1]) let (k = (j + 1) % n)
            each [[i * n + j, (i + 1) * n + j, (i + 1) * n + k], [i * n + j, (i + 1) * n + k, i * n + k]]]),
        convexity = 6);
}

// --- Body ---
function knot(i) = i < 0 ? 2 * path[0] - path[1]
    : i >= len(path) ? 2 * path[len(path) - 1] - path[len(path) - 2] : path[i];
function catmull(i, t) = let (a = knot(i - 1), b = knot(i), d = knot(i + 1), e = knot(i + 2))
    b + t / 2 * (d - a + t * (2 * a - 5 * b + 4 * d - e + t * (3 * b - 3 * d + e - a)));
curve = concat([for (i = [0 : len(path) - 2], k = [0 : 5]) catmull(i, k / 6)], [path[len(path) - 1]]);
// growth of the footprint, u in from the outside face: 45 deg, easing to flat
function swell(u) = let (s = max(0, u - (half_w - soft))) u - s * s / (2 * soft);
module barrel(p) translate([0, p[0], p[1]]) rotate([0, 90, 0]) rotate_extrude($fn = 72)
    polygon(concat([[0, -half_w]],
        [for (i = [-16 : 16]) let (x = half_w * sign(i) * (1 - pow(1 - abs(i) / 16, 1.5))) [p[2] + swell(half_w - abs(x)), x]],
        [[0, half_w]]));

module saddle_2d() {   // everything from the shell's inside out, with round ends
    ri = sad_r - shell;
    difference() {
        polygon(concat([c], [for (i = [0 : 40]) let (a = end_a[0] + (end_a[1] - end_a[0]) * i / 40)
            c + 150 * [cos(a), sin(a)]]));
        translate(c) circle(ri);
    }
    // 0.2 under the floor, so the funnel's cut leaves no slivers
    for (a = end_a) translate(c + (sad_r - shell / 2 - 0.2) * [cos(a), sin(a)]) circle(shell / 2);
}

module tongue_2d() polygon([
    [0.01, tg_bot], [-lip_t, tg_bot], [-lip_t, barb_bot + 0.5], [-lip_t - 0.5, barb_bot],
    [-lip_t - barb_d + barb_ch, barb_bot], [-lip_t - barb_d, barb_bot + barb_ch],
    [-lip_t - barb_d, tg_top - 0.4], [-lip_t - barb_d + 0.4, tg_top], [0.01, tg_top]]);

// (y, z) profile extruded along x, centred
module along_x(w) rotate([90, 0, 90]) linear_extrude(w, center = true) children();

module guide() difference() {
    union() {
        intersection() {
            for (i = [1 : len(curve) - 1]) hull() { barrel(curve[i - 1]); barrel(curve[i]); }
            along_x(2 * half_w) intersection() {
                saddle_2d();
                translate([0, top_z - 200]) square([200, 200]);
            }
        }
        along_x(2 * half_w) tongue_2d();
    }
    funnel();
}

module guide_tag()   // on the bed face, reading from outside
    translate([-half_w, 25, -12]) rotate([90, 0, -90]) provenance(w = 47, h = 10);

// --- Surroundings ---
module spool(ctr) translate([-spool_w / 2, ctr[0], ctr[1]]) rotate([0, 90, 0]) {
    for (x = [0, spool_w - 3]) translate([0, 0, x]) cylinder(d = spool_d, h = 3);
    cylinder(r = wound_r[1], h = spool_w);
}
module rail() difference() {   // inner slot as sliced from the STEP; 0.01 off the part, for "clash"
    translate([-45, -20, -20]) cube([90, 19.99, 20]);
    along_x(92) polygon([
        [0.01, -13], [-0.5, -12.51], [-1.58, -12.51], [-2.08, -13], [-2.08, -15.25],
        [-2.93, -15.6], [-5.52, -13.01], [-6.4, -10.89], [-6.4, -9.11], [-5.52, -6.99],
        [-2.93, -4.4], [-2.08, -4.75], [-2.08, -7], [-1.58, -7.5], [-0.5, -7.5], [0.01, -7]]);
}
module roof() {
    translate([-45, -6, 0]) cube([90, 226, 6]);
    for (x = [-7.9, -1.9], y = [17.4, 49.2]) translate([x, y, -1]) cube([5.8, 5.8, 1.1]);   // PolyDryer screws
}
module rollers() {
    for (x = [-42, 20]) translate([x, wheel[0], wheel[1]]) rotate([0, 90, 0]) cylinder(r = wheel[2], h = 22);
    translate([-43, idler[0], idler[1]]) rotate([0, 90, 0]) cylinder(r = idler[2], h = 86);
}
module prism() along_x(90)   // desiccant_prism.scad, rear rail
    polygon([[220, -4], [158, -4], [227.5, -74], [227.5, -23], [220, -23]]);
module corner_clips() for (s = [-1, 1]) translate([s * 49.2 - 18, -21.2, -22]) cube([36, 35, 31]);
module inlet_tube() translate([0, inlet[0], inlet[1]]) {
    cylinder(d = 4, h = tube_l + 1);
    translate([0, 0, tube_l]) cylinder(d1 = 6, d2 = 8, h = tip_h);
}
module strand(r, x, d = fil_d) {   // straight when unrolled, spool to throat
    p = path_yz(r);
    s = concat([0], [for (i = [0 : 24]) run(r) + wrap_l(r) * i / 24], [free_l(r)]);
    for (i = [1 : len(p) - 1]) hull() for (j = [i - 1, i])
        translate([x * (1 - s[j] / free_l(r)), p[j][0], p[j][1]]) sphere(d = d, $fn = 12);
}
module surroundings() { rail(); roof(); spool(sc); prism(); corner_clips(); }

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
else if (part == "clash") intersection() { guide(); surroundings(); }
else if (part == "clash_lifted") intersection() {   // up, then out
    union() for (y = [0 : 1 : 5]) translate([0, y, lift]) guide();
    surroundings();
}
else if (part == "clash_strand") intersection() {   // thinned: it touches the saddle by design
    union() for (r = wound_r, x = [-wound_x, 0, wound_x]) strand(r, x, fil_d - 0.3);
    union() { guide(); rail(); roof(); prism(); }
}
else if (part == "clash_capture") intersection() {   // the strand coming in from the front and above
    // steeper than the strand's climb off an empty spool
    union() for (r = wound_r, k = [0 : 1 : 60]) translate([0, -k / 2, k]) strand(r, 0, fil_d - 0.3);
    guide();
}
