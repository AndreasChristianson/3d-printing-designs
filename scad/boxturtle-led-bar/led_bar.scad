// led_bar.scad
// Housing and diffuser for the BoxTurtle kit's 8-pixel WS2812 (5050) sticks,
// bolted to a 2020 rail's outside slot with 2x M3 into T-nuts (the kit has
// four sticks; print four of each part).
//
// The stick (calipers, 2026-12-07, unless marked ESTIMATE): 54 x 10, two
// M3 holes (3.15) 22.7 apart inner edge to inner edge, 12.5 from each end.
// The holes sit between pixels 2-3 and 6-7, just off the LEDs' long edge
// (the "hole edge"), so an M3 head through them would land on the LED
// corners: the housing has its own bolts, past the stick's ends. The
// stick's wires (in at one end, out soldered at the far end and run back
// along the back) all leave from one end, so the back needs a wire gap.
//
// Tray (opaque): a floor on the rail face with a wire gap over it, ledges
// under the stick's long edges (clear of the end pads' solder joints), crush
// ribs at the walls that grip the stick's long edges, and two stops at the
// LED-edge corners (the unused GND pads; the wired pads are on the hole
// edge). Raised floor at each end under the bolt columns. At the -x end a
// wire bay between the stick and the bolt; the wires leave through a notch
// in the hole-edge (-y) wall there, clear of the bolt.
// Diffuser (white/natural PETG or PLA): a cap over the tray's upper walls,
// seated on the tray's base band (flush outside). Its top and sides glow.
// The bolts run through it: SHCS heads counterbored flush with its top, a
// column round each bolt down
// to the tray's raised floor carries the clamp load (the cap's top doesn't
// bend). Two fins inside it stop just over the stick's hole edge, so the
// stick can't come out of the tray.
//
// Fit order: press the stick into the tray between the crush ribs, LEDs up,
// LED edge against the corner stops, wires out through the notch; put the
// diffuser on; 2x M3 SHCS (bolt_len, echoed) through both into the T-nuts.
//
// Frame: x along the rail (the stick's length), y across the rail face
// (slot centre y = 0), z out from the rail face (z = 0). LEDs face +z. The
// stick is centred, its LED edge at +y, its hole edge at -y. Wire bay at -x.
//
// part = "tray"     (print orientation: back face down)
//      | "diffuser" (print orientation: top face down)
//      | "asm"      (both on a 2020 stand-in, with a stick stand-in)
//      | "section"  (asm cut across at x = 19, through a fin)
//
// Provenance: SHA inlaid in the tray's back (the bed face), between the
// bolts. The diffuser has none: a tag in its top would show in the glow.

part = "tray";

$fn = 48;

// --- Stick ---
pcb_l = 54.0;
pcb_w = 10.0;
pcb_t = 1.6;       // ESTIMATE
led = 5.0;         // 5050
led_h = 1.6;
hole_d = (pcb_l - 2 * 12.5 - 22.7) / 2;   // 3.15
hole_x = 22.7 / 2 + hole_d / 2;           // 12.93 from the centre
led_pitch = hole_x / 2;                   // holes mid-gap between pixels 2-3, 6-7: +-2 pitches
hole_y = -pcb_w / 2 + 2.1;                // from photos, ~0.3      ESTIMATE
led_y = pcb_w / 2 - 1.0 - led / 2;        // LED band 1.0 in from the LED edge ESTIMATE
pin_clear = 3.0;   // solder joints on the back pads, from each end

// --- Tray ---
clr = 0.2;         // stick to pocket walls, each side
end_clr = 0.25;    // stick to the corner stops, each end
floor_t = 2.0;
wire_gap = 3.0;    // stick's back above the floor: wires and joints
wall = 1.6;        // upper walls
base_h = 4.0;      // base band (flush with the diffuser outside) up to here
wall_top = 7.6;    // upper walls' top: under the LEDs, so the sides glow
bed_ch = 0.4;      // elephant-foot chamfer on the back's edges
ledge = 1.0;       // ledges under the stick's long edges
ledge_x = pcb_l / 2 - pin_clear - 0.5;    // ledges run |x| <= this
rib_d = 1.2;       // crush ribs
rib_in = 0.3;      // into the pocket: 0.1 grip each side
rib_x = 23.0;
stop_w = 1.5;      // corner stops, along y from the LED-edge wall
stop_l = 1.2;
notch_w = 5.0;     // wire notch, 5.6 tall: two 3-wire leads stacked

