// desiccant_prism.scad
// Triangular mesh container for loose desiccant beads, hooked straight into
// the BoxTurtle enclosure's rear top rail, inside, filling the corner over
// the spools. Two identical containers end to end fill the rail; each has a
// screw cap on a round neck at its +x end.
//
// The rear top rail (BoxTurtle-Enclosure "BTE V1.0.step": X -30..330,
// Y 230..250, Z 330..350) has the rear panel in its bottom slot and the top
// panel (on 3 mm foam) over its top. Its inward slot is free, and its
// profile (sliced from the STEP) is a 6.0 mouth narrowing to 5.0 between
// 1.6 lips, with a 10.5 tall cavity behind. No T-nuts: a tongue along the
// container's back passes through the mouth with the container held
// `lift` high, then drops: its neck rests on the lower lip and a barb hangs
// behind it. The container's weight, forward of the rail, pulls its top
// outward; the barb takes that, the back face bears on the rail below it.
// Off: lift 2.4, pull forward.
//
// Section: a right triangle in the corner, its top 4 under the top panel,
// its back on the rail face and then, below the rail, 1 mm off the rear
// panel, its hypotenuse facing the spools (and the room: the face to read
// the beads through). Walls are slotted (slot_w, under the 2-4 mm beads).
//
// Print: upright, closed end down, every wall vertical; the tongue too. At
// the top a shoulder lofts the triangle into the round neck (<= ~50 deg).
//
// Frame (asm): x along the rail (= the STEP's X), y into the enclosure from
// the rail's inner face (y = 230 - Y), z up from the rail's top face
// (z = Z - 350). The rail is y -20..0, z -20..0; its inner slot at z = -10.
// Container frame: the profile in XY as (y, z) of the asm frame, the length
// along +Z, the closed end at Z = 0.
//
// part = "body" | "cap" (top down) | "asm" | "lifted" | "section" |
//        "clash" / "clash_lifted" (should be empty) | "slot_test" (a 20 mm
//        length of the tongue, to check the fit in your rail)
//
// Provenance: SHA inlaid in the closed end (the body's bed face).

part = "body";

// --- Section (asm frame y, z) ---
ztop   = -4;      // under the foam (z 0) and the PolyDryer screws (-1), with lift room
leg_y  = 62;      // top face, from the rail face forward
leg_z  = 70;      // depth below ztop, at the back
back_y = -7.5;    // below the rail: 1 mm off the rear panel (y -8.5)
notch_z = -23;    // the step under the rail: 3 under its bottom (lift room)
prof = [[0, ztop], [leg_y, ztop], [back_y, ztop - leg_z], [back_y, notch_z], [0, notch_z]];
// the two convex pieces (for the shoulder's hull)
hyp_z0 = ztop - leg_z * leg_y / (leg_y - back_y);   // the hypotenuse at y = 0
piece_a = [[0, ztop], [leg_y, ztop], [0, hyp_z0]];
piece_b = [[back_y, notch_z], [0, notch_z], [0, hyp_z0], [back_y, ztop - leg_z]];

// --- Walls / mesh ---
wall    = 1.2;
floor_t = 1.6;
slot_w  = 1.0;
slot_h  = 10;
slot_pitch = 2.5;
row_gap = 2;
corner_m = 3;     // solid margin at each corner

// --- Tongue (hung position; slot mouth z -12.5..-7.5 behind the fillets) ---
lift    = 2.4;
tg_bot  = -12.5;  // neck on the lower lip
tg_top  = -10.0;  // 2.5 neck; raised by lift: -7.6, under the upper lip (-7.5)
lip_t   = 2.3;    // through the lip (back face at y -2.08)
barb_d  = 1.5;    // behind the lip
barb_bot = -14.3; // raised by lift: -11.9, over the lower lip (-12.5)

// --- Neck / thread / cap ---
neck_c  = [22.5, -26.5];   // the cap's top under ztop, its back clear of the rail
th_r    = 17;
th_e    = 0.6;
th_p    = 4;
th_clr  = 0.35;
neck_h  = 10;
neck_ri = th_r - th_e - wall;
cap_r   = th_r + 4.5;
cap_top = 1.6;
cap_skirt = neck_h - 0.5;
max_run = 1.2;    // shoulder run per rise (~50 deg)

// --- Length ---
total_l = 160;    // closed end to the cap's top; two fill x -14..314
far     = max([for (p = prof) norm(p - neck_c)]) - (th_r + th_e);
sh_h    = ceil(far / max_run);
body_l  = total_l - sh_h - neck_h - cap_top;
x0      = [-14, 154];

$fn = 96;

include <../lib/provenance.scad>
prov_mode   = "inlay";
prov_fields = "sha";

function area(p) = abs(0.5 * sum([for (i = [0 : len(p) - 1])
    let (a = p[i], b = p[(i + 1) % len(p)]) a[0] * b[1] - b[0] * a[1]]));
