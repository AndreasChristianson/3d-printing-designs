// desiccant_tube.scad
// Mesh tube for loose desiccant beads, with a screw-on cap, hung on two hooks
// from the BoxTurtle enclosure's rear top rail, inside. Two tubes end to end
// fill the rail.
//
// The rear top rail (BoxTurtle-Enclosure "BTE V1.0.step": X -30..330,
// Y 230..250, Z 330..350) has the rear panel in its bottom slot and the top
// panel (on 3 mm foam) over its top, so the hooks bolt to its INWARD slot
// with an M3x8 into a hammerhead T-nut, a key in the slot opening stopping
// them turning. Each hook hangs an open-top cradle below the rail. The tube
// rests in it, in front of the rail and below it, and lifts straight up and
// out (15.5 mm clears the cradle; there is room for 18) to refill. Two ridges
// on the tube straddle each hook so it can't walk along the rail.
//
// Mesh: vertical slots (slot_w, under the 2-4 mm beads) in a thin clear wall,
// in staggered rows, plus slotted end faces. Fine dust can still get out.
//
// Frame (hook, asm): x along the rail (= the STEP's X), y into the enclosure
// from the rail's inner face (y = 230 - Y), z up from the rail's top face
// (z = Z - 350). The rail is y -20..0, z -20..0; its inner slot is at
// z = -10.
// Tube/cap frame: z along the tube axis, the closed end at z = 0.
//
// part = "tube" (upright, closed end down) | "cap" (top down) | "hook" (on
//        its side) | "asm" (two tubes, four hooks and the enclosure
//        around them) | "lifted" (asm with a tube lifted out) |
//        "clash" (the parts that hit the enclosure, should be empty) |
//        "clash_lifted"
//
// Provenance: SHA inlaid in the cap's top (its bed face), across a solid
// strip between the slots.

part = "tube";

// --- Tube ---
tube_r  = 20;     // OD 40 (~160 ml); 25 for OD 50 (~240 ml)
wall    = 1.2;    // thin, clear
tube_l  = 150;    // closed end to the neck's rim
floor_t = 1.6;
slot_w  = 1.0;    // under the smallest whole bead (2 mm)
slot_h  = 10;
slot_pitch = 2.5; // around the outside: 1.5 mm ribs
row_gap = 2;      // solid hoop between rows
band_z  = [35, 115];   // hook bands, from the closed end
band_hw = 9.5;    // solid band half-width (holds the ridges)

// --- Thread (eccentric circle twisted into a 1-start round thread) ---
th_r    = tube_r - 1;   // base circle
th_e    = 0.6;    // eccentricity: thread depth = 2 * th_e
th_p    = 4;      // pitch
th_clr  = 0.35;   // radial
neck_h  = 10;
neck_ri = th_r - th_e - wall;   // 17.2
shoulder_h = 3;

// --- Cap ---
cap_r   = th_r + 4.5;
cap_top = 1.6;
cap_skirt = neck_h - 0.5;       // stops on the rim, skirt clear of the shoulder
tag_hh  = 5.5;    // solid strip half-height for the tag

// --- Hook ---
hook_w  = 12;     // along the rail
plate_t = 6;
plate_top = -1.5; // under the foam/top panel at z = 0
key_d   = 1.5;    // into the slot opening (lip ~1.8)
key_h   = 5.6;    // slot opening 6.2
m3_d    = 3.4;
m3_head = 6.2;
m3_head_h = 3.2;
cr_in   = tube_r + 0.5;
cr_t    = 3;
cr_out  = cr_in + cr_t;
yc      = plate_t + cr_in;      // tube axis, in front of the plate
lip_dn  = 6;                    // front arm's end below the axis (its round
                                // top 1.5 higher): the tube lifts r - 4.5 to clear it
// tube top 4 mm under the rail, or lower if the cap needs room to lift out
zc      = min(-20 - 4 - tube_r, -1.5 - (cap_r + 0.8) - (tube_r - lip_dn + cr_t / 2 + 1) - 0.01);
lip_z   = zc - lip_dn;
lift_room = -1.5 - (zc + cap_r + 0.8);   // the cap's ribs up to under the foam
assert(lift_room >= (lip_z + cr_t / 2) - (zc - tube_r) + 1, "no room to lift the tube out");
ridge_h = 1.5;
ridge_c = hook_w / 2 + 0.5 + 1.0 + 0.5;   // ridge peak, from the band centre: 8

// --- Placement (asm) ---
cap_l   = cap_top;              // the cap's top past the rim
tube_x0 = [-12, 312];           // closed ends; caps toward the middle
lift    = tube_r - lip_dn + cr_t / 2 + 0.5;