// --- Bolts: M3 SHCS through the diffuser and tray into M3 T-nuts ---
m3_d = 3.4;
head_d = 5.5;     // SHCS
head_h = 3.0;
cb_d = 6.0;       // counterbore: heads flush with the diffuser's top
bolt_t = 3.0;      // tray floor under the columns
in_slot = 5.0;     // bolt past the rail face (2020 slot: ~6 deep)
col_d = 8.0;       // column round each bolt, in the diffuser (1 wall round the counterbore)
end_zone = col_d + 0.3;   // pocket end to the inner end wall
wire_bay = 6.0;    // -x end, stick to the bolt column

// --- Diffuser ---
cap_clr = 0.15;    // cap over the upper walls
cap_t = 1.2;       // top and sides: one diffusing thickness all round
diff_gap = 6.0;    // LED tops to the cap's inside
cham = 1.5;        // 45 deg chamfer on the top edges
fin_x = 19.0;      // fins over the hole edge, clear of the holes (|x| 11.4..14.5)
fin_l = 5.0;
fin_lap = 0.7;     // over the stick's edge
fin_gap = 0.3;     // above the stick's face

// --- Derived ---
pw = pcb_w + 2 * clr;                 // pocket
pl = pcb_l + 2 * end_clr;
ix0 = -pl / 2 - wire_bay - end_zone;  // inside the end walls
ix1 = pl / 2 + end_zone;
il = ix1 - ix0;
xc = (ix0 + ix1) / 2;                 // body centre (off the stick's by the bay)
uw = pw + 2 * wall;                   // upper walls, outside
ul = il + 2 * wall;
ciw = uw + 2 * cap_clr;               // cap inside
cil = ul + 2 * cap_clr;
bw = ciw + 2 * cap_t;                 // outside, tray base and cap alike
bl = cil + 2 * cap_t;
pcb_z = floor_t + wire_gap;           // stick's back
led_top = pcb_z + pcb_t + led_h;
z_ci = led_top + diff_gap;            // cap's inside top
z_co = z_ci + cap_t;
bolts = [ix0 + end_zone / 2, ix1 - end_zone / 2];
bolt_len = z_co - head_h + in_slot;
cham_in = cham - cap_t * (2 - sqrt(2));

include <../lib/provenance.scad>
prov_mode = "inlay";
prov_fields = "sha";

assert(rib_x <= ledge_x, "crush rib past the ledges");
assert(rib_x - rib_d / 2 > fin_x + fin_l / 2 + 0.5, "crush rib under a fin");
assert(fin_x - fin_l / 2 > hole_x + hole_d / 2 + 0.5, "fin over a hole");
assert(fin_x + fin_l / 2 < pcb_l / 2 - pin_clear, "fin past the ledges");
assert(z_ci > wall_top + 1, "cap top on the walls");
assert(cham_in > 0.3, "cap too thin at the chamfer");
assert(notch_w < wire_bay - 0.5, "wire notch wider than the bay");
echo(outside = [bl, bw, z_co], bolt_dx = bolts[1] - bolts[0], bolt_len = bolt_len, led_pitch = led_pitch);

// Box from z0 to z1, its top edges chamfered c at 45 deg.
module cbox(lx, ly, z0, z1, c) hull() {
    translate([-lx / 2, -ly / 2, z0]) cube([lx, ly, z1 - z0 - c]);
    translate([-lx / 2 + c, -ly / 2 + c, z0]) cube([lx - 2 * c, ly - 2 * c, z1 - z0]);
}
// Extrude a (y, z) profile along x, centred.
module along_x(l) rotate([90, 0, 90]) linear_extrude(l, center = true) children();