function sum(v) = len(v) == 0 ? 0 : v[0] + sum([for (i = [1 : len(v) - 1]) if (i < len(v)) v[i]]);
function perim(p) = sum([for (i = [0 : len(p) - 1]) norm(p[(i + 1) % len(p)] - p[i])]);
inner_area = area(prof) - perim(prof) * wall;
echo(str("desiccant_prism: body ", body_l, " + shoulder ", sh_h, ", ~",
         round((inner_area * body_l + inner_area * sh_h / 3) / 1000), " ml each"));
assert(neck_c[1] + cap_r + 0.8 + lift <= -1.5, "cap too high to lift out");

module thread(r, h) {
    linear_extrude(h, twist = -360 * h / th_p, slices = ceil(h / th_p * 48), convexity = 4)
        translate([th_e, 0]) circle(r);
}

module tongue() {
    polygon([[0.01, tg_bot], [-lip_t, tg_bot], [-lip_t, barb_bot + 0.5],
             [-lip_t - 0.5, barb_bot], [-lip_t - barb_d + 0.4, barb_bot],
             [-lip_t - barb_d, barb_bot + 0.4], [-lip_t - barb_d, tg_top - 0.4],
             [-lip_t - barb_d + 0.4, tg_top], [0.01, tg_top]]);
}

// slots across the edges that get them (top, hypotenuse, lower back)
slot_edges = [0, 1, 2];
module slots2d(stagger) {
    for (e = slot_edges) {
        a = prof[e]; b = prof[(e + 1) % len(prof)];
        L = norm(b - a); u = (b - a) / L;
        n = floor((L - 2 * corner_m) / slot_pitch);
        for (k = [0 : n - 1 - stagger]) {
            t = (L - (n - 1) * slot_pitch) / 2 + (k + stagger / 2) * slot_pitch;
            translate(a + u * t) rotate(atan2(u[1], u[0]))
                square([slot_w, 2 * wall + 2], center = true);
        }
    }
}

function rows(a, b) =
    let (n = max(1, floor((b - a + row_gap) / (slot_h + row_gap))),
         h = (b - a - (n - 1) * row_gap) / n)
    [for (i = [0 : n - 1]) [a + i * (h + row_gap), h]];

tag_c = [23, -15];   // on the floor, the widest band of the triangle
module floor_slots() {
    intersection() {
        offset(delta = -wall - 1.5) polygon(prof);
        difference() {
            for (z = [ztop - leg_z : slot_pitch : ztop])
                translate([back_y - 1, z - slot_w / 2]) square([leg_y - back_y + 2, slot_w]);
            translate(tag_c - [23, 6]) square([46, 12]);
        }
    }
}

module rail_zone(grow) {   // y < 0, z > notch_z, in the container frame
    translate([-50, notch_z - grow, body_l]) cube([50 + grow, 50, sh_h + 1]);
}

module body() {
    difference() {
        union() {
            linear_extrude(body_l) { polygon(prof); tongue(); }
            // shoulder: each convex piece lofted into the neck, kept out of
            // the rail's corner (and its lift room)
            difference() {
                for (pc = [piece_a, piece_b]) hull() {
                    translate([0, 0, body_l - 0.01]) linear_extrude(0.01) polygon(pc);
                    translate([0, 0, body_l + sh_h - 0.01]) linear_extrude(0.01)
                        translate(neck_c) circle(th_r + th_e);
                }
                rail_zone(0);
            }
            translate([neck_c[0], neck_c[1], body_l + sh_h - 0.02]) thread(th_r, neck_h + 0.02);
        }
        // cavity
        translate([0, 0, floor_t]) linear_extrude(body_l - floor_t + 0.01)
            offset(delta = -wall) polygon(prof);
        difference() {
            for (pc = [piece_a, piece_b]) hull() {
                translate([0, 0, body_l]) linear_extrude(0.01) offset(delta = -wall) polygon(pc);
                translate([0, 0, body_l + sh_h - 0.01]) linear_extrude(0.01)
                    translate(neck_c) circle(neck_ri);
            }
            rail_zone(wall);
        }
        translate([neck_c[0], neck_c[1], body_l + sh_h - 1]) cylinder(r = neck_ri, h = neck_h + 2);
        // rim chamfer
        translate([neck_c[0], neck_c[1], body_l + sh_h + neck_h - 1]) difference() {
            cylinder(r = th_r + 2, h = 2);
            cylinder(r1 = th_r + th_e, r2 = th_r - th_e - 0.3, h = 1.01);
        }
        // wall slots
        for (row = [for (i = [0 : len(rows(floor_t + 2, body_l - 2)) - 1])
                    concat(rows(floor_t + 2, body_l - 2)[i], [i % 2])])
            translate([0, 0, row[0]]) linear_extrude(row[1]) slots2d(row[2]);
        translate([0, 0, -1]) linear_extrude(floor_t + 2) floor_slots();
    }
}

module body_tag() {   // on the bed face, reading from outside
    translate([tag_c[0], tag_c[1], 0]) rotate([180, 0, 0]) provenance(w = 42, h = 10);
}

