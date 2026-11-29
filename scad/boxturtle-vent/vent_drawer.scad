// vent_drawer.scad
// Drawer vent for the BoxTurtle enclosure lid: the stock vent plug
// (ArmoredTurtle/BoxTurtle-Enclosure, STLs/Base/lid.stl, kept as-is in
// models/boxturtle-enclosure/lid.stl so the fit is the stock fit) with its
// face opened up into one big window, and a plate that slides out along the
// long axis to uncover it. Pushed all the way in: closed. Pulled all the way
// out: the window is ~94% open.
//
// Stock lid: a 2 mm flange that sits on the outside of the top panel (3 mm
// acrylic on 3 mm foam), and a hollow 72 x 28 plug, 1.2 mm walls, that snaps
// through it. The plug's cavity faces into the enclosure.
//
// Frame: the stock flange is thickened outward (away from the panel, so the
// snap fit is untouched) into a rail with dovetailed long edges: full width
// at the outer face, narrowing toward the panel. The drawer is a U-channel:
// a plate over the window, with skirts down both long edges whose 45 deg lips
// hook under the dovetail. The skirts run down to just above the panel, so
// pulled out, the drawer rides on them. An end wall at the outer end is the
// pull, and the closed stop (it meets the rail's +x end).
// A spring tongue in the plate on each side carries a bump that runs in a
// track in the rail's face: it clicks into notches at the in-between stops
// and catches the track's end at the fully open stop, so the drawer doesn't
// come out.
//
// Both parts print outer face down with no supports: the frame only narrows
// going up, and the drawer's lips are 45 deg overhangs.
//
// Fit: slide the drawer onto the rail from the +x end, tongues first; the
// bumps ride up the lead-in and drop into the tracks. It's captive after that.
// The drawer needs ~70 mm clear of the lid on the +x side; the lid fits the
// panel either way round, so turn it to put the drawer where there's room.
//
// Frame coordinates: the stock lid centred, its flange outer face at z = 0,
// plug up (+z, into the enclosure), long axis x. The drawer opens toward +x.
//
// part = "frame"   (print orientation: outer face down)
//      | "drawer"  (print orientation: outer face down, skirts up)
//      | "asm"     (both in place, drawer at open_frac)
//      | "section" (asm cut across at x = 0)
//
// Provenance: inlaid in the drawer's outer (bed) face. The frame's outer face
// is strips beside the window, too narrow for a tag.

part = "frame";
open_frac = 0.5;          // asm/section: 0 closed .. 1 open

$fn = 48;

// --- Stock lid (measured from the STL) ---
stock_stl = "../../models/boxturtle-enclosure/lid.stl";
stock_off = [-198, -196.2, -361.3];   // STL coords -> centred, flange at z = 0
flange_t = 2.0;    // flange; also the cavity floor height, and the panel's outer face
cav_x = 34.8;      // cavity half-length (inner wall faces)
cav_y = 12.8;      // cavity half-width
end_x = 46.0;      // flange's furthest extent in x (the pry tab, at the outer face)
rail_y = 20.5;     // flange half-width along its straight long edges

// --- Window through the flange ---
win_x = 34.0;      // half-length; leaves 0.8 of floor inside the plug walls
win_y = 12.0;
win_r = 3.4;

// --- Rail: thickening on the flange's outer face, dovetailed long edges ---
house_t = 2.4;     // rail below z = 0
bed_ch = 0.4;      // elephant-foot chamfer on the bed face
dove_z = -1.8;     // dovetail starts here (full width above, toward the bed)
neck_y = rail_y - (0 - dove_z);   // 45 deg: rail's half-width at z = 0 and below
cover = 1.5;       // drawer past the window's -x edge when closed
x_closed = -(win_x + cover);   // drawer's -x end, closed
house_x0 = x_closed - 0.5;     // rail's -x end

// --- Drawer ---
drawer_t = 1.6;    // plate
wall = 1.6;        // skirts and end wall
gap = 0.3;         // skirts to the rail (horizontal)
foot_clr = 0.2;    // skirts above the panel
skirt_z = flange_t - foot_clr;
out_y = rail_y + gap + wall;   // drawer half-width
open_left = 30.0;  // drawer's -x end, fully open (window open up to here)
travel = open_left - x_closed;
end_gap = 0.15;    // end wall past the rail's end when closed (detent sets closed)
drawer_len = end_x + end_gap + wall - x_closed;

// --- Spring tongues, bumps, track ---
tongue_y = 16.5;   // centre, each side
tongue_w = 2.6;
tongue_l = 14;
slit = 0.8;
bump_h = 0.6;      // bump above the plate's inner face
bump_x = [0.6, 2.2, 2.8];   // ramp start, crest, catch face, from the drawer's -x end
drag = 0.1;        // bump into the track floor between stops (light friction)
notch_d = 0.3;     // detent notch depth
notch_w = 2.6;
stops = 4;         // closed .. open, the last one is the track's end
track_w = tongue_w + 0.6;
track_d = bump_h - drag;
x_step = open_left + bump_x[2];   // the bumps' catch faces stop here
lead = 1.2;        // lead-in chamfer at the rail's +x end, over the tracks

include <../lib/provenance.scad>
prov_mode = "inlay";