module tray() difference() {
    union() {
        difference() {
            translate([xc, 0, 0]) union() {
                // base band, chamfered at the bed
                hull() {
                    translate([-bl / 2 + bed_ch, -bw / 2 + bed_ch, 0]) cube([bl - 2 * bed_ch, bw - 2 * bed_ch, base_h]);
                    translate([-bl / 2, -bw / 2, bed_ch]) cube([bl, bw, base_h - bed_ch]);
                }
                translate([-ul / 2, -uw / 2, 0]) cube([ul, uw, wall_top]);
            }
            translate([ix0, -pw / 2, floor_t]) cube([il, pw, wall_top]);
        }
        // raised floor under the bolt columns
        for (x = bolts) translate([x - end_zone / 2 - 0.01, -pw / 2 - 0.01, 0])
            cube([end_zone + 0.02, pw + 0.02, bolt_t]);
        // ledges under the stick's long edges
        for (s = [-1, 1]) translate([-ledge_x, s < 0 ? -pw / 2 - 0.01 : pw / 2 - clr - ledge, 0])
            cube([2 * ledge_x, clr + ledge + 0.01, pcb_z]);
        // corner stops at the LED edge
        for (s = [-1, 1]) translate([s < 0 ? -pl / 2 - stop_l : pl / 2, pw / 2 - stop_w, 0])
            cube([stop_l, stop_w + 0.01, pcb_z + pcb_t]);
        // crush ribs, lead-in at the top
        for (sx = [-1, 1], sy = [-1, 1]) translate([sx * rib_x, sy * (pw / 2 + rib_d / 2 - rib_in), pcb_z - 0.5]) {
            cylinder(d = rib_d, h = wall_top - pcb_z);
            translate([0, 0, wall_top - pcb_z]) cylinder(d1 = rib_d, d2 = rib_d - 2 * rib_in, h = 0.5);
        }
    }
    for (x = bolts) translate([x, 0, -1]) cylinder(d = m3_d, h = bolt_t + 2);
    // wire notch through the -y wall at the bay
    translate([-pl / 2 - wire_bay / 2 - notch_w / 2, -bw / 2 - 1, floor_t]) cube([notch_w, (bw - pw) / 2 + 1.01, wall_top]);
}

module tray_tag()
    translate([(bolts[0] + bolts[1]) / 2, 0, 0]) rotate([180, 0, 0])
        provenance(w = bolts[1] - bolts[0] - m3_d - 3, h = bw - 2 * (bed_ch + 1.2));

module diffuser() {
    difference() {
        union() {
            translate([xc, 0, 0]) difference() {
                cbox(bl, bw, base_h, z_co, cham);
                cbox(cil, ciw, base_h - 1, z_ci, cham_in);
            }
            for (x = bolts) translate([x, 0, bolt_t]) cylinder(d = col_d, h = z_ci - bolt_t + 0.01);
        }
        for (x = bolts) translate([x, 0, bolt_t - 1]) {
            cylinder(d = m3_d, h = z_co);
            translate([0, 0, z_co - head_h - bolt_t + 1]) cylinder(d = cb_d, h = head_h + 1);
        }
        // wire notch, over the tray's
        translate([-pl / 2 - wire_bay / 2 - notch_w / 2, -bw / 2 - 1, base_h - 1]) cube([notch_w, cap_t + 1.01, wall_top - base_h + 1]);
    }
    // fins: stop just over the stick's hole edge
    for (s = [-1, 1]) translate([s * fin_x - fin_l / 2, -pcb_w / 2 - clr + 0.2, pcb_z + pcb_t + fin_gap])
        cube([fin_l, clr - 0.2 + fin_lap, z_ci - pcb_z - pcb_t - fin_gap + 0.01]);
}

module stick() {
    translate([-pcb_l / 2, -pcb_w / 2, pcb_z]) color("#202020") difference() {
        cube([pcb_l, pcb_w, pcb_t]);
        for (s = [-1, 1]) translate([pcb_l / 2 + s * hole_x, hole_y + pcb_w / 2, -1]) cylinder(d = hole_d, h = pcb_t + 2);
    }
    for (i = [0 : 7]) color("white") translate([(i - 3.5) * led_pitch - led / 2, led_y - led / 2, pcb_z + pcb_t])
        cube([led, led, led_h]);
}

module rail() color("silver", 0.6) difference() {
    translate([-60, -10, -20]) cube([120, 20, 20]);
    translate([-61, -3.1, -6.1]) cube([122, 6.2, 6.2]);
}

module asm() {
    color("dimgray") tray();
    color("white", 0.5) diffuser();
    stick();
    rail();
    for (x = bolts) color("black") translate([x, 0, z_co - head_h]) cylinder(d = head_d, h = head_h);
}

if (part == "tray") with_provenance() { tray(); tray_tag(); }
else if (part == "diffuser") translate([0, 0, z_co]) rotate([180, 0, 0]) diffuser();
else if (part == "asm") asm();
else if (part == "section") intersection() {
    asm();
    translate([fin_x, -15, -25]) cube([40, 30, 50]);
}