$fn = 96;

include <../lib/provenance.scad>
prov_mode   = "inlay";
prov_fields = "sha";

function rows(a, b) =   // [z0, h] slot rows filling a..b
    let (n = max(1, floor((b - a + row_gap) / (slot_h + row_gap))),
         h = (b - a - (n - 1) * row_gap) / n)
    [for (i = [0 : n - 1]) [a + i * (h + row_gap), h]];

zones = [[floor_t + 2, band_z[0] - band_hw],
         [band_z[0] + band_hw, band_z[1] - band_hw],
         [band_z[1] + band_hw, tube_l - neck_h - shoulder_h - 1]];
n_slots = round(2 * PI * tube_r / slot_pitch);

module thread(r, h) {
    linear_extrude(h, twist = -360 * h / th_p, slices = ceil(h / th_p * 48), convexity = 4)
        translate([th_e, 0]) circle(r);
}

module end_slots(r, skip = 0) {   // parallel floor/top slots inside radius r
    intersection() {
        circle(r);
        for (y = [-r : slot_pitch : r]) if (abs(y) - slot_w / 2 > skip)
            translate([-r, y - slot_w / 2]) square([2 * r, slot_w]);
    }
}

module tube() {
    body_top = tube_l - neck_h;
    difference() {
        union() {
            cylinder(r = tube_r, h = body_top);
            translate([0, 0, body_top - 0.01]) thread(th_r, neck_h + 0.01);
            for (zb = band_z, s = [-1, 1])   // ridges, 45 deg both sides
                translate([0, 0, zb + s * ridge_c]) rotate_extrude()
                    polygon([[tube_r - 0.01, -ridge_h], [tube_r + ridge_h, 0], [tube_r - 0.01, ridge_h]]);
        }
        // bore, narrowing through the shoulder to the neck
        rotate_extrude() polygon([
            [0, floor_t], [tube_r - wall, floor_t],
            [tube_r - wall, body_top - shoulder_h], [neck_ri, body_top],
            [neck_ri, tube_l + 1], [0, tube_l + 1]]);
        // rim chamfer, so the cap starts
        translate([0, 0, tube_l - 1]) difference() {
            cylinder(r = tube_r + 1, h = 2);
            cylinder(r1 = th_r + th_e, r2 = th_r - th_e - 0.3, h = 1.01);
        }
        // wall slots, staggered row to row
        for (zone = zones, i = [0 : len(rows(zone[0], zone[1])) - 1]) {
            row = rows(zone[0], zone[1])[i];
            for (k = [0 : n_slots - 1])
                rotate((k + (i % 2) / 2) * 360 / n_slots)
                    translate([tube_r - wall - 1, -slot_w / 2, row[0]])
                        cube([wall + 2, slot_w, row[1]]);
        }
        translate([0, 0, -1]) linear_extrude(floor_t + 2) end_slots(tube_r - wall - 1.5);
    }
}

module cap_tag() {   // on the bed face, reading from outside
    rotate([180, 0, 0]) provenance(w = 43, h = 2 * tag_hh - 1);
}

module cap() {
    difference() {
        union() {
            cylinder(r = cap_r, h = cap_top + cap_skirt);
            for (k = [0 : 29]) rotate(k * 12) translate([cap_r, 0, 1])   // grip
                cylinder(r = 0.8, h = cap_top + cap_skirt - 2, $fn = 12);
        }
        translate([0, 0, cap_top]) thread(th_r + th_clr, cap_skirt + 1);
        translate([0, 0, cap_top + cap_skirt - 1])   // lead-in
            cylinder(r1 = th_r - th_e + th_clr, r2 = th_r + th_e + th_clr + 0.8, h = 1.01);
        translate([0, 0, -1]) linear_extrude(cap_top + 2) end_slots(th_r - th_e - 1.5, tag_hh);
        // bottom edge chamfer
        difference() {
            translate([0, 0, -0.01]) cylinder(r = cap_r + 2, h = 0.8);
            translate([0, 0, -0.02]) cylinder(r1 = cap_r - 0.8, r2 = cap_r + 0.8, h = 1.6);
        }
    }
}

module teardrop(r) {   // point toward +x: the hook prints with +x up
    hull() { circle(r, $fn = 32); translate([r * sqrt(2), 0]) circle(0.01, $fn = 4); }
}