assert(tongue_y - tongue_w / 2 - slit > win_y + 1, "tongue slits open over the window");
assert(tongue_y + track_w / 2 < rail_y - bed_ch - 1, "track runs into the rail edge");
assert(neck_y > cav_y + 2, "flange trimmed into the plug");
assert(x_step + 3 < end_x - lead, "track end too close to the rail's end");
echo(travel = travel, drawer_len = drawer_len, neck_y = neck_y,
     open_pct = 100 * (open_left + win_x) / (2 * win_x),
     out_past_lid = open_left + drawer_len - end_x);

module rrect(hx, hy, r) offset(r) square([2 * (hx - r), 2 * (hy - r)], center = true);

module stock() translate(stock_off) import(stock_stl, convexity = 6);
module outline() projection(cut = true) translate([0, 0, -1]) stock();

// Extrude a (y, z) profile along x, from x0 to x1.
module along_x(x0, x1) translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children();
// Extrude an (x, z) profile across y, centred on yc.
module across_y(yc, w) translate([0, yc + w / 2, 0]) rotate([90, 0, 0]) linear_extrude(w) children();

// Frame keeps |y| inside this: the dovetail, and the flange trimmed to its neck.
module keep2d() polygon([
    [-(rail_y - bed_ch), -house_t - 1], [rail_y - bed_ch, -house_t - 1],
    [rail_y - bed_ch, -house_t], [rail_y, -house_t + bed_ch], [rail_y, dove_z],
    [neck_y, 0], [neck_y, 30], [-neck_y, 30], [-neck_y, 0],
    [-rail_y, dove_z], [-rail_y, -house_t + bed_ch], [-(rail_y - bed_ch), -house_t]]);

module frame() difference() {
    intersection() {
        union() {
            stock();
            translate([0, 0, -house_t]) linear_extrude(house_t + 1) union() {
                outline();
                translate([house_x0, -rail_y]) square([end_x - house_x0, 2 * rail_y]);
            }
        }
        along_x(-60, 60) keep2d();
    }
    // window into the plug
    translate([0, 0, -house_t - 1]) linear_extrude(house_t + 1 + flange_t + 0.5) rrect(win_x, win_y, win_r);
    for (s = [-1, 1]) {
        // track for the bump, with a notch at each in-between stop
        translate([house_x0 - 1, s * tongue_y - track_w / 2, -house_t - 1])
            cube([x_step - house_x0 + 1, track_w, 1 + track_d]);
        for (k = [0 : stops - 2]) let (c = x_closed + k * travel / (stops - 1) + bump_x[1])
            across_y(s * tongue_y, track_w) polygon([[c - notch_w / 2, -house_t + track_d - 0.01],
                [c, -house_t + track_d + notch_d], [c + notch_w / 2, -house_t + track_d - 0.01]]);
        // lead-in at the +x end: the bumps ride up onto the face
        across_y(s * tongue_y, track_w) polygon([[end_x - lead, -house_t - 0.01],
            [end_x + 1, -house_t - 0.01], [end_x + 1, -house_t + lead + 1]]);
    }
}

// One skirt's (y, z) profile, +y side: hooks under the dovetail.
module skirt2d() polygon([
    [rail_y + gap, -house_t - 0.01], [rail_y + gap, dove_z], [neck_y + gap, 0],
    [neck_y + gap, skirt_z], [out_y, skirt_z], [out_y, -house_t - 0.01]]);

// Drawer at setting u (0 closed .. travel open). Modelled with its -x end at x = 0.
module drawer(u = 0) translate([x_closed + u, 0, 0]) {
    difference() {
        translate([0, -out_y, -house_t - drawer_t]) cube([drawer_len, 2 * out_y, drawer_t]);
        // slits beside each tongue, open at the -x end
        for (s = [-1, 1], e = [-1, 1]) let (y = s * tongue_y + e * (tongue_w + slit) / 2)
            translate([0, y, -house_t - drawer_t - 1]) {
                translate([-1, -slit / 2, 0]) cube([tongue_l + 1, slit, drawer_t + 2]);
                translate([tongue_l, 0, 0]) cylinder(d = slit, h = drawer_t + 2, $fn = 16);
            }
    }
    // bumps on the tongues' free ends
    for (s = [-1, 1]) across_y(s * tongue_y, tongue_w - 0.2)
        polygon([[bump_x[0], -house_t - 0.01], [bump_x[1], -house_t + bump_h],
                 [bump_x[2], -house_t + bump_h], [bump_x[2], -house_t - 0.01]]);
    for (s = [-1, 1]) mirror([0, s < 0 ? 1 : 0]) along_x(0, drawer_len) skirt2d();
    // end wall: the pull, and the closed stop
    translate([drawer_len - wall, -out_y, -house_t - 0.01]) cube([wall, 2 * out_y, house_t + skirt_z + 0.01]);
}

module drawer_tag()
    translate([x_closed + 48, 0, -house_t - drawer_t]) rotate([180, 0, 0])
        provenance(w = 66, h = 34);

module asm(u) {
    color("dimgray") frame();
    color("orange") drawer(u);
}

if (part == "frame") translate([0, 0, house_t]) frame();
else if (part == "drawer") translate([0, 0, house_t + drawer_t]) with_provenance() { drawer(0); drawer_tag(); }
else if (part == "asm") asm(open_frac * travel);
else if (part == "section") intersection() {
    asm(open_frac * travel);
    translate([0, -30, -10]) cube([120, 60, 30]);
}