module cap() {
    difference() {
        union() {
            cylinder(r = cap_r, h = cap_top + cap_skirt);
            for (k = [0 : 29]) rotate(k * 12) translate([cap_r, 0, 1])
                cylinder(r = 0.8, h = cap_top + cap_skirt - 2, $fn = 12);
        }
        translate([0, 0, cap_top]) thread(th_r + th_clr, cap_skirt + 1);
        translate([0, 0, cap_top + cap_skirt - 1])
            cylinder(r1 = th_r - th_e + th_clr, r2 = th_r + th_e + th_clr + 0.8, h = 1.01);
        translate([0, 0, -1]) linear_extrude(cap_top + 2) intersection() {
            circle(th_r - th_e - 1.5);
            for (y = [-th_r : slot_pitch : th_r]) translate([-th_r, y - slot_w / 2]) square([2 * th_r, slot_w]);
        }
        difference() {
            translate([0, 0, -0.01]) cylinder(r = cap_r + 2, h = 0.8);
            translate([0, 0, -0.02]) cylinder(r1 = cap_r - 0.8, r2 = cap_r + 0.8, h = 1.6);
        }
    }
}

// --- Enclosure around the rail (from the STEP) ---
$sec = false;
show_spools = true;
module sec() {
    if ($sec) intersection() {
        children();
        translate([x0[0] + 40, -60, -300]) cube([2, 400, 320]);
    }
    else children();
}
spool_y = 230 - 140.1;   // 200 mm spool on the BoxTurtle's wheel and idler
spool_z = 169.4 - 350;
module enclosure() {
    color("silver") sec() difference() {   // rear top rail, its inward slot as sliced
        translate([-30, -20, -20]) cube([360, 20, 20]);
        translate([-31, 0, 0]) rotate([90, 0, 90]) linear_extrude(362) polygon([
            [0.01, -13], [-0.5, -12.5], [-1.58, -12.5], [-2.08, -13], [-2.08, -15.25],
            [-2.93, -15.6], [-5.52, -13.01], [-6.4, -10.89], [-6.4, -9.11], [-5.52, -6.99],
            [-2.93, -4.4], [-2.08, -4.75], [-2.08, -7], [-1.58, -7.5], [-0.5, -7.5], [0.01, -7]]);
        translate([-31, -10 - 3.1, -6]) cube([362, 6.2, 6.1]);     // top slot
        translate([-31, -10 - 3.1, -20.1]) cube([362, 6.2, 6.1]);  // bottom slot
    }
    color("lightblue", 0.5) sec() translate([-35.5, -11.5, -265]) cube([371, 3, 251.4]);  // rear panel
    color("tan") sec() translate([-37, -6.4, 0]) cube([372, 232.4, 3]);                  // foam
    color("lightblue", 0.5) sec() translate([-37, -6.4, 3]) cube([372, 232.4, 3]);       // top panel
    color("dimgray") sec() for (x = [7.1, 83.1, 109.1, 185.1, 211.1, 287.1])              // PolyDryer screws
        translate([x, 230 - 212.9, -1]) cube([5.7, 5.7, 1]);
    color("gray") sec() for (x = [-52.3, 315.2])                                         // corner covers
        translate([x, 230 - 253.3, -22]) cube([37.1, 37.1, 31]);
    if (show_spools) color("orange", 0.6) sec() for (xc = [15, 105, 195, 285])            // spools, 200 x 70
        translate([xc, spool_y, spool_z]) rotate([0, 90, 0]) {
            for (s = [-1, 1]) translate([0, 0, s * 33.5 - 1.5]) cylinder(r = 100, h = 3);
            translate([0, 0, -33.5]) cylinder(r = $sec ? 100 : 55, h = 67);
        }
}

module placed(i, up = 0, fwd = 0) {   // container i in the asm frame
    module at() multmatrix([[0, 0, 1, x0[i]], [1, 0, 0, fwd], [0, 1, 0, up], [0, 0, 0, 1]]) children();
    color("lightcyan", 0.8) sec() at() render() body();
    color("skyblue", 0.9) sec() at()   // threads in phase
        translate([neck_c[0], neck_c[1], body_l + sh_h + neck_h + cap_top])
            rotate([180, 0, 0]) rotate(180) render() cap();
}

module parts(up = 0, fwd = 0) { placed(0, up, fwd); placed(1); }

if (part == "body") with_provenance() { body(); body_tag(); }
else if (part == "cap") cap();
else if (part == "slot_test") difference() {
    linear_extrude(20) { translate([0, -16]) square([8, 14]); tongue(); }
}
else if (part == "asm") { parts(); enclosure(); }
else if (part == "lifted") { parts(lift); enclosure(); }
else if (part == "section") { $sec = true; parts(); enclosure(); }
else if (part == "clash") intersection() { parts(); enclosure(); }
else if (part == "clash_lifted") intersection() { union() { parts(lift); parts(lift, 4); } enclosure(); }