module hook_profile() {   // y-z
    difference() {
        union() {
            translate([0, lip_z - 3]) square([plate_t, plate_top - lip_z + 3]);
            translate([-key_d, -10 - key_h / 2]) square([key_d + 0.01, key_h]);
            intersection() {
                translate([yc, zc]) circle(cr_out);
                translate([-1, zc - cr_out - 1]) square([yc + cr_out + 2, lip_z - zc + cr_out + 1]);
            }
            // round the lip's top
            translate([yc + sqrt(pow(cr_in + cr_t / 2, 2) - pow(lip_z - zc, 2)), lip_z])
                circle(cr_t / 2, $fn = 24);
        }
        translate([yc, zc]) circle(cr_in);
    }
}

module hook() {   // x 0..hook_w
    difference() {
        rotate([90, 0, 90]) linear_extrude(hook_w) hook_profile();
        // M3 along y at z = -10, head in a counterbore at the front
        translate([0, -key_d - 1, 0]) rotate([-90, 0, 0])
            linear_extrude(plate_t + key_d + 2) translate([hook_w / 2, 10]) teardrop(m3_d / 2);
        translate([0, plate_t - m3_head_h, 0]) rotate([-90, 0, 0])
            linear_extrude(m3_head_h + 1) translate([hook_w / 2, 10]) teardrop(m3_head / 2);
    }
}

// --- Enclosure around the rail (from the STEP) ---
spool_y = 230 - 140.1;   // 200 mm spool on the BoxTurtle's wheel and idler
spool_z = 169.4 - 350;
// $sec: cut each piece to a thin slice through the first hook, keeping its
// colour, to view the profile along the rail
$sec = false;
show_spools = true;
module sec() {
    if ($sec) intersection() {
        children();
        translate([tube_x0[0] + band_z[0] - 1, -60, -300]) cube([2, 400, 320]);
    }
    else children();
}

module enclosure() {
    color("silver") sec() difference() {   // rear top rail
        translate([-30, -20, -20]) cube([360, 20, 20]);
        translate([-31, -6, -10 - 3.1]) cube([362, 6.1, 6.2]);   // inner slot opening
        translate([-31, -10 - 3.1, -6]) cube([362, 6.2, 6.1]);   // top slot
        translate([-31, -10 - 3.1, -20.1]) cube([362, 6.2, 6.1]); // bottom slot
    }
    color("lightblue", 0.5) sec() translate([-35.5, -11.5, -265]) cube([371, 3, 251.4]);  // rear panel
    color("tan") sec() translate([-37, -6.4, 0]) cube([372, 232.4, 3]);              // foam
    color("lightblue", 0.5) sec() translate([-37, -6.4, 3]) cube([372, 232.4, 3]);        // top panel
    color("dimgray") sec() for (x = [7.1, 83.1, 109.1, 185.1, 211.1, 287.1])               // PolyDryer screws
        translate([x, 230 - 212.9, -1]) cube([5.7, 5.7, 1]);
    color("gray") sec() for (x = [-52.3, 315.2])                                          // corner covers
        translate([x, 230 - 253.3, -22]) cube([37.1, 37.1, 31]);
    if (show_spools) color("orange", 0.6) sec() for (xc = [15, 105, 195, 285])   // spools: 200 x 70 mm, one per lane
        translate([xc, spool_y, spool_z]) rotate([0, 90, 0]) {
            for (s = [-1, 1]) translate([0, 0, s * 33.5 - 1.5]) cylinder(r = 100, h = 3);
            translate([0, 0, -33.5]) cylinder(r = $sec ? 100 : 55, h = 67);   // section: the flange's outline
        }
}

module tube_placed(i, up = 0) {   // tube i, axis along x, its closed end at tube_x0[i]
    s = i == 0 ? 1 : -1;
    module at() translate([tube_x0[i], yc, zc + up]) rotate([0, s * 90, 0]) children();
    // render(): the slots overflow the preview's CSG tree otherwise
    color("lightcyan", 0.8) sec() at() render() tube();
    color("skyblue", 0.9) sec() at()   // threads in phase
        translate([0, 0, tube_l + cap_l]) rotate([180, 0, 0]) rotate(180) render() cap();
}

module hooks_placed() {
    for (i = [0, 1], zb = band_z)
        color("teal") sec() translate([tube_x0[i] + (i == 0 ? 1 : -1) * zb - hook_w / 2, 0, 0]) hook();
}

module parts(up = 0) { hooks_placed(); tube_placed(0, up); tube_placed(1); }

if (part == "tube") tube();
else if (part == "cap") with_provenance() { cap(); cap_tag(); }
else if (part == "hook") rotate([0, -90, 0]) hook();
else if (part == "asm") { parts(); enclosure(); }
else if (part == "lifted") { parts(lift); enclosure(); }
else if (part == "section") { $sec = true; parts(); enclosure(); }
else if (part == "clash") intersection() { parts(); enclosure(); }
else if (part == "clash_lifted") intersection() { parts(lift); enclosure(); }
